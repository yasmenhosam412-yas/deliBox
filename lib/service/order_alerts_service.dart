import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_notification_service.dart';
import 'socket_service.dart';

/// Keeps the order connection up after the app is closed and posts a
/// normal status-bar notification when an update arrives.
class OrderAlerts {
  OrderAlerts._();

  static var _ready = false;

  static void ensureInitialized() {
    if (_ready) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'order_connection',
        channelName: 'اتصال الطلبات',
        channelDescription: 'يبقي تحديثات الطلب تصل بعد إغلاق التطبيق',
        channelImportance: NotificationChannelImportance.MIN,
        priority: NotificationPriority.MIN,
        onlyAlertOnce: true,
        playSound: false,
        enableVibration: false,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
        allowAutoRestart: true,
        stopWithTask: false,
      ),
    );
    _ready = true;
  }

  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token')?.trim() ?? '';
    if (token.isEmpty) return;

    ensureInitialized();
    if (await FlutterForegroundTask.isRunningService) return;

    await FlutterForegroundTask.startService(
      serviceTypes: [ForegroundServiceTypes.dataSync],
      serviceId: 701,
      notificationTitle: 'DeliBox',
      notificationText: 'تحديثات الطلبات مفعلة',
      notificationIcon: const NotificationIcon(
        metaDataName: 'com.app.deli_box.service_icon',
      ),
      callback: orderAlertsCallback,
    );
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    if (!await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.stopService();
  }
}

@pragma('vm:entry-point')
void orderAlertsCallback() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.setTaskHandler(OrderAlertsHandler());
}

class OrderAlertsHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final socket = NotificationSocketService();
    socket.backgroundAlertsOnly = true;
    await LocalNotificationService().init();
    await socket.initNotificationSocket();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await NotificationSocketService().disconnect();
  }
}
