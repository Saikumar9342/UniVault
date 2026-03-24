import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_model.dart';
import 'auth_provider.dart';

final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).notificationsStream(user.uid);
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).when(
        data:    (list) => list.where((n) => !n.isRead).length,
        loading: () => 0,
        error:   (_, __) => 0,
      );
});

class NotificationsNotifier extends StateNotifier<AsyncValue<void>> {
  NotificationsNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;
  String get _uid => _ref.read(authStateProvider).value?.uid ?? '';

  Future<void> markRead(String notifId) async {
    await _ref.read(firestoreServiceProvider).markNotificationRead(_uid, notifId);
  }

  Future<void> markAllRead() async {
    await _ref.read(firestoreServiceProvider).markAllNotificationsRead(_uid);
  }

  Future<void> delete(String notifId) async {
    await _ref.read(firestoreServiceProvider).deleteNotification(_uid, notifId);
  }
}

final notifNotifierProvider =
    StateNotifierProvider<NotificationsNotifier, AsyncValue<void>>((ref) {
  return NotificationsNotifier(ref);
});
