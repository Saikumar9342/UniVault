import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user   = ref.watch(currentUserProvider).value;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // Profile Card
          CustomCard(
            color: AppColors.primary,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  backgroundImage: user?.photoUrl != null
                      ? NetworkImage(user!.photoUrl!)
                      : null,
                  child: user?.photoUrl == null
                      ? Text(
                          (user?.displayName.isNotEmpty == true)
                              ? user!.displayName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize:   24,
                            fontWeight: FontWeight.w700,
                            color:      Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'User',
                        style: const TextStyle(
                          fontSize:   18,
                          fontWeight: FontWeight.w700,
                          color:      Colors.white,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          color:    Colors.white.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Member since ${user != null ? AppFormatters.dateShort(user.createdAt) : '—'}',
                        style: TextStyle(
                          color:    Colors.white.withValues(alpha: 0.7),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Appearance
          _Section(title: 'Appearance', tiles: [
            _SettingsTile(
              icon:    Icons.dark_mode_outlined,
              title:   'Dark Mode',
              trailing: Switch(
                value:    isDark,
                onChanged: (v) =>
                    ref.read(themeModeProvider.notifier).setTheme(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
          ]),

          const SizedBox(height: AppSpacing.md),

          // Account
          _Section(title: 'Account', tiles: [
            _SettingsTile(
              icon:    Icons.person_outline_rounded,
              title:   'Display Name',
              subtitle: user?.displayName,
              onTap:   () => _editName(context, ref, user?.displayName),
            ),
            _SettingsTile(
              icon:    Icons.email_outlined,
              title:   'Email',
              subtitle: user?.email,
            ),
          ]),

          const SizedBox(height: AppSpacing.md),

          // Security
          _Section(title: 'Security', tiles: [
            _SettingsTile(
              icon:    Icons.lock_outline_rounded,
              title:   'Change Password',
              onTap:   () => _changePassword(context, ref),
            ),
          ]),

          const SizedBox(height: AppSpacing.md),

          // About
          const _Section(title: 'About', tiles: [
            _SettingsTile(
              icon:    Icons.info_outline_rounded,
              title:   'App Version',
              subtitle: '1.0.0',
            ),
            _SettingsTile(
              icon:    Icons.shield_outlined,
              title:   'Powered by Anithix',
              subtitle: AppConstants.appTagline,
            ),
          ]),

          const SizedBox(height: AppSpacing.lg),

          // Sign out
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            title: const Text('Sign Out',
                style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
            onTap: () => _signOut(context, ref),
          ),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, String? current) async {
    final ctrl = TextEditingController(text: current);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   const Text('Edit Display Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Name'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (confirmed == true && ctrl.text.trim().isNotEmpty) {
      await ref
          .read(authNotifierProvider.notifier)
          .updateDisplayName(ctrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name updated!')),
        );
      }
    }
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider).value;
    if (user?.email == null) return;
    final confirmed = await CustomDialog.show(
      context,
      title:        'Reset Password',
      message:      'Send a password reset email to ${user!.email}?',
      confirmLabel: 'Send',
    );
    if (confirmed == true) {
      await ref
          .read(authNotifierProvider.notifier)
          .sendPasswordReset(user.email);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reset email sent!')),
        );
      }
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await CustomDialog.show(
      context,
      title:         'Sign Out',
      message:       'Are you sure you want to sign out?',
      confirmLabel:  'Sign Out',
      isDestructive: true,
      icon:          Icons.logout_rounded,
      iconColor:     AppColors.error,
    );
    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.tiles});
  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.grey400,
                letterSpacing: 0.8,
              ),
            ),
          ),
          CustomCard(
            padding: EdgeInsets.zero,
            child: Column(children: tiles),
          ),
        ],
      );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title:   Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: trailing ?? (onTap != null
            ? const Icon(Icons.chevron_right_rounded, color: AppColors.grey400)
            : null),
        onTap: onTap,
      );
}
