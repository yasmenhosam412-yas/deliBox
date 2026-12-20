import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'local_notification_service.dart';
import 'socket_service.dart';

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
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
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
    // Android requires a visible notification for a foreground service.
    // Stop any running service so "تحديثات الطلبات مفعلة" is not shown.
    await stop();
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
