import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import '../models/record_model.dart';
import '../models/budget_model.dart';
import '../models/document_model.dart';
import '../models/category_model.dart';
import '../models/notification_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ── User ───────────────────────────────────────────
  Future<bool> userExists(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists;
  }

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<void> updateLastLogin(String uid) async {
    await _db.collection('users').doc(uid).set({
      'lastLogin': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }

  Stream<UserModel?> userStream(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? UserModel.fromMap(s.data()!) : null);

  // ── Records ────────────────────────────────────────
  CollectionReference _records(String uid) =>
      _db.collection('records').doc(uid).collection('items');

  Future<String> addRecord(RecordModel record) async {
    final ref = _records(record.userId).doc();
    await ref.set(record.toMap());
    return ref.id;
  }

  Future<void> updateRecord(RecordModel record) async {
    await _records(record.userId).doc(record.id).update({
      ...record.toMap(),
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteRecord(String uid, String recordId) async {
    await _records(uid).doc(recordId).delete();
  }

  Stream<List<RecordModel>> recordsStream(String uid) => _records(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs
          .map((d) => RecordModel.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList());

  Stream<List<RecordModel>> recordsByTypeStream(String uid, RecordType type) =>
      _records(uid)
          .where('type', isEqualTo: type.name)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((s) => s.docs
              .map((d) => RecordModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList());

  Future<List<RecordModel>> getExpiringRecords(String uid, int days) async {
    final now  = DateTime.now();
    final soon = now.add(Duration(days: days));
    final snap = await _records(uid)
        .where('expiryDate', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .where('expiryDate', isLessThanOrEqualTo:    Timestamp.fromDate(soon))
        .orderBy('expiryDate')
        .get();
    return snap.docs
        .map((d) => RecordModel.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  // ── Budget ─────────────────────────────────────────
  CollectionReference _budgets(String uid) =>
      _db.collection('budgets').doc(uid).collection('months');

  Future<void> setBudget(BudgetModel budget) async {
    await _budgets(budget.userId).doc(budget.month).set(budget.toMap());
  }

  Future<void> updateSpent(String uid, String month, double amount) async {
    await _budgets(uid).doc(month).update({
      'spent': FieldValue.increment(amount),
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<BudgetModel?> budgetStream(String uid, String month) =>
      _budgets(uid).doc(month).snapshots().map((s) =>
          s.exists ? BudgetModel.fromMap(s.id, s.data() as Map<String, dynamic>) : null);

  // ── Documents ──────────────────────────────────────
  CollectionReference _documents(String uid) =>
      _db.collection('documents').doc(uid).collection('files');

  Future<String> addDocument(DocumentModel doc) async {
    final ref = _documents(doc.userId).doc();
    await ref.set(doc.toMap());
    return ref.id;
  }

  Future<void> deleteDocument(String uid, String docId) async {
    await _documents(uid).doc(docId).delete();
  }

  Stream<List<DocumentModel>> documentsStream(String uid) =>
      _documents(uid)
          .orderBy('uploadedAt', descending: true)
          .snapshots()
          .map((s) => s.docs
              .map((d) => DocumentModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList());

  // ── Categories ─────────────────────────────────────
  CollectionReference _categories(String uid) =>
      _db.collection('categories').doc(uid).collection('items');

  Stream<List<CategoryModel>> categoriesStream(String uid) =>
      _categories(uid).orderBy('createdAt').snapshots().map((s) => s.docs
          .map((d) => CategoryModel.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList());

  Future<void> addCategory(CategoryModel cat) async {
    await _categories(cat.userId).doc(cat.id).set(cat.toMap());
  }

  Future<void> deleteCategory(String uid, String catId) async {
    await _categories(uid).doc(catId).delete();
  }

  // ── Notifications ──────────────────────────────────
  CollectionReference _notifications(String uid) =>
      _db.collection('notifications').doc(uid).collection('items');

  Future<void> addNotification(NotificationModel n) async {
    final ref = _notifications(n.userId).doc();
    await ref.set(n.toMap());
  }

  Stream<List<NotificationModel>> notificationsStream(String uid) =>
      _notifications(uid)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .map((s) => s.docs
              .map((d) => NotificationModel.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList());

  Future<void> markNotificationRead(String uid, String notifId) async {
    await _notifications(uid).doc(notifId).update({'isRead': true});
  }

  Future<void> markAllNotificationsRead(String uid) async {
    final snap = await _notifications(uid).where('isRead', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String uid, String notifId) async {
    await _notifications(uid).doc(notifId).delete();
  }

  // ── User Profile ───────────────────────────────────
  Future<void> updateDisplayName(String uid, String name) async {
    await _db.collection('users').doc(uid).update({'displayName': name});
  }
}
