import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../studio_ui/studio_ui_host.dart';
import '../studio_ui/studio_ui_theme.dart';

class CustomCard extends StatelessWidget {
  const CustomCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.gradient,
    this.color,
    this.borderRadius,
    this.elevation = 0,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double? borderRadius;
  final double elevation;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final baseRadius = borderRadius ?? AppSpacing.cardRadius;
    final radius = borderRadius ?? StudioUiHost.of(context).radius(baseRadius);
    final original = BoxDecoration(
        color:        gradient == null ? (color ?? Theme.of(context).cardTheme.color) : null,
        gradient:     gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ??
              (Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkDivider
                  : AppColors.lightDivider),
        ),
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color:       Colors.black.withValues(alpha: 0.08),
                  blurRadius:  elevation * 4,
                  offset:      Offset(0, elevation),
                )
              ]
            : null,
      );
    return Container(
      margin: margin,
      decoration: borderRadius != null ? original : studioUiCard(
        context: context, radius: baseRadius, original: original,
        semantic: color != null || gradient != null || elevation != 0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          color:       Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap:        onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
              child:   child,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Default Card ──────────────────────────────────────
class DefaultCard extends StatelessWidget {
  const DefaultCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) => CustomCard(
        padding:      padding,
        borderRadius: borderRadius,
        child:        child,
      );
}

// ── Stat Card ──────────────────────────────────────────
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return CustomCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        c.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
            ),
            child: Icon(icon, color: c, size: 20),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700, color: c,
              )),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
