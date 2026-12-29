import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../studio_ui/studio_ui_theme.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
    this.width,
    this.height = AppSpacing.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final ButtonVariant variant;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  width ?? double.infinity,
      height: height,
      child: switch (variant) {
        ButtonVariant.primary  => _PrimaryButton(this),
        ButtonVariant.outlined => _OutlinedButton(this),
        ButtonVariant.text     => _TextButton(this),
        ButtonVariant.danger   => _DangerButton(this),
      },
    );
  }
}

enum ButtonVariant { primary, outlined, text, danger }

// ── Primary ────────────────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton(this.btn);
  final CustomButton btn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ElevatedButton(
      style: studioUiPrimaryStyle(context, primary: scheme.primary,
        onPrimary: scheme.onPrimary, fallbackRadius: AppSpacing.buttonRadius,
        enabled: !btn.isLoading && btn.onPressed != null),
      onPressed: btn.isLoading ? null : btn.onPressed,
      child: _child(),
    );
  }

  Widget _child() {
    if (btn.isLoading) {
      return const SizedBox(
        width: 20, height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2, color: Colors.white,
        ),
      );
    }
    if (btn.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(btn.icon, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Text(btn.label),
        ],
      );
    }
    return Text(btn.label);
  }
}

// ── Outlined ───────────────────────────────────────────
class _OutlinedButton extends StatelessWidget {
  const _OutlinedButton(this.btn);
  final CustomButton btn;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: btn.isLoading ? null : btn.onPressed,
        child: btn.isLoading
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(btn.label),
      );
}

// ── Text ───────────────────────────────────────────────
class _TextButton extends StatelessWidget {
  const _TextButton(this.btn);
  final CustomButton btn;

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: btn.onPressed, child: Text(btn.label));
}

// ── Danger ─────────────────────────────────────────────
class _DangerButton extends StatelessWidget {
  const _DangerButton(this.btn);
  final CustomButton btn;

  @override
  Widget build(BuildContext context) => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
        ),
        onPressed: btn.isLoading ? null : btn.onPressed,
        child: Text(btn.label),
      );
}
