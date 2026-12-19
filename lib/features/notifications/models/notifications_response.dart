import '../../../service/socket_service.dart';

/// One row from `GET /notifications`.
class NotificationItemModel {
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;
  final int? orderId;
  final String? status;

  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
    this.orderId,
    this.status,
  });
}

/// `GET /notifications?page=`.
///
/// Expected shape:
/// ```json
/// {
///   "success": true,
///   "data": {
///     "notifications": [...],
///     "unread_count": 7,
///     "current_page": 1,
///     "last_page": 1
///   }
/// }
/// ```
class NotificationsResponse {
  final List<NotificationItemModel> notifications;
  final int unreadCount;
  final int currentPage;
  final int lastPage;

  const NotificationsResponse({
    required this.notifications,
    this.unreadCount = 0,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  bool get hasMore => currentPage < lastPage;

  factory NotificationsResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return const NotificationsResponse(notifications: []);
    }

    final root = Map<String, dynamic>.from(json);
    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : root;

    final rawList = data['notifications'] ?? data['data'] ?? root['notifications'];
    final items = <NotificationItemModel>[];

    if (rawList is List) {
      for (final raw in rawList.whereType<Map>()) {
        final map = Map<String, dynamic>.from(raw);
        final parsed = AppNotification.fromPayload(map);
        if (parsed == null) continue;

        items.add(
          NotificationItemModel(
            id: parsed.id,
            title: parsed.title,
            body: parsed.body,
            isRead: map['read_at'] != null || map['is_read'] == true,
            createdAt: DateTime.tryParse(
              (map['created_at'] ?? map['createdAt'] ?? '').toString(),
            ),
            orderId: parsed.orderId,
            status: parsed.status,
          ),
        );
      }
    }

    return NotificationsResponse(
      notifications: items,
      unreadCount: _toInt(data['unread_count'] ?? data['unreadCount']) ?? 0,
      currentPage: _toInt(data['current_page'] ?? data['currentPage']) ?? 1,
      lastPage: _toInt(data['last_page'] ?? data['lastPage']) ?? 1,
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
