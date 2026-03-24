import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/document_model.dart';
import 'auth_provider.dart';
import 'records_provider.dart';
import 'dart:io';

final documentsProvider = StreamProvider<List<DocumentModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).documentsStream(user.uid);
});

class DocumentNotifier extends StateNotifier<AsyncValue<void>> {
  DocumentNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;
  String get _uid => _ref.read(authStateProvider).value?.uid ?? '';

  double _uploadProgress = 0;
  double get uploadProgress => _uploadProgress;

  Future<void> uploadDocument({
    required File file,
    required String name,
    String? description,
    String? category,
    DateTime? expiryDate,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final storage = _ref.read(storageServiceProvider);
      final result  = await storage.uploadFile(
        uid:    _uid,
        file:   file,
        folder: 'documents',
        onProgress: (p) => _uploadProgress = p,
      );

      final doc = DocumentModel(
        id:          '',
        userId:      _uid,
        name:        name,
        description: description,
        fileUrl:     result.url,
        fileName:    result.fileName,
        fileType:    result.type,
        fileSize:    result.size,
        category:    category,
        expiryDate:  expiryDate,
        uploadedAt:  DateTime.now(),
      );

      await _ref.read(firestoreServiceProvider).addDocument(doc);
      _uploadProgress = 0;
    });
  }

  Future<void> deleteDocument(DocumentModel doc) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ref.read(storageServiceProvider).deleteByUrl(doc.fileUrl);
      await _ref.read(firestoreServiceProvider).deleteDocument(_uid, doc.id);
    });
  }
}

final documentNotifierProvider =
    StateNotifierProvider<DocumentNotifier, AsyncValue<void>>((ref) {
  return DocumentNotifier(ref);
});
