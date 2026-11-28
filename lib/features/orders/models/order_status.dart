import 'package:flutter/material.dart';

import '../../../core/resources/color_manager.dart';

/// The stages an order goes through, in order. [cancelled] sits outside the
/// normal flow.
enum OrderStage { pending, accepted, preparing, onTheWay, delivered, cancelled }

/// Maps whatever status string the backend sends to an [OrderStage] and gives
/// the Arabic label / colour / icon used to display it.
class OrderStatus {
  final OrderStage stage;

  /// The raw value from the server (kept for statuses we don't recognise).
  final String raw;

  const OrderStatus._(this.stage, this.raw);

  factory OrderStatus.parse(dynamic value) {
    final raw = (value ?? '').toString().trim();
    final key = raw.toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');

    switch (key) {
      case 'cancelled':
      case 'canceled':
      case 'rejected':
      case 'failed':
        return OrderStatus._(OrderStage.cancelled, raw);
      case 'accepted':
      case 'confirmed':
      case 'approved':
        return OrderStatus._(OrderStage.accepted, raw);
      case 'preparing':
      case 'processing':
      case 'in_progress':
      case 'ready':
      case 'ready_for_pickup':
      case 'assigned':
        return OrderStatus._(OrderStage.preparing, raw);
      case 'on_the_way':
      case 'out_for_delivery':
      case 'delivering':
      case 'shipped':
      case 'picked_up':
      case 'in_delivery':
        return OrderStatus._(OrderStage.onTheWay, raw);
      case 'delivered':
      case 'completed':
      case 'complete':
      case 'done':
      case 'تم_التوصيل':
      case 'تمالتوصيل':
      case 'تم_التسليم':
        return OrderStatus._(OrderStage.delivered, raw);
      case 'pending':
      case 'new':
      case 'placed':
      case 'created':
      default:
        return OrderStatus._(OrderStage.pending, raw);
    }
  }

  /// Stages shown on the progress tracker (cancelled is displayed separately).
  static const List<OrderStage> flow = [
    OrderStage.pending,
    OrderStage.accepted,
    OrderStage.preparing,
    OrderStage.onTheWay,
    OrderStage.delivered,
  ];

  bool get isCancelled => stage == OrderStage.cancelled;
  bool get isFinished => stage == OrderStage.delivered || isCancelled;

  /// Position inside [flow]; -1 for cancelled.
  int get step => flow.indexOf(stage);

  /// Whether a live update to this status should replace [current].
  /// Cancellation replaces any active stage, and a cancelled order stays
  /// cancelled. The same stage, or anything earlier in [flow], is ignored, so
  /// a late or unknown status (parsed as pending) cannot rewind the tracker.
  bool replaces(OrderStatus current) {
    if (stage == current.stage) return false;
    if (current.isCancelled) return false;
    if (isCancelled) return true;
    return step > current.step;
  }

  String get label => labelOf(stage);
  Color get color => colorOf(stage);
  IconData get icon => iconOf(stage);

  static String labelOf(OrderStage stage) {
    switch (stage) {
      case OrderStage.pending:
        return 'تم استلام الطلب';
      case OrderStage.accepted:
        return 'تم قبول الطلب';
      case OrderStage.preparing:
        return 'جاري التحضير';
      case OrderStage.onTheWay:
        return 'في الطريق إليك';
      case OrderStage.delivered:
        return 'تم التوصيل';
      case OrderStage.cancelled:
        return 'تم إلغاء الطلب';
    }
  }

  static Color colorOf(OrderStage stage) {
    switch (stage) {
      case OrderStage.pending:
        return ColorManager.accentOrange;
      case OrderStage.accepted:
      case OrderStage.preparing:
        return const Color(0xFF2F80ED);
      case OrderStage.onTheWay:
        return const Color(0xFF9B51E0);
      case OrderStage.delivered:
        return ColorManager.primaryGreen;
      case OrderStage.cancelled:
        return ColorManager.error;
    }
  }

  static IconData iconOf(OrderStage stage) {
    switch (stage) {
      case OrderStage.pending:
        return Icons.receipt_long_rounded;
      case OrderStage.accepted:
        return Icons.thumb_up_alt_rounded;
      case OrderStage.preparing:
        return Icons.restaurant_rounded;
      case OrderStage.onTheWay:
        return Icons.delivery_dining_rounded;
      case OrderStage.delivered:
        return Icons.check_circle_rounded;
      case OrderStage.cancelled:
        return Icons.cancel_rounded;
    }
  }
}
