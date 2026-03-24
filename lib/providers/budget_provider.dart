import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/budget_model.dart';
import 'auth_provider.dart';
import 'records_provider.dart';

final budgetProvider = StreamProvider<BudgetModel?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(budgetServiceProvider).budgetStream(user.uid);
});

final spendingByCategoryProvider =
    FutureProvider<Map<String, double>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return {};
  return ref.watch(budgetServiceProvider).getSpendingByCategory(user.uid);
});

class BudgetNotifier extends StateNotifier<AsyncValue<void>> {
  BudgetNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;
  String get _uid => _ref.read(authStateProvider).value?.uid ?? '';

  Future<void> setBudgetLimit(double limit) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ref.read(budgetServiceProvider).setBudgetLimit(_uid, limit);
    });
  }
}

final budgetNotifierProvider =
    StateNotifierProvider<BudgetNotifier, AsyncValue<void>>((ref) {
  return BudgetNotifier(ref);
});
