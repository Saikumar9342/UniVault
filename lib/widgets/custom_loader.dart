import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class CustomLoader extends StatelessWidget {
  const CustomLoader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 48, height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color:       AppColors.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Overlay loader wrapping a screen ──────────────────
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  final bool isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.4),
            child: CustomLoader(message: message),
          ),
      ],
    );
  }
}

// ── Shimmer placeholder card ───────────────────────────
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key, this.height = 80});

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final baseColor    = isDark ? AppColors.grey800 : AppColors.grey200;

    return Container(
      height: height,
      width:  double.infinity,
      decoration: BoxDecoration(
        color:        baseColor,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
