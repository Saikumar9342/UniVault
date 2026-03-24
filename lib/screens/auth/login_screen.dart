import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _canCheckBiometrics = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final can = await ref.read(authNotifierProvider.notifier).canUseBiometrics();
    if (mounted) setState(() => _canCheckBiometrics = can);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signInEmail() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).signInWithEmail(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    final err = ref.read(authNotifierProvider).error;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  Future<void> _signInGoogle() async {
    await ref.read(authNotifierProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    final err = ref.read(authNotifierProvider).error;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString())),
      );
    }
  }

  Future<void> _signInBiometric() async {
    final success = await ref.read(authNotifierProvider.notifier).authenticateWithBiometrics();
    if (!success && mounted) {
      final err = ref.read(authNotifierProvider).error;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isLoading = ref.watch(authNotifierProvider).isLoading;

    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.xxl,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                   const SizedBox(height: AppSpacing.xl),

                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    AppConstants.appName,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                      color: isDark ? colorScheme.primary : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  const SizedBox(height: AppSpacing.xxl),


                  const SizedBox(height: AppSpacing.xl),

                  // Form Fields
                  CustomTextField(
                    controller:   _emailCtrl,
                    label:        'Email address',
                    hint:         'you@security.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon:   const Icon(Icons.alternate_email_rounded),
                    validator:    AppValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller:  _passwordCtrl,
                    label:       'Password',
                    obscureText: _obscure,
                    prefixIcon:  const Icon(Icons.lock_person_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: AppValidators.password,
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                      ),
                      onPressed: () => _forgotPassword(context),
                      child: Text(
                        'Forgot password?',
                        style: theme.textTheme.labelLarge?.copyWith(
                             color: isDark ? AppColors.grey400 : AppColors.grey600,
                             decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  CustomButton(
                    label:     'SIGN IN',
                    onPressed: _signInEmail,
                    isLoading: isLoading,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  const SizedBox(height: AppSpacing.xl),

                  // Social / Biometric
                  Row(
                    children: [
                       if (_canCheckBiometrics) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isLoading ? null : _signInBiometric,
                            icon: const Icon(Icons.fingerprint_rounded),
                            label: const Text('BIOMETRIC'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isLoading ? null : _signInGoogle,
                          icon: const Icon(Icons.account_circle_outlined),
                          label: const Text('GOOGLE'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Footer link
                  TextButton(
                    onPressed: () => context.push(AppRoutes.register),
                    child: const Text('REGISTER NEW ACCOUNT'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _forgotPassword(BuildContext context) async {
    final emailCtrl = TextEditingController(text: _emailCtrl.text);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Password'),
        content: TextField(
          controller: emailCtrl,
          decoration: const InputDecoration(labelText: 'Email'),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (confirmed == true && emailCtrl.text.trim().isNotEmpty) {
      await ref
          .read(authNotifierProvider.notifier)
          .sendPasswordReset(emailCtrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent!')),
        );
      }
    }
  }
}
