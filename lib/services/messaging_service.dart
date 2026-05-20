import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'auth_service.dart';

class MessagingService {
  MessagingService(this._messaging, this._authService);

  final FirebaseMessaging _messaging;
  final AuthService _authService;

  final _local = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    await _local.initialize(initSettings);

    final token = await _messaging.getToken();
    await _authService.updateFcmToken(token);

    FirebaseMessaging.instance.onTokenRefresh.listen(_authService.updateFcmToken);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final n = message.notification;
      final title = n?.title ?? message.data['title'] ?? 'SmartSEAIT';
      final body = n?.body ?? message.data['body'] ?? '';
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'smartcampus_default',
          'General',
          channelDescription: 'Campus alerts and reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _local.show(
        message.hashCode,
        title,
        body,
        details,
      );
    });
  }

  Future<void> requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
