import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/record_model.dart';
import '../../providers/records_provider.dart';
import '../../routes/app_router.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_loader.dart';

class RecordsScreen extends ConsumerStatefulWidget {
  const RecordsScreen({super.key});

  @override
  ConsumerState<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends ConsumerState<RecordsScreen> {
  RecordType? _filter;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(recordsProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Records',
        showNotifications: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              children: [
                // Search
                TextField(
                  decoration: const InputDecoration(
                    hintText:    'Search records...',
                    prefixIcon:  Icon(Icons.search_rounded),
                    fillColor:   Colors.transparent,
                  ),
                  onChanged: (v) => setState(() => _search = v.toLowerCase()),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Type Filter Chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label:    'All',
                        selected: _filter == null,
                        onTap:    () => setState(() => _filter = null),
                      ),
                      ...RecordType.values.map((t) => _FilterChip(
                            label:    t.label,
                            selected: _filter == t,
                            onTap:    () => setState(() =>
                                _filter = _filter == t ? null : t),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addRecord),
        child: const Icon(Icons.add_rounded),
      ),
      body: recordsAsync.when(
        loading: () => const CustomLoader(message: 'Loading records...'),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data: (records) {
          var filtered = records.where((r) {
            final matchType   = _filter == null || r.type == _filter;
            final matchSearch = _search.isEmpty ||
                r.title.toLowerCase().contains(_search) ||
                (r.category?.toLowerCase().contains(_search) ?? false);
            return matchType && matchSearch;
          }).toList();

          if (filtered.isEmpty) {
            return _EmptyState(filter: _filter);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.md,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _RecordCard(record: filtered[i]),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : colorScheme.surface,
          border: Border.all(
            color: selected
                ? colorScheme.primary
                : (isDark ? AppColors.grey700 : AppColors.grey300),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: selected ? colorScheme.onPrimary : theme.textTheme.labelLarge?.color,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _RecordCard extends ConsumerWidget {
  const _RecordCard({required this.record});
  final RecordModel record;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Dismissible(
        key: Key(record.id),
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
        confirmDismiss: (_) async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title:   const Text('Delete Record?'),
              content: Text('Delete "${record.title}"? This cannot be undone.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          return confirmed ?? false;
        },
        onDismissed: (_) {
          ref.read(recordNotifierProvider.notifier).deleteRecord(record);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${record.title} deleted')),
          );
        },
        child: CustomCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(12),
          onTap: () => context.push(
            AppRoutes.recordDetail.replaceAll(':id', record.id),
            extra: record,
          ),
          child: Row(
            children: [
              _TypeIcon(type: record.type),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(record.type.label,
                            style: Theme.of(context).textTheme.labelSmall),
                        if (record.category != null) ...[
                          Text(' · ', style: Theme.of(context).textTheme.labelSmall),
                          Text(record.category!,
                              style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ],
                    ),
                    if (record.expiryDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Expires: ${AppFormatters.daysUntil(record.expiryDate!)}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: _expiryColor(record.expiryDate!),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (record.amount != null)
                    Text(
                      AppFormatters.currency(record.amount!),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.relativeDate(record.createdAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Color _expiryColor(DateTime d) {
    final days = d.difference(DateTime.now()).inDays;
    if (days <= 0)  return AppColors.error;
    if (days <= 7)  return AppColors.error;
    if (days <= 30) return AppColors.warning;
    return AppColors.secondary;
  }
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon({required this.type});
  final RecordType type;

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(context, type);
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(_iconForType(type), color: color, size: 22),
    );
  }

  Color _colorForType(BuildContext context, RecordType t) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;

    return switch (t) {
        RecordType.transaction  => primary,
        RecordType.subscription => primary,
        RecordType.insurance    => primary,
        RecordType.bill         => secondary,
        RecordType.loan         => secondary,
        RecordType.license      => primary,
        RecordType.id           => primary,
        RecordType.document     => primary,
        RecordType.other        => AppColors.grey500,
      };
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.filter});
  final RecordType? filter;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 64, color: AppColors.grey400),
            const SizedBox(height: AppSpacing.md),
            Text(
              filter == null ? 'No records yet' : 'No ${filter!.label} records',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tap + to add your first record',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
}
