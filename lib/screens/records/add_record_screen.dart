import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/record_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/records_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_textfield.dart';

class AddRecordScreen extends ConsumerStatefulWidget {
  const AddRecordScreen({super.key});

  @override
  ConsumerState<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends ConsumerState<AddRecordScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _titleCtrl       = TextEditingController();
  final _amountCtrl      = TextEditingController();
  final _notesCtrl       = TextEditingController();
  final _reminderCtrl    = TextEditingController(text: '7');
  String? _category;
  String? _provider;

  RecordType  _type            = RecordType.transaction;
  DateTime?   _transactionDate;
  DateTime?   _expiryDate;
  bool        _isRecurring     = false;
  File?       _pickedFile;
  String?     _pickedFileName;
  bool        _isListening     = false;

  final _speech = SpeechToText();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    _reminderCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type:           FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile     = File(result.files.single.path!);
        _pickedFileName = result.files.single.name;
      });
    }
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize();
    if (!available) return;
    setState(() => _isListening = true);
    _speech.listen(onResult: (r) {
      if (r.finalResult) {
        _parseSpeech(r.recognizedWords);
        setState(() => _isListening = false);
        _speech.stop();
      }
    });
  }

  void _parseSpeech(String text) {
    // Simple pattern: "Food 500" or "Fuel 1200"
    final parts = text.trim().split(' ');
    if (parts.length >= 2) {
      _titleCtrl.text  = parts.sublist(0, parts.length - 1).join(' ');
      final amount = double.tryParse(parts.last);
      if (amount != null) _amountCtrl.text = amount.toString();
    } else {
      _titleCtrl.text = text;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).value?.uid ?? '';

    final record = RecordModel(
      id:              '',
      userId:          uid,
      title:           _titleCtrl.text.trim(),
      amount:          double.tryParse(_amountCtrl.text),
      category:        _category,
      type:            _type,
      provider:        _provider,
      transactionDate: _transactionDate,
      expiryDate:      _expiryDate,
      reminderDays:    int.tryParse(_reminderCtrl.text) ?? 7,
      notes:           _notesCtrl.text.trim().isEmpty
          ? null
          : _notesCtrl.text.trim(),
      isRecurring:     _isRecurring,
      createdAt:       DateTime.now(),
    );

    await ref.read(recordNotifierProvider.notifier).addRecord(
      record, file: _pickedFile,
    );

    final err = ref.read(recordNotifierProvider).error;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $err')),
      );
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record saved!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(recordNotifierProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Entry'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Section 1: Record Type ───────────────────
              _SectionHeader(title: 'Record Type'),
              _TypeSelector(
                selectedType: _type,
                onSelected: (t) => setState(() => _type = t),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Section 2: Basic Info ────────────────────
              _SectionHeader(title: 'Essential Details'),
              CustomCard(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _titleCtrl,
                            label: 'Title',
                            hint: 'e.g. Fuel, Netflix, Salary',
                            textCapitalization: TextCapitalization.sentences,
                            validator: (v) => AppValidators.required(v, 'Title'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _VoiceButton(
                          isListening: _isListening,
                          onPressed: _startListening,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AmountTextField(controller: _amountCtrl),
                    const SizedBox(height: AppSpacing.md),
                    _CategoryDropdown(
                      value: _category,
                      onChanged: (v) => setState(() => _category = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Section 3: Organization ──────────────────
              _SectionHeader(title: 'Organization'),
              CustomCard(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProviderDropdown(
                      value: _provider,
                      onChanged: (v) => setState(() => _provider = v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CustomTextField(
                      controller: _notesCtrl,
                      label: 'Notes (Optional)',
                      hint: 'Add details here...',
                      maxLines: 2,
                      prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Section 4: Timeline & Assets ──────────────
              _SectionHeader(title: 'Timeline & Assets'),
              CustomCard(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _DateField(
                            label: 'Date',
                            date: _transactionDate,
                            onPicked: (d) => setState(() => _transactionDate = d),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _DateField(
                            label: 'Expiry',
                            date: _expiryDate,
                            onPicked: (d) => setState(() => _expiryDate = d),
                            icon: Icons.event_busy_outlined,
                          ),
                        ),
                      ],
                    ),
                    if (_expiryDate != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        controller: _reminderCtrl,
                        label: 'Remind Before (Days)',
                        hint: '7',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.notifications_active_outlined, size: 20),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _AttachmentButton(
                      fileName: _pickedFileName,
                      onPressed: _pickFile,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Recurring Toggle ──────────────────────────
              CustomCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                child: SwitchListTile(
                  value: _isRecurring,
                  onChanged: (v) => setState(() => _isRecurring = v),
                  title: Text(
                    'Set as Recurring Expense',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Actions ──────────────────────────────────
              CustomButton(
                label: 'Save Record',
                onPressed: _save,
                isLoading: isLoading,
                icon: Icons.check_circle_rounded,
                height: 56,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm, top: AppSpacing.md),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
          ),
        ),
      );
}

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selectedType, required this.onSelected});
  final RecordType selectedType;
  final ValueChanged<RecordType> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.grey900 : AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: RecordType.values.map((t) {
          final isSelected = selectedType == t;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? Colors.white : Colors.black)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  t.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? (isDark ? Colors.black : Colors.white)
                        : (isDark ? AppColors.grey400 : AppColors.grey600),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.isListening, required this.onPressed});
  final bool isListening;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isListening
            ? AppColors.error.withValues(alpha: 0.1)
            : (isDark ? AppColors.grey800 : AppColors.grey100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: isListening ? null : onPressed,
        icon: Icon(
          isListening ? Icons.mic : Icons.mic_none_rounded,
          color: isListening ? AppColors.error : (isDark ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(
          labelText: 'Category',
          prefixIcon: Icon(Icons.category_outlined, size: 20),
        ),
        items: ['Food', 'Transport', 'Bills', 'Shopping', 'Health', 'Travel', 'Education', 'Entertainment', 'Others']
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
        onChanged: onChanged,
      );
}

class _ProviderDropdown extends StatelessWidget {
  const _ProviderDropdown({required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(
          labelText: 'Provider',
          prefixIcon: Icon(Icons.business_outlined, size: 20),
        ),
        items: ['HDFC Bank', 'SBI', 'ICICI', 'Amazon', 'Netflix', 'Airtel', 'Jio', 'Zomato', 'Swiggy', 'Others']
            .map((p) => DropdownMenuItem(value: p, child: Text(p)))
            .toList(),
        onChanged: onChanged,
      );
}

class _AttachmentButton extends StatelessWidget {
  const _AttachmentButton({required this.fileName, required this.onPressed});
  final String? fileName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark ? AppColors.grey800 : AppColors.grey300,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isDark ? AppColors.grey900.withValues(alpha: 0.5) : AppColors.grey50,
        ),
        child: Row(
          children: [
            Icon(
              fileName != null ? Icons.file_present_rounded : Icons.add_photo_alternate_outlined,
              color: fileName != null ? AppColors.success : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                fileName ?? 'Attach Receipt or Document',
                style: TextStyle(
                  color: fileName != null
                      ? (isDark ? Colors.white : Colors.black)
                      : (isDark ? Colors.white38 : Colors.black38),
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onPicked,
    this.icon = Icons.calendar_today_outlined,
  });

  final String label;
  final DateTime? date;
  final void Function(DateTime) onPicked;
  final IconData icon;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) onPicked(picked);
        },
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, size: 18),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: Text(
            date != null ? AppFormatters.dateShort(date!) : 'Select',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: date != null ? FontWeight.w600 : FontWeight.normal,
                ),
          ),
        ),
      );
}
