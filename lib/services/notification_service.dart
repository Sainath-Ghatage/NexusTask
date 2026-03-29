import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Singleton notification service for local + FCM notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'nexustask_channel';
  static const _channelName = 'NexusTask Notifications';
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // ── Request FCM permission ──────────────────────────────────────────
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');

    // ── Initialize local notifications ─────────────────────────────────
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(settings: initSettings);

    // ── Create notification channel (Android 8+) ───────────────────────
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Task assignments and deadline alerts',
      importance: Importance.high,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // ── Handle FCM foreground messages ──────────────────────────────────
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM foreground: ${message.notification?.title}');
      if (message.notification != null) {
        showNotification(
          title: message.notification!.title ?? 'NexusTask',
          body: message.notification!.body ?? '',
        );
      }
    });
  }

  /// Show an immediate local notification.
  Future<void> showNotification({
    required String title,
    required String body,
    int? id,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Task assignments and deadline alerts',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      id: id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  /// Notify when a task has been assigned.
  Future<void> notifyTaskAssigned(
      String taskTitle, String assigneeEmail) async {
    await showNotification(
      title: 'Task Assigned ✓',
      body: '"$taskTitle" was sent to $assigneeEmail',
    );
  }

  /// Schedule deadline alert at -30 min and at exact deadline.
  void scheduleDeadlineAlert(String taskTitle, DateTime deadline) {
    final now = DateTime.now();
    // Alert 30 minutes before
    final alertTime = deadline.subtract(const Duration(minutes: 30));
    final alertDelay = alertTime.difference(now);
    if (!alertDelay.isNegative) {
      Future.delayed(alertDelay, () {
        showNotification(
          title: '⏰ Deadline in 30 min',
          body: '"$taskTitle" is due soon!',
        );
      });
    }
    // Alert at deadline
    final deadlineDelay = deadline.difference(now);
    if (!deadlineDelay.isNegative) {
      Future.delayed(deadlineDelay, () {
        showNotification(
          title: '🔴 Deadline Reached',
          body: '"$taskTitle" is due now!',
        );
      });
    }
  }

  Future<String?> getFCMToken() async => _fcm.getToken();
}
