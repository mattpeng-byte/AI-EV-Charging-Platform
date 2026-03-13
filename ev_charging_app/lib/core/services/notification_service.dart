import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/logger.dart';

/// Handles FCM push notifications and local notifications.
/// Notification types:
///   - charging_complete: SOC reached target
///   - fault_alert:       station fault detected by backend
///   - queue_update:      queue prediction changed significantly
///   - ad_push:           AI-targeted advertisement
class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const _androidChannel = AndroidNotificationChannel(
    'ev_charging_channel',
    'EV充電通知',
    description: '充電完成、故障警報、廣告推播',
    importance: Importance.high,
  );

  Future<void> init() async {
    // Request permissions
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    AppLogger.info('FCM permission: ${settings.authorizationStatus}');

    // Init local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onLocalTap,
    );

    // Create Android channel
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // Handle foreground FCM
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background/terminated FCM tap
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);

    AppLogger.info('NotificationService initialized');
  }

  Future<String?> getToken() => _fcm.getToken();

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _showLocalNotification(
      title: notification.title ?? 'EV充電',
      body: notification.body ?? '',
      payload: message.data['type'] ?? '',
    );
  }

  void _handleMessageTap(RemoteMessage message) {
    AppLogger.info('Notification tapped: ${message.data}');
    // Navigate based on type — handled via GoRouter in main app
  }

  void _onLocalTap(NotificationResponse response) {
    AppLogger.info('Local notification tapped: ${response.payload}');
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String payload = '',
    int id = 0,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _androidChannel.id,
      _androidChannel.name,
      channelDescription: _androidChannel.description,
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    await _local.show(
      id,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }

  /// Show local charging-complete notification.
  Future<void> notifyChargingComplete({
    required int finalSoc,
    required double costNtd,
  }) async {
    await _showLocalNotification(
      id: 1,
      title: '充電完成！',
      body: '電量已達 $finalSoc%，費用 NT\$${costNtd.toStringAsFixed(0)}',
      payload: 'charging_complete',
    );
  }

  /// Show local fault-alert notification (also pushed from backend via FCM).
  Future<void> notifyFaultAlert({required String stationName}) async {
    await _showLocalNotification(
      id: 2,
      title: '充電站故障通知',
      body: '$stationName 發生異常，已自動斷開保護',
      payload: 'fault_alert',
    );
  }

  /// Show AI ad notification.
  Future<void> notifyAd({
    required String title,
    required String body,
  }) async {
    await _showLocalNotification(
      id: 3,
      title: title,
      body: body,
      payload: 'ad_push',
    );
  }
}

final notificationService = NotificationService();
