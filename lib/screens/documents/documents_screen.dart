import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/document_model.dart';
import '../../providers/documents_provider.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_dialog.dart';
import '../../widgets/custom_loader.dart';
import '../../widgets/custom_textfield.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  String _search = '';
  String? _filterType;

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(documentsProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title:             'Documents',
        showNotifications: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.xs,
            ),
            child: TextField(
              decoration: const InputDecoration(
                hintText:   'Search documents...',
                prefixIcon: Icon(Icons.search_rounded),
                fillColor:  Colors.transparent,
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _uploadDocument(context),
        icon:  const Icon(Icons.upload_file_rounded),
        label: const Text('Upload'),
      ),
      body: docsAsync.when(
        loading: () => const CustomLoader(message: 'Loading documents...'),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data: (docs) {
          final filtered = docs.where((d) {
            final matchSearch = _search.isEmpty ||
                d.name.toLowerCase().contains(_search) ||
                (d.category ?? 'Other').toLowerCase().contains(_search);
            final matchType = _filterType == null || (d.category ?? 'Other') == _filterType;
            return matchSearch && matchType;
          }).toList();

          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.folder_open_outlined,
                      size: 64, color: AppColors.grey400),
                  const SizedBox(height: AppSpacing.md),
                  Text(_search.isEmpty
                      ? 'No documents yet'
                      : 'No results for "$_search"',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Tap Upload to add a document',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount:  2,
              childAspectRatio: 1.0,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing:  AppSpacing.sm,
            ),
            itemCount:   filtered.length,
            itemBuilder: (_, i) => _DocumentCard(doc: filtered[i]),
          );
        },
      ),
    );
  }

  Future<void> _uploadDocument(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final typeCtrl = TextEditingController();

    File? pickedFile;
    String? pickedName;

    await showModalBottomSheet(
      context:       context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left:   AppSpacing.screenPadding,
          right:  AppSpacing.screenPadding,
          top:    24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Upload Document',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(width: AppSpacing.md),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
            StatefulBuilder(builder: (_, setInner) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: nameCtrl,
                  label: 'Document Name',
                  hint:  'e.g. Passport, Aadhaar',
                ),
                const SizedBox(height: AppSpacing.sm),
                CustomCard(
                  child: CustomTextField(
                    controller: typeCtrl,
                    label: 'Type (optional)',
                    hint:  'e.g. ID, Insurance',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                    );
                    if (result?.files.single.path != null) {
                      setInner(() {
                        pickedFile = File(result!.files.single.path!);
                        pickedName = result.files.single.name;
                      });
                    }
                  },
                  icon:  const Icon(Icons.attach_file_rounded),
                  label: Text(pickedName ?? 'Choose File'),
                ),
                if (pickedFile != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text('📎 $pickedName',
                        style: const TextStyle(
                          color: AppColors.success, fontSize: 12,
                        )),
                  ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty || pickedFile == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Name and file are required'),
                        ),
                      );
                      return;
                    }
                    await ref
                        .read(documentNotifierProvider.notifier)
                        .uploadDocument(
                          file:     pickedFile!,
                          name:     nameCtrl.text.trim(),
                          category: typeCtrl.text.trim().isEmpty ? 'Other' : typeCtrl.text.trim(),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Document uploaded!')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  child: const Text('Upload'),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }
}

class _DocumentCard extends ConsumerWidget {
  const _DocumentCard({required this.doc});
  final DocumentModel doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomCard(
        onTap: () => _open(),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _FileIcon(isPdf: doc.isPdf, isImage: doc.isImage),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _showActions(context, ref),
                ),
              ],
            ),
            const Spacer(),
            Text(
              doc.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              doc.fileSizeFormatted,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                (doc.category ?? 'Other').toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_new_rounded),
              title: const Text('Open Document'),
              onTap: () {
                Navigator.pop(ctx);
                _open();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              title: const Text('Delete', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                _delete(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open() async {
    final uri = Uri.parse(doc.fileUrl);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await CustomDialog.show(
      context,
      title:         'Delete Document',
      message:       'Delete "${doc.name}"?',
      confirmLabel:  'Delete',
      isDestructive: true,
    );
    if (confirmed == true) {
      await ref.read(documentNotifierProvider.notifier).deleteDocument(doc);
    }
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon({required this.isPdf, required this.isImage});
  final bool isPdf;
  final bool isImage;

  @override
  Widget build(BuildContext context) {
    final isPDF   = isPdf;
    final isImage = this.isImage;
    final icon  = isPDF ? Icons.description_rounded : isImage ? Icons.image_rounded : Icons.insert_drive_file_rounded;
    final color = Theme.of(context).colorScheme.primary;

    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color:        color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
