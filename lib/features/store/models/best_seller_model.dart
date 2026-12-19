import '../../../core/network/api_config.dart';

/// One entry of `GET /services/{id}/stores/{id}/products/best-sales`:
/// `{ product_id, name, total_sold, total_revenue, orders_count }`.
class BestSellerModel {
  final String productId;
  final String name;
  final int totalSold;
  final double totalRevenue;
  final int ordersCount;

  /// From `image_url` (or `image`) in the response; empty when missing.
  final String imageUrl;

  const BestSellerModel({
    required this.productId,
    required this.name,
    required this.totalSold,
    required this.totalRevenue,
    required this.ordersCount,
    this.imageUrl = '',
  });

  BestSellerModel copyWith({String? imageUrl}) {
    return BestSellerModel(
      productId: productId,
      name: name,
      totalSold: totalSold,
      totalRevenue: totalRevenue,
      ordersCount: ordersCount,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory BestSellerModel.fromJson(Map<String, dynamic> json) {
    return BestSellerModel(
      productId: (json['product_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString().trim(),
      totalSold: _toInt(json['total_sold']),
      totalRevenue: _toDouble(json['total_revenue']),
      ordersCount: _toInt(json['orders_count']),
      imageUrl: _resolveImageUrl(json['image_url'] ?? json['image']),
    );
  }
}

/// The backend may build image URLs from a local `APP_URL`
/// (`http://127.0.0.1:8000/...`), which a phone can't reach. Point those at
/// the server the app is actually using.
String _resolveImageUrl(dynamic raw) {
  final value = raw?.toString().trim() ?? '';
  if (value.isEmpty || value.toLowerCase() == 'null') return '';

  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasAuthority) return value;

  const localHosts = {'127.0.0.1', 'localhost', '0.0.0.0', '10.0.2.2'};
  if (!localHosts.contains(uri.host)) return value;

  final origin = Uri.parse(ApiConfig.origin);
  return uri
      .replace(
        scheme: origin.scheme,
        host: origin.host,
        port: origin.hasPort ? origin.port : null,
      )
      .toString();
}

/// `{ success, message, data: [ ... ] }`
class BestSalesResponse {
  final List<BestSellerModel> items;

  const BestSalesResponse({required this.items});

  factory BestSalesResponse.fromJson(dynamic json) {
    dynamic list = json;
    if (json is Map) {
      list = json['data'];
      if (list is Map) list = list['data'] ?? list['products'];
    }
    if (list is! List) return const BestSalesResponse(items: []);

    final items = list
        .whereType<Map>()
        .map((e) => BestSellerModel.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.productId.isNotEmpty && e.name.isNotEmpty)
        .toList();
    return BestSalesResponse(items: items);
  }
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}
