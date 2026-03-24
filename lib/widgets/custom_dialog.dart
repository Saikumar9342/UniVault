import 'package:flutter/material.dart';
import '../core/theme/app_spacing.dart';
import 'custom_button.dart';

class CustomDialog extends StatelessWidget {
  const CustomDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel  = 'Confirm',
    this.cancelLabel   = 'Cancel',
    this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;
  final IconData? icon;
  final Color? iconColor;

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel  = 'Confirm',
    String cancelLabel   = 'Cancel',
    bool   isDestructive = false,
    IconData? icon,
    Color?    iconColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => CustomDialog(
        title:         title,
        message:       message,
        confirmLabel:  confirmLabel,
        cancelLabel:   cancelLabel,
        isDestructive: isDestructive,
        icon:          icon,
        iconColor:     iconColor,
        onConfirm:     () => Navigator.of(context).pop(true),
        onCancel:      () => Navigator.of(context).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
      ),
      icon: icon != null
          ? Icon(icon, color: iconColor, size: 40)
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: TextAlign.center,
      ),
      content: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.md, 0, AppSpacing.md, AppSpacing.md,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label:   cancelLabel,
                variant: ButtonVariant.outlined,
                onPressed: onCancel ?? () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: CustomButton(
                label:   confirmLabel,
                variant: isDestructive ? ButtonVariant.danger : ButtonVariant.primary,
                onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
