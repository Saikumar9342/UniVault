import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/record_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/records_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user    = ref.watch(currentUserProvider).value;
    final budget  = ref.watch(budgetProvider).value;
    final records = ref.watch(recordsProvider).value ?? [];
    final expiring = ref.watch(expiringRecordsProvider).value ?? [];

    final recent = records.take(5).toList();
    final now    = DateTime.now();
    final greeting = _greeting(now.hour);

    return Scaffold(
      appBar: const CustomAppBar(
        title:             'UniVault',
        showNotifications: true,
        showSettings:      true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addRecord),
        icon:  const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recordsProvider);
          ref.invalidate(budgetProvider);
          ref.invalidate(expiringRecordsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          children: [
            // Greeting
            Text(
              '$greeting, ${user?.displayName.split(' ').first ?? 'there'}! 👋',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              AppFormatters.dateShort(now),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Budget Card
            if (budget != null)
              CustomCard(
                color: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Monthly Budget',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        Text(
                          AppFormatters.monthYear(now),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppFormatters.currency(budget.spent),
                      style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'of ${AppFormatters.currency(budget.limit)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value:            budget.percentage / 100,
                        minHeight:        8,
                        backgroundColor:  Colors.white.withValues(alpha: 0.2),
                        color: budget.isExceeded
                            ? AppColors.error
                            : budget.isWarning
                                ? AppColors.warning
                                : Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${budget.percentage.toStringAsFixed(0)}% used',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${AppFormatters.currency(budget.remaining)} left',
                          style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (budget.isExceeded)
                      Container(
                        margin: const EdgeInsets.only(top: AppSpacing.sm),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm, vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:        Colors.red.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '⚠️ Budget Exceeded!',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              )
            else
              _NoBudgetCard(context: context),

            const SizedBox(height: AppSpacing.lg),

            // Expiring Soon
            if (expiring.isNotEmpty) ...[
              _SectionHeader(title: 'Expiring Soon', onSeeAll: () {}),
              const SizedBox(height: AppSpacing.sm),
              ...expiring.take(3).map((r) => _ExpiringItem(record: r)),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Recent Records
            _SectionHeader(
              title: 'Recent Records',
              onSeeAll: () => context.go(AppRoutes.records),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (recent.isEmpty)
              _EmptyRecordState(onAdd: () => context.push(AppRoutes.addRecord))
            else
              ...recent.map((r) => _RecordTile(record: r)),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _NoBudgetCard extends StatelessWidget {
  const _NoBudgetCard({required this.context});
  final BuildContext context;

  @override
  Widget build(BuildContext context) => CustomCard(
        onTap: () => context.go(AppRoutes.budget),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set Monthly Budget',
                      style: Theme.of(context).textTheme.titleSmall),
                  Text('Tap to set your spending limit',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
          ],
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});
  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.grey500,
            ),
          ),
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              visualDensity: VisualDensity.compact,
            ),
            child: const Text('SEE ALL'),
          ),
        ],
      );
}

class _EmptyRecordState extends StatelessWidget {
  const _EmptyRecordState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => CustomCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.grey300),
            const SizedBox(height: AppSpacing.md),
            Text('No records yet', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: onAdd,
              icon:  const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add first record'),
            ),
          ],
        ),
      );
}

class _ExpiringItem extends StatelessWidget {
  const _ExpiringItem({required this.record});
  final RecordModel record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push(
        AppRoutes.recordDetail.replaceAll(':id', record.id),
        extra: record,
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.timer_outlined, color: AppColors.warning, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  AppFormatters.daysUntil(record.expiryDate!),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey400, size: 18),
        ],
      ),
    );
  }
}

class _RecordTile extends ConsumerWidget {
  const _RecordTile({required this.record});
  final RecordModel record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push(
        AppRoutes.recordDetail.replaceAll(':id', record.id),
        extra: record,
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_iconForType(record.type), color: primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(record.type.label, style: theme.textTheme.labelSmall),
              ],
            ),
          ),
          if (record.amount != null)
            Text(
              AppFormatters.currency(record.amount!),
              style: theme.textTheme.titleSmall?.copyWith(
                color: primary,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }

  IconData _iconForType(RecordType t) => switch (t) {
        RecordType.transaction  => Icons.receipt_outlined,
        RecordType.subscription => Icons.repeat_rounded,
        RecordType.insurance    => Icons.health_and_safety_outlined,
        RecordType.bill         => Icons.receipt_long_outlined,
        RecordType.loan         => Icons.account_balance_outlined,
        RecordType.license      => Icons.badge_outlined,
        RecordType.id           => Icons.credit_card_outlined,
        RecordType.document     => Icons.description_outlined,
        RecordType.other        => Icons.folder_outlined,
      };
}
