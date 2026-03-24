import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../providers/notifications_provider.dart';
import '../routes/app_router.dart';

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.showBack          = false,
    this.showNotifications = false,
    this.showSettings      = false,
    this.actions,
    this.bottom,
  });

  final String title;
  final bool showBack;
  final bool showNotifications;
  final bool showSettings;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
      kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);

    final builtActions = <Widget>[
      if (showNotifications)
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => context.push(AppRoutes.notifications),
            ),
            if (unread > 0)
              Positioned(
                top: 8, right: 8,
                child: Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    color:  AppColors.error,
                    shape:  BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      if (showSettings)
        IconButton(
          icon:      const Icon(Icons.settings_outlined),
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ...?actions,
    ];

    return AppBar(
      title: Text(title),
      centerTitle: false,
      leading: showBack
          ? IconButton(
              icon:      const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => context.pop(),
            )
          : null,
      automaticallyImplyLeading: false,
      actions: builtActions,
      bottom: bottom,
    );
  }
}
