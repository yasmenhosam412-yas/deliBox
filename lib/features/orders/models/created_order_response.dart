import 'order_model.dart';

/// `POST /orders` and `POST /custom-orders`.
class CreatedOrderResponse {
  final bool success;
  final String message;
  final int? orderId;
  final OrderModel? order;

  const CreatedOrderResponse({
    required this.success,
    required this.message,
    this.orderId,
    this.order,
  });

  factory CreatedOrderResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return const CreatedOrderResponse(success: false, message: '');
    }
    final map = Map<String, dynamic>.from(json);
    final parsed = OrderModel.fromResponse(map);
    final order = parsed != null && parsed.id > 0 ? parsed : null;

    return CreatedOrderResponse(
      success: map['success'] != false,
      message: map['message']?.toString() ?? '',
      orderId: order?.id ?? _orderId(map),
      order: order,
    );
  }

  static int? _orderId(Map<String, dynamic> json) {
    final data = json['data'];
    final nested = data is Map ? data['order'] : null;
    final candidates = <dynamic>[
      json['id'],
      json['order_id'],
      if (data is Map) data['id'],
      if (data is Map) data['order_id'],
      if (nested is Map) nested['id'],
    ];
    for (final value in candidates) {
      final id = value is num
          ? value.toInt()
          : int.tryParse(value?.toString() ?? '');
      if (id != null && id > 0) return id;
    }
    return null;
  }
}
