import 'order_status.dart';

/// A customer order. Parsing is deliberately tolerant because the backend
/// payload shape can vary (`store` vs `store_name`, `total` vs `total_price`...).
class OrderModel {
  final int id;
  final String? orderCode;
  final OrderStatus status;
  final String? storeName;
  final int? storeId;
  final String? storeAddress;
  final String? itemsSummary;
  final String? addressSummary;
  final num? subtotal;
  final num? deliveryFee;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? orderType;
  final num? total;
  final int itemsCount;
  final DateTime? createdAt;
  final bool isCustomOrder;

  const OrderModel({
    required this.id,
    required this.status,
    this.orderCode,
    this.storeName,
    this.storeId,
    this.storeAddress,
    this.itemsSummary,
    this.addressSummary,
    this.subtotal,
    this.deliveryFee,
    this.paymentMethod,
    this.paymentStatus,
    this.orderType,
    this.total,
    this.itemsCount = 0,
    this.createdAt,
    this.isCustomOrder = false,
  });

  String get displayNumber => '$id';

  /// What the customer ordered, one line per item (`name ×qty`).
  List<String> get orderedItems {
    final text = itemsSummary?.trim() ?? '';
    if (text.isEmpty) return const [];
    return text
        .split(RegExp(r'\s*[،,\n]\s*'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  OrderModel mergeWith(OrderModel newer) => OrderModel(
        id: newer.id > 0 ? newer.id : id,
        orderCode: newer.orderCode ?? orderCode,
        status: newer.status,
        storeName: newer.storeName ?? storeName,
        storeId: newer.storeId ?? storeId,
        storeAddress: newer.storeAddress ?? storeAddress,
        itemsSummary: newer.itemsSummary ?? itemsSummary,
        addressSummary: newer.addressSummary ?? addressSummary,
        subtotal: newer.subtotal ?? subtotal,
        deliveryFee: newer.deliveryFee ?? deliveryFee,
        paymentMethod: newer.paymentMethod ?? paymentMethod,
        paymentStatus: newer.paymentStatus ?? paymentStatus,
        orderType: newer.orderType ?? orderType,
        total: newer.total ?? total,
        itemsCount: newer.itemsCount > 0 ? newer.itemsCount : itemsCount,
        createdAt: newer.createdAt ?? createdAt,
        isCustomOrder: newer.isCustomOrder || isCustomOrder,
      );

  OrderModel copyWith({OrderStatus? status}) => OrderModel(
        id: id,
        orderCode: orderCode,
        status: status ?? this.status,
        storeName: storeName,
        storeId: storeId,
        storeAddress: storeAddress,
        itemsSummary: itemsSummary,
        addressSummary: addressSummary,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        orderType: orderType,
        total: total,
        itemsCount: itemsCount,
        createdAt: createdAt,
        isCustomOrder: isCustomOrder,
      );

  factory OrderModel.fromJson(
    Map<String, dynamic> json, {
    bool customOrder = false,
  }) {
    final store = json['store'];
    final items = json['items'] ?? json['order_items'];

    final storeMap = store is Map ? Map<String, dynamic>.from(store) : null;
    final custom = json['custom_order'];
    final customMap = custom is Map ? Map<String, dynamic>.from(custom) : null;

    return OrderModel(
      id: _toInt(json['id']) ?? 0,
      orderCode: (json['order_code'] ??
              json['order_number'] ??
              json['number'] ??
              json['code'])
          ?.toString(),
      status: OrderStatus.parse(json['status']),
      storeName: storeMap != null
          ? (storeMap['name'] ?? storeMap['title'])?.toString()
          : (json['store_name'] ?? (store is String ? store : null))?.toString(),
      storeId: _toInt(json['store_id'] ?? storeMap?['id']),
      storeAddress: storeMap == null
          ? null
          : (storeMap['address'] ??
                  storeMap['address_summary'] ??
                  storeMap['location'])
              ?.toString(),
      itemsSummary: (json['items_summary'] ??
              json['details'] ??
              customMap?['details'])
          ?.toString(),
      addressSummary: (json['address_summary'] ??
              json['dropoff_address_text'] ??
              customMap?['dropoff_address_text'])
          ?.toString(),
      subtotal: _toNum(json['subtotal']),
      deliveryFee: _toNum(json['delivery_fee']),
      paymentMethod: json['payment_method']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
      orderType: (json['order_type'] ?? json['type'])?.toString(),
      total: _toNum(json['grand_total'] ?? json['total'] ?? json['total_price']),
      itemsCount: _toInt(json['items_count']) ??
          (items is List ? items.length : 0),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      isCustomOrder: customOrder || looksLikeCustomOrder(json),
    );
  }

  /// True when a payload belongs to a Hatley / custom order.
  static bool looksLikeCustomOrder(Map<String, dynamic> json) {
    final store = json['store'];
    final storeMap = store is Map ? Map<String, dynamic>.from(store) : null;
    final nested = json['order'];
    if (nested is Map &&
        looksLikeCustomOrder(Map<String, dynamic>.from(nested))) {
      return true;
    }
    return _looksLikeCustomOrder(json, storeMap);
  }

  static bool _looksLikeCustomOrder(
    Map<String, dynamic> json,
    Map<String, dynamic>? storeMap,
  ) {
    bool truthy(dynamic value) {
      if (value is bool) return value;
      final text = value?.toString().trim().toLowerCase() ?? '';
      return text == '1' || text == 'true' || text == 'yes';
    }

    if (truthy(json['is_custom']) || truthy(json['is_custom_order'])) {
      return true;
    }
    if (json['custom_order'] != null) return true;

    final labels = [
      json['order_type'],
      json['type'],
      json['category_type'],
      json['service_type'],
      storeMap?['category_type'],
    ];
    for (final label in labels) {
      final key = label
              ?.toString()
              .trim()
              .toLowerCase()
              .replaceAll(RegExp(r'[\s\-]+'), '_') ??
          '';
      if (key == 'custom_order' ||
          key == 'custom' ||
          key == 'hatley' ||
          key == 'hatly') {
        return true;
      }
    }

    final pickup = (json['pickup_address_text'] ?? '').toString().trim();
    final recipient = (json['recipient_name'] ?? '').toString().trim();
    return pickup.isNotEmpty || recipient.isNotEmpty;
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }

  static num? _toNum(dynamic v) {
    if (v is num) return v;
    return num.tryParse(v?.toString() ?? '');
  }

  static List<OrderModel> listFromResponse(dynamic response) {
    return OrdersPage.fromResponse(response).orders;
  }

  /// Extracts a single order from `{...}` or `{data: {...}}`.
  static OrderModel? fromResponse(dynamic response) {
    dynamic data = response;
    if (data is Map && data['data'] is Map) data = data['data'];
    if (data is Map && data['order'] is Map) data = data['order'];
    if (data is! Map) return null;
    return OrderModel.fromJson(Map<String, dynamic>.from(data));
  }
}

/// One page of `GET /orders`: `data.orders` plus `data.meta`.
class OrdersPage {
  final List<OrderModel> orders;
  final int currentPage;
  final int lastPage;

  const OrdersPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;

  factory OrdersPage.fromJson(dynamic json) => OrdersPage.fromResponse(json);

  factory OrdersPage.fromResponse(
    dynamic response, {
    bool customOrder = false,
  }) {
    final root = response is Map ? Map<String, dynamic>.from(response) : null;
    final data = root?['data'] is Map
        ? Map<String, dynamic>.from(root!['data'] as Map)
        : root;

    final orders = _parseOrderList(
      data?['orders'],
      customOrder: customOrder,
    );
    final customOrders = _parseOrderList(
      data?['custom_orders'],
      customOrder: true,
    );
    final fallback = orders.isEmpty && customOrders.isEmpty
        ? _parseOrderList(
            data?['data'] ?? (response is List ? response : null),
            customOrder: customOrder,
          )
        : const <OrderModel>[];

    final merged = <int, OrderModel>{};
    for (final order in [...orders, ...customOrders, ...fallback]) {
      if (order.id <= 0) continue;
      final existing = merged[order.id];
      merged[order.id] = existing == null ? order : existing.mergeWith(order);
    }
    final parsed = merged.isEmpty
        ? [...orders, ...customOrders, ...fallback]
        : merged.values.toList();

    final meta = data?['meta'] is Map
        ? Map<String, dynamic>.from(data!['meta'] as Map)
        : const <String, dynamic>{};
    final current = OrderModel._toInt(meta['current_page']) ?? 1;
    final last = OrderModel._toInt(meta['last_page']) ?? current;

    return OrdersPage(
      orders: parsed,
      currentPage: current,
      lastPage: last < current ? current : last,
    );
  }

  static List<OrderModel> _parseOrderList(
    dynamic raw, {
    required bool customOrder,
  }) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (e) => OrderModel.fromJson(
            Map<String, dynamic>.from(e),
            customOrder: customOrder,
          ),
        )
        .toList();
  }
}
