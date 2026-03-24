import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/notifications_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_loader.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    final unread     = ref.watch(unreadCountProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title:    'Notifications',
        showBack: true,
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => ref.read(notifNotifierProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifAsync.when(
        loading: () => const CustomLoader(message: 'Loading...'),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data: (notifs) {
          if (notifs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_none_outlined,
                      size: 64, color: AppColors.grey400),
                  const SizedBox(height: AppSpacing.md),
                  Text('All caught up!',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No notifications yet',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.md,
            ),
            itemCount: notifs.length,
            itemBuilder: (_, i) => _NotifCard(notif: notifs[i]),
          );
        },
      ),
    );
  }
}

class _NotifCard extends ConsumerWidget {
  const _NotifCard({required this.notif});
  final dynamic notif;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRead = notif.isRead as bool;

    return Dismissible(
      key: Key(notif.id as String),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding:   const EdgeInsets.only(right: AppSpacing.md),
        decoration: BoxDecoration(
          color:        AppColors.error,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(notifNotifierProvider.notifier).delete(notif.id as String);
      },
      child: CustomCard(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        color:  isRead ? null : Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        onTap: () {
          if (!isRead) {
            ref.read(notifNotifierProvider.notifier).markRead(notif.id as String);
          }
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color:        _iconColor(context, notif.type as String).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _icon(notif.type as String),
                color: _iconColor(context, notif.type as String),
                size:  20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        notif.title as String,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: isRead ? FontWeight.w400 : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle,
                        ),
                      ),
                  ]),
                  const SizedBox(height: 2),
                  Text(notif.message as String,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.relativeDate(notif.createdAt as DateTime),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(String type) => switch (type) {
        'expiry'  => Icons.event_busy_outlined,
        'budget'  => Icons.account_balance_wallet_outlined,
        'system'  => Icons.info_outline_rounded,
        _         => Icons.notifications_outlined,
      };

  Color _iconColor(BuildContext context, String type) => switch (type) {
        'expiry' => AppColors.warning,
        'budget' => AppColors.error,
        'system' => Theme.of(context).colorScheme.primary,
        _        => Theme.of(context).colorScheme.secondary,
      };
}
