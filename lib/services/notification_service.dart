import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  // ── Init ───────────────────────────────────────────
  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS:     iosSettings,
    );
    await _plugin.initialize(settings);

    // Request FCM permission
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
  }

  // ── FCM Token ──────────────────────────────────────
  static Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  // ── Show Local Notification ────────────────────────
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'univault_channel',
      'UniVault Alerts',
      channelDescription: 'Expiry, budget, and subscription alerts',
      importance: Importance.high,
      priority:   Priority.high,
      ticker:     'ticker',
      icon:       '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.show(id, title, body, details, payload: payload);
  }

  // ── Foreground Handler ─────────────────────────────
  static void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    showNotification(
      id:    notification.hashCode,
      title: notification.title ?? 'UniVault',
      body:  notification.body  ?? '',
    );
  }

  // ── Subscribe to Topics ────────────────────────────
  static Future<void> subscribeToTopic(String topic) async {
    await FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  // ── Cancel All ────────────────────────────────────
  static Future<void> cancelAll() => _plugin.cancelAll();
}
