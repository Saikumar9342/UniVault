import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure      = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).registerWithEmail(
      _emailCtrl.text.trim(),
      _passCtrl.text,
      _nameCtrl.text.trim(),
    );
    if (!mounted) return;
    final err = ref.read(authNotifierProvider).error;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authNotifierProvider).isLoading;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding * 1.5),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'REGISTRATION',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const SizedBox(height: AppSpacing.xxl),

                  // ── Form Fields ───────────────────────────
                  CustomTextField(
                    controller: _nameCtrl,
                    label: 'Full Name',
                    hint: 'Your identity',
                    prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => AppValidators.required(v, 'Name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    hint: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
                    validator: AppValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _passCtrl,
                    label: 'Master Key',
                    hint: '••••••••',
                    obscureText: _obscure,
                    prefixIcon: const Icon(Icons.key_outlined, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 18,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: AppValidators.password,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _confirmCtrl,
                    label: 'Verify Key',
                    hint: '••••••••',
                    obscureText: true,
                    prefixIcon: const Icon(Icons.security_outlined, size: 20),
                    validator: (v) {
                      if (v != _passCtrl.text) return 'Keys do not match';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Create Button ─────────────────────────
                  CustomButton(
                    label: 'Establish Vault',
                    onPressed: _register,
                    isLoading: isLoading,
                    icon: Icons.shield_rounded,
                    height: 54,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Footer ────────────────────────────────
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('BACK TO SIGN IN'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
