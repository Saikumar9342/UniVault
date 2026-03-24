import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/record_model.dart';
import '../../providers/records_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_dialog.dart';

class RecordDetailScreen extends ConsumerWidget {
  const RecordDetailScreen({super.key, required this.record});

  final RecordModel? record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Record')),
        body:   const Center(child: Text('Record not found.')),
      );
    }

    final r = record!;

    return Scaffold(
      appBar: AppBar(
        title:   Text(r.title, overflow: TextOverflow.ellipsis),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon:      const Icon(Icons.delete_outline_rounded),
            color:     AppColors.error,
            onPressed: () => _delete(context, ref, r),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // Header chip
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _Badge(label: r.type.label, color: AppColors.primary),
              if (r.category != null)
                _Badge(label: r.category!, color: AppColors.secondary),
              if (r.isRecurring)
                const _Badge(label: '↻ Recurring', color: AppColors.success),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          if (r.amount != null)
            CustomCard(
              color: AppColors.primary,
              child: Column(
                children: [
                  Text('Amount',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 13,
                      )),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppFormatters.currencyFull(r.amount!),
                    style: const TextStyle(
                      fontSize: 40, fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.lg),
          _DetailSection(title: 'Details', items: [
            if (r.provider != null)
              _DetailRow(icon: Icons.business_outlined, label: 'Provider', value: r.provider!),
            if (r.transactionDate != null)
              _DetailRow(icon: Icons.calendar_today_outlined, label: 'Date',
                  value: AppFormatters.dateShort(r.transactionDate!)),
            if (r.expiryDate != null)
              _DetailRow(icon: Icons.event_busy_outlined, label: 'Expires',
                  value: '${AppFormatters.dateShort(r.expiryDate!)} (${AppFormatters.daysUntil(r.expiryDate!)})'),
            _DetailRow(icon: Icons.alarm_outlined, label: 'Reminder',
                value: '${r.reminderDays} days before'),
            _DetailRow(icon: Icons.access_time_outlined, label: 'Added',
                value: AppFormatters.dateMedium(r.createdAt)),
          ]),

          if (r.notes != null && r.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _DetailSection(title: 'Notes', items: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(r.notes!,
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
            ]),
          ],

          if (r.fileUrl != null) ...[
            const SizedBox(height: AppSpacing.md),
            CustomButton(
              label:   'Open Attachment',
              variant: ButtonVariant.outlined,
              icon:    Icons.open_in_new_rounded,
              onPressed: () async {
                final uri = Uri.parse(r.fileUrl!);
                if (await canLaunchUrl(uri)) launchUrl(uri);
              },
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, RecordModel r) async {
    final confirmed = await CustomDialog.show(
      context,
      title:         'Delete Record',
      message:       'Delete "${r.title}"? This cannot be undone.',
      confirmLabel:  'Delete',
      isDestructive: true,
      icon:          Icons.delete_outline_rounded,
      iconColor:     AppColors.error,
    );
    if (confirmed == true) {
      await ref.read(recordNotifierProvider.notifier).deleteRecord(r);
      if (context.mounted) context.pop();
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color  color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color:        color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border:       Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(label,
            style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600,
            )),
      );
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.items});
  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            ...items,
          ],
        ),
      );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.grey400),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelSmall),
                  Text(value, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      );
}
