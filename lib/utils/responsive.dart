import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static double width(BuildContext context)  => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isMobile(BuildContext context) => width(context) < 600;
  static bool isTablet(BuildContext context) =>
      width(context) >= 600 && width(context) < 900;
  static bool isDesktop(BuildContext context) => width(context) >= 900;

  // Responsive font scale
  static double sp(BuildContext context, double size) {
    final w = width(context);
    return size * (w / 375);   // baseline: 375px (iPhone SE)
  }

  // Responsive horizontal padding
  static double horizontalPadding(BuildContext context) {
    if (isMobile(context))  return 20;
    if (isTablet(context))  return 40;
    return 80;
  }

  // Grid column count
  static int gridColumns(BuildContext context) {
    if (isMobile(context))  return 2;
    if (isTablet(context))  return 3;
    return 4;
  }
}

// ── Breakpoint-aware builder ────────────────────────────
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    if (Responsive.isDesktop(context)) return desktop ?? tablet ?? mobile;
    if (Responsive.isTablet(context))  return tablet  ?? mobile;
    return mobile;
  }
}
