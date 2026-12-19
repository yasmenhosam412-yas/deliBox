import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network/dio_client.dart';
import 'api/api_service.dart';
import 'socket_service.dart';

/// Shared unread badge from `unread_count`, plus `PATCH .../notifications/{id}/read`.
class UnreadNotificationsService {
  UnreadNotificationsService._();
  static final UnreadNotificationsService instance =
      UnreadNotificationsService._();

  final ValueNotifier<int> count = ValueNotifier<int>(0);

  final ApiService _api = ApiService(DioClient().dio);
  StreamSubscription<AppNotification>? _liveSub;
  bool _started = false;

  void start() {
    if (_started) {
      refresh();
      return;
    }
    _started = true;
    _liveSub = NotificationSocketService().events.listen((_) {
      count.value = count.value + 1;
    });
    refresh();
  }

  Future<void> refresh() async {
    try {
      final response = await _api.getNotifications(page: 1);
      count.value = response.unreadCount;
    } catch (_) {
      // Keep last known count.
    }
  }

  void setCount(int value) {
    count.value = value < 0 ? 0 : value;
  }

  /// `PATCH /notifications/{notificationId}/read`
  Future<bool> markAsRead(String notificationId) async {
    try {
      await _api.markNotificationAsRead(notificationId);
      if (count.value > 0) {
        count.value = count.value - 1;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Marks each unread id via `notifications/{id}/read`, then syncs `unread_count`.
  Future<int> markAllAsRead(Iterable<String> notificationIds) async {
    var marked = 0;
    for (final id in notificationIds) {
      try {
        await _api.markNotificationAsRead(id);
        marked++;
      } catch (_) {
        // Continue with the rest.
      }
    }
    await refresh();
    return marked;
  }

  void dispose() {
    _liveSub?.cancel();
    _liveSub = null;
    _started = false;
  }
}
