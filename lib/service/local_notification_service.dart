import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/routes/app_navigator.dart';
import '../core/routes/routes.dart';

/// Shows real system (status-bar) notifications on the device.
class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  static const String _channelId = 'order_updates';
  static const String _channelName = 'تحديثات الطلبات';
  static const String _channelDescription =
      'إشعارات حالة الطلب وتحديثاته';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Order id of a notification that launched the app from a terminated state.
  /// Consumed by the app once the navigator is ready.
  int? _launchOrderId;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openFromPayload(response.payload),
      );

      final android = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
        ),
      );

      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _launchOrderId = _orderIdFromPayload(
          launch?.notificationResponse?.payload,
        );
      }

      _initialized = true;
    } catch (e) {
      if (kDebugMode) print('❌ Local notifications init error: $e');
    }
  }

  /// Asks the user for the notification permission (Android 13+ / iOS).
  /// Safe to call repeatedly: the OS only prompts when needed.
  Future<void> requestPermission() async {
    if (kIsWeb) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      if (kDebugMode) print('❌ Notification permission error: $e');
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    int? orderId,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    if (!_initialized) return;

    try {
      await _plugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.max,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(''),
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode({'order_id': orderId}),
      );
    } catch (e) {
      if (kDebugMode) print('❌ Show notification error: $e');
    }
  }

  /// Opens the order screen for a notification that launched the app.
  /// Call once the navigator exists (first frame).
  void handleLaunchNotification() {
    final orderId = _launchOrderId;
    _launchOrderId = null;
    if (orderId != null) _openOrder(orderId);
  }

  void _openFromPayload(String? payload) {
    final orderId = _orderIdFromPayload(payload);
    if (orderId != null) {
      _openOrder(orderId);
    } else {
      AppNavigator.state?.pushNamed(Routes.orders);
    }
  }

  void _openOrder(int orderId) {
    AppNavigator.state?.pushNamed(Routes.orderTracking, arguments: orderId);
  }

  int? _orderIdFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      final value = decoded is Map ? decoded['order_id'] : null;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }
}
