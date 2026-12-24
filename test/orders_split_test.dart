import 'package:delibox/features/orders/models/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('regular delivery order stays out of the custom tab', () {
    final order = OrderModel.fromJson({
      'id': 11,
      'status': 'pending',
      'order_type': 'delivery',
      'store_name': 'سوبر ماركت',
    });

    expect(order.isCustomOrder, isFalse);
  });

  test('hatley order is marked custom from order type and pickup', () {
    final byType = OrderModel.fromJson({
      'id': 12,
      'status': 'pending',
      'order_type': 'custom_order',
    });
    final byPickup = OrderModel.fromJson({
      'id': 13,
      'status': 'accepted',
      'pickup_address_text': 'شارع الجمهورية',
      'recipient_name': 'أحمد',
    });

    expect(byType.isCustomOrder, isTrue);
    expect(byPickup.isCustomOrder, isTrue);
  });

  test('custom orders list marks every item as custom', () {
    final page = OrdersPage.fromResponse({
      'data': {
        'custom_orders': [
          {'id': 21, 'status': 'pending', 'details': 'دواء'},
        ],
        'meta': {'current_page': 1, 'last_page': 1},
      },
    }, customOrder: true);

    expect(page.orders, hasLength(1));
    expect(page.orders.first.isCustomOrder, isTrue);
    expect(page.orders.first.itemsSummary, 'دواء');
  });

  test('GET /orders payload is filtered into regular and hatley orders', () {
    final page = OrdersPage.fromResponse({
      'data': {
        'orders': [
          {
            'id': 11,
            'status': 'pending',
            'order_type': 'delivery',
            'store_name': 'سوبر ماركت',
          },
          {
            'id': 12,
            'status': 'accepted',
            'order_type': 'custom_order',
            'details': 'دواء',
          },
        ],
        'custom_orders': [
          {'id': 21, 'status': 'pending', 'details': 'طلب خاص'},
        ],
        'meta': {'current_page': 1, 'last_page': 1},
      },
    });

    final regular = page.orders.where((order) => !order.isCustomOrder).toList();
    final custom = page.orders.where((order) => order.isCustomOrder).toList();

    expect(regular, hasLength(1));
    expect(regular.first.id, 11);
    expect(custom.map((order) => order.id), containsAll([12, 21]));
  });
}
