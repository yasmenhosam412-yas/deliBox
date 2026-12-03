import '../../../service/socket_service.dart';

/// One row from `GET /notifications`.
class NotificationItemModel {
  final String id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
  });
}

/// `GET /notifications`.
class NotificationsResponse {
  final List<NotificationItemModel> notifications;

  const NotificationsResponse({required this.notifications});

  factory NotificationsResponse.fromJson(dynamic json) {
    var data = json;
    for (var i = 0; i < 3 && data is Map; i++) {
      data = data['data'] ?? data['notifications'] ?? data;
      if (data is List) break;
    }

    final items = <NotificationItemModel>[];
    if (data is List) {
      for (final raw in data.whereType<Map>()) {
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
          ),
        );
      }
    }
    return NotificationsResponse(notifications: items);
  }
}
