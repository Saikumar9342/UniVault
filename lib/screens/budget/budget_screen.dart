import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/budget_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/records_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_loader.dart';
import '../../widgets/custom_textfield.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final _limitCtrl = TextEditingController();
  bool _editing    = false;

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveBudget(BudgetModel? existing) async {
    final limit = double.tryParse(_limitCtrl.text);
    if (limit == null || limit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }
    await ref.read(budgetNotifierProvider.notifier).setBudgetLimit(limit);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final budgetAsync  = ref.watch(budgetProvider);
    final recordsAsync = ref.watch(recordsProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Budget & Spending'),
      body: budgetAsync.when(
        loading: () => const CustomLoader(message: 'Loading budget...'),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data: (budget) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            // Budget card
            if (budget == null || _editing)
              _BudgetForm(
                ctrl:       _limitCtrl,
                initial:    budget?.limit,
                onSave:     () => _saveBudget(budget),
                onCancel:   budget == null ? null : () => setState(() => _editing = false),
              )
            else
              _BudgetHero(
                budget:  budget,
                onEdit:  () {
                  _limitCtrl.text = budget.limit.toStringAsFixed(0);
                  setState(() => _editing = true);
                },
              ),

            const SizedBox(height: AppSpacing.lg),

            // Category breakdown
            if (budget != null) ...[
              Text('CATEGORY BREAKDOWN',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  )),
              const SizedBox(height: AppSpacing.md),
              recordsAsync.when(
                loading: () => const ShimmerCard(height: 200),
                error:   (e, _) => const SizedBox.shrink(),
                data: (records) {
                  final now   = DateTime.now();
                  final month = records.where((r) =>
                    r.transactionDate != null &&
                    r.transactionDate!.year  == now.year &&
                    r.transactionDate!.month == now.month &&
                    r.amount != null,
                  ).toList();

                  if (month.isEmpty) {
                    return const CustomCard(
                      child: Center(child: Text('No transactions this month')),
                    );
                  }

                  final catSpend = <String, double>{};
                  for (final r in month) {
                    final cat = r.category ?? r.type.label;
                    catSpend[cat] = (catSpend[cat] ?? 0) + (r.amount ?? 0);
                  }
                  final sorted = catSpend.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value));

                  return Column(
                    children: sorted.map((e) => _CatRow(
                      name:  e.key,
                      spent: e.value,
                      total: budget.limit,
                    )).toList(),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.lg),
              Text('RECENT TRANSACTIONS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  )),
              const SizedBox(height: AppSpacing.md),
              recordsAsync.when(
                loading: () => const ShimmerCard(height: 200),
                error:   (e, _) => const SizedBox.shrink(),
                data: (records) {
                  final now   = DateTime.now();
                  final month = records.where((r) =>
                    r.transactionDate != null &&
                    r.transactionDate!.year  == now.year &&
                    r.transactionDate!.month == now.month,
                  ).toList();

                  if (month.isEmpty) {
                    return CustomCard(
                      child: Center(
                        child: Text('No transactions for ${AppFormatters.monthYear(now)}'),
                      ),
                    );
                  }

                  return Column(
                    children: month.map((r) => CustomCard(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.title,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    )),
                                const SizedBox(height: 2),
                                Text(r.category ?? r.type.label,
                                    style: Theme.of(context).textTheme.labelSmall),
                              ],
                            ),
                          ),
                          Text(
                            AppFormatters.currency(r.amount ?? 0),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                  );
                },
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _BudgetHero extends StatelessWidget {
  const _BudgetHero({required this.budget, required this.onEdit});
  final BudgetModel budget;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => CustomCard(
        color: AppColors.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(AppFormatters.monthYear(DateTime.now()),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8)))),
              IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  onPressed: onEdit),
            ]),
            Text(AppFormatters.currency(budget.spent),
                style: const TextStyle(
                  fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white,
                )),
            Text('of ${AppFormatters.currency(budget.limit)}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value:           budget.percentage / 100,
                minHeight:       8,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                color: budget.isExceeded ? AppColors.error : Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${budget.percentage.toStringAsFixed(0)}% used',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
              Text('${AppFormatters.currency(budget.remaining)} remaining',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ]),
          ],
        ),
      );
}

class _BudgetForm extends StatelessWidget {
  const _BudgetForm({
    required this.ctrl,
    required this.onSave,
    this.initial,
    this.onCancel,
  });

  final TextEditingController ctrl;
  final double? initial;
  final VoidCallback onSave;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set Monthly Budget',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            AmountTextField(controller: ctrl),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              if (onCancel != null) ...[
                Expanded(child: CustomButton(
                  label: 'Cancel', variant: ButtonVariant.outlined,
                  onPressed: onCancel,
                )),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(child: CustomButton(label: 'Save', onPressed: onSave)),
            ]),
          ],
        ),
      );
}

class _CatRow extends StatelessWidget {
  const _CatRow({required this.name, required this.spent, required this.total});
  final String name;
  final double spent;
  final double total;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (spent / total).clamp(0, 1).toDouble() : 0.0;
    final color = pct > 1 ? AppColors.error : pct > 0.8 ? AppColors.warning : AppColors.success;

    return CustomCard(
      margin:   const EdgeInsets.only(bottom: AppSpacing.sm),
      padding:  const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(name, style: Theme.of(context).textTheme.titleSmall),
            Text(AppFormatters.currency(spent),
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value:           pct,
                minHeight:       4,
                backgroundColor: Theme.of(context).dividerColor,
                color:           color,
              ),
            ),
        ],
      ),
    );
  }
}
