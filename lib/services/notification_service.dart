import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Request permission
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Local notifications setup
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: android);
    await _localNotifications.initialize(settings);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      showLocalNotification(
        title: message.notification?.title ?? 'BusTrackr',
        body: message.notification?.body ?? '',
      );
    });

    // Get and save FCM token
    final token = await messaging.getToken();
    debugPrint('FCM Token: $token');
  }

  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'bus_tracker_channel',
      'Bus Tracker Alerts',
      channelDescription: 'Real-time bus arrival and delay notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> sendBusArrivalAlert({
    required String busNumber,
    required String stopName,
    required int etaMinutes,
  }) async {
    await showLocalNotification(
      title: 'Bus $busNumber arriving soon!',
      body: etaMinutes == 0
          ? 'Your bus is at $stopName now!'
          : 'Arriving at $stopName in $etaMinutes minutes',
      payload: 'bus_arrival',
    );
  }

  static Future<void> sendDelayAlert({
    required String busNumber,
    required int delayMinutes,
  }) async {
    await showLocalNotification(
      title: 'Bus $busNumber is delayed',
      body: 'Running approximately $delayMinutes minutes late',
      payload: 'bus_delay',
    );
  }

  static Future<void> subscribeToRoute(String routeId) async {
    await FirebaseMessaging.instance.subscribeToTopic('route_$routeId');
  }

  static Future<void> unsubscribeFromRoute(String routeId) async {
    await FirebaseMessaging.instance.unsubscribeFromTopic('route_$routeId');
  }
}

@pragma('vm:entry-point')
Future<void> _handleBackgroundMessage(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
}
