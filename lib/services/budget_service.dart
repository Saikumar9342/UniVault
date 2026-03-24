import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_model.dart';
import 'firestore_service.dart';

class BudgetService {
  BudgetService({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  // ── Current Month Key ──────────────────────────────
  String get currentMonth {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  // ── Set / Update Budget Limit ──────────────────────
  Future<void> setBudgetLimit(String uid, double limit) async {
    final month = currentMonth;
    final existing = await _getBudgetOnce(uid, month);

    if (existing != null) {
      await FirebaseFirestore.instance
          .collection('budgets')
          .doc(uid)
          .collection('months')
          .doc(month)
          .update({'limit': limit, 'updatedAt': Timestamp.now()});
    } else {
      await _firestoreService.setBudget(BudgetModel(
        id:        month,
        userId:    uid,
        month:     month,
        limit:     limit,
        spent:     0,
        createdAt: DateTime.now(),
      ));
    }
  }

  // ── Record a Spend ─────────────────────────────────
  Future<void> recordSpend(String uid, double amount) async {
    final month = currentMonth;
    final existing = await _getBudgetOnce(uid, month);
    if (existing == null) return;
    await _firestoreService.updateSpent(uid, month, amount);
  }

  // ── Reverse a Spend (on delete) ────────────────────
  Future<void> reverseSpend(String uid, double amount) async {
    final month = currentMonth;
    await _firestoreService.updateSpent(uid, month, -amount);
  }

  // ── Get Budget Stream ──────────────────────────────
  Stream<BudgetModel?> budgetStream(String uid) =>
      _firestoreService.budgetStream(uid, currentMonth);

  // ── Internal ───────────────────────────────────────
  Future<BudgetModel?> _getBudgetOnce(String uid, String month) async {
    final snap = await FirebaseFirestore.instance
        .collection('budgets')
        .doc(uid)
        .collection('months')
        .doc(month)
        .get();
    if (!snap.exists) return null;
    return BudgetModel.fromMap(snap.id, snap.data()!);
  }

  // ── Spending Breakdown by Category ────────────────
  Future<Map<String, double>> getSpendingByCategory(
    String uid, {
    DateTime? from,
    DateTime? to,
  }) async {
    final now   = DateTime.now();
    final start = from ?? DateTime(now.year, now.month, 1);
    final end   = to   ?? DateTime(now.year, now.month + 1, 0);

    final snap = await FirebaseFirestore.instance
        .collection('records')
        .doc(uid)
        .collection('items')
        .where('type', isEqualTo: 'transaction')
        .where('transactionDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('transactionDate',
            isLessThanOrEqualTo: Timestamp.fromDate(end))
        .get();

    final breakdown = <String, double>{};
    for (final doc in snap.docs) {
      final data     = doc.data();
      final category = data['category'] as String? ?? 'Other';
      final amount   = (data['amount'] as num? ?? 0).toDouble();
      breakdown[category] = (breakdown[category] ?? 0) + amount;
    }
    return breakdown;
  }
}
