import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/record_model.dart';
import '../services/storage_service.dart';
import '../services/budget_service.dart';
import 'auth_provider.dart';
import 'dart:io';

// ── Records Stream ─────────────────────────────────────
final recordsProvider = StreamProvider<List<RecordModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).recordsStream(user.uid);
});

// ── Records by Type ────────────────────────────────────
final recordsByTypeProvider =
    StreamProvider.family<List<RecordModel>, RecordType>((ref, type) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).recordsByTypeStream(user.uid, type);
});

// ── Expiring Soon (next 30 days) ───────────────────────
final expiringRecordsProvider = FutureProvider<List<RecordModel>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];
  return ref.watch(firestoreServiceProvider).getExpiringRecords(user.uid, 30);
});

// ── Add Record Notifier ────────────────────────────────
class RecordNotifier extends StateNotifier<AsyncValue<void>> {
  RecordNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  String get _uid => _ref.read(authStateProvider).value?.uid ?? '';

  Future<void> addRecord(RecordModel record, {File? file}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      String? fileUrl;
      String? fileName;

      if (file != null) {
        final storage = _ref.read(storageServiceProvider);
        final result  = await storage.uploadFile(
          uid:    _uid,
          file:   file,
          folder: 'records',
        );
        fileUrl  = result.url;
        fileName = result.fileName;
      }

      final withFile = record.copyWith(
        fileUrl:  fileUrl,
        fileName: fileName,
      );

      final firestore = _ref.read(firestoreServiceProvider);
      await firestore.addRecord(withFile);

      if (record.amount != null && record.type == RecordType.transaction) {
        await _ref.read(budgetServiceProvider).recordSpend(_uid, record.amount!);
      }
    });
  }

  Future<void> updateRecord(RecordModel record) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ref.read(firestoreServiceProvider).updateRecord(record);
    });
  }

  Future<void> deleteRecord(RecordModel record) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (record.fileUrl != null) {
        await _ref.read(storageServiceProvider).deleteByUrl(record.fileUrl!);
      }
      await _ref.read(firestoreServiceProvider).deleteRecord(_uid, record.id);
      if (record.amount != null && record.type == RecordType.transaction) {
        await _ref.read(budgetServiceProvider).reverseSpend(_uid, record.amount!);
      }
    });
  }
}

final recordNotifierProvider =
    StateNotifierProvider<RecordNotifier, AsyncValue<void>>((ref) {
  return RecordNotifier(ref);
});

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final budgetServiceProvider = Provider<BudgetService>((ref) {
  return BudgetService(firestoreService: ref.read(firestoreServiceProvider));
});
