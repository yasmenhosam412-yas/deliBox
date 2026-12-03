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
      );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final store = json['store'];
    final items = json['items'] ?? json['order_items'];

    final storeMap = store is Map ? Map<String, dynamic>.from(store) : null;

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
      itemsSummary: json['items_summary']?.toString(),
      addressSummary: json['address_summary']?.toString(),
      subtotal: _toNum(json['subtotal']),
      deliveryFee: _toNum(json['delivery_fee']),
      paymentMethod: json['payment_method']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
      orderType: json['order_type']?.toString(),
      total: _toNum(json['grand_total'] ?? json['total'] ?? json['total_price']),
      itemsCount: _toInt(json['items_count']) ??
          (items is List ? items.length : 0),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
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

  factory OrdersPage.fromResponse(dynamic response) {
    final root = response is Map ? Map<String, dynamic>.from(response) : null;
    final data = root?['data'] is Map
        ? Map<String, dynamic>.from(root!['data'] as Map)
        : root;

    final rawOrders = data?['orders'] ?? data?['data'] ?? response;
    final orders = rawOrders is List
        ? rawOrders
            .whereType<Map>()
            .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <OrderModel>[];

    final meta = data?['meta'] is Map
        ? Map<String, dynamic>.from(data!['meta'] as Map)
        : const <String, dynamic>{};
    final current = OrderModel._toInt(meta['current_page']) ?? 1;
    final last = OrderModel._toInt(meta['last_page']) ?? current;

    return OrdersPage(
      orders: orders,
      currentPage: current,
      lastPage: last < current ? current : last,
    );
  }
}
