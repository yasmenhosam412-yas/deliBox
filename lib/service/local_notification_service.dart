import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/routes/app_navigator.dart';
import '../core/routes/routes.dart';
import '../features/orders/models/order_status.dart';
import 'pending_rating_service.dart';

/// Shows real system (status-bar) notifications on the device.
class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  /// White status-bar icon. The adaptive launcher mipmap is dropped by
  /// release resource shrinking and is not a valid notification icon.
  static const String _icon = '@drawable/ic_stat_notify';

  static const String _channelId = 'order_updates';
  static const String _channelName = 'تحديثات الطلبات';
  static const String _channelDescription =
      'إشعارات حالة الطلب وتحديثاته';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Launch notification payload from a terminated state.
  /// Consumed by the app once the navigator is ready.
  int? _launchOrderId;
  String? _launchPayload;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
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
        _launchPayload = launch?.notificationResponse?.payload;
        _launchOrderId = _orderIdFromPayload(_launchPayload);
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
    String? status,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    if (!_initialized) return;

    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            icon: _icon,
            importance: Importance.max,
            priority: Priority.high,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.status,
            color: const Color(0xFF1B4332),
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode({
          'order_id': orderId,
          if (status != null && status.isNotEmpty) 'status': status,
          'title': title,
          'body': body,
        }),
      );
    } catch (e) {
      if (kDebugMode) print('❌ Show notification error: $e');
    }
  }

  /// Opens the order/rate screen for a notification that launched the app.
  /// Call once the navigator exists (first frame).
  void handleLaunchNotification() {
    final orderId = _launchOrderId;
    final payload = _launchPayload;
    _launchOrderId = null;
    _launchPayload = null;
    if (orderId != null) {
      _openFromPayload(payload);
    }
  }

  void _openFromPayload(String? payload) {
    final orderId = _orderIdFromPayload(payload);
    if (orderId == null) {
      AppNavigator.state?.pushNamed(Routes.orders);
      return;
    }

    if (_isDeliveredPayload(payload)) {
      PendingRatingService.instance.openRatingForDeliveredOrder(
        orderId: orderId,
      );
      return;
    }

    AppNavigator.state?.pushNamed(Routes.orderTracking, arguments: orderId);
  }

  bool _isDeliveredPayload(String? payload) {
    if (payload == null || payload.isEmpty) return false;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return false;
      final status = decoded['status']?.toString();
      if (status != null &&
          OrderStatus.parse(status).stage == OrderStage.delivered) {
        return true;
      }
      final text =
          '${decoded['title'] ?? ''} ${decoded['body'] ?? ''}'.toLowerCase();
      return text.contains('delivered') ||
          text.contains('تم التوصيل') ||
          text.contains('تم التسليم');
    } catch (_) {
      return false;
    }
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
