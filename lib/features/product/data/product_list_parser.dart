import 'package:flutter/foundation.dart';

import 'models/product_item_model.dart';

/// Extracts a product list from common API envelopes:
/// - `[...]`
/// - `{ "data": [...] }`
/// - `{ "data": { "products": [...] } }`
/// - `{ "data": { "data": [...] } }` (pagination)
/// - `{ "products": [...] }`
List<ProductItemModel> parseProductList(dynamic response) {
  if (kDebugMode) {
    debugPrint('📦 products raw response type: ${response.runtimeType}');
    if (response is Map) {
      debugPrint('📦 products response keys: ${response.keys.toList()}');
      final data = response['data'];
      debugPrint('📦 products data type: ${data.runtimeType}');
      if (data is Map) {
        debugPrint('📦 products data keys: ${data.keys.toList()}');
      } else if (data is List) {
        debugPrint('📦 products data length: ${data.length}');
      }
    } else if (response is List) {
      debugPrint('📦 products list length: ${response.length}');
    }
  }

  final list = _extractList(response);
  return list
      .whereType<Map>()
      .map(
        (json) => ProductItemModel.fromJson(Map<String, dynamic>.from(json)),
      )
      .toList();
}

/// One page of store-category products: `data.products` plus `data.meta`.
class ProductsPage {
  final List<ProductItemModel> products;
  final int currentPage;
  final int lastPage;

  const ProductsPage({
    required this.products,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;

  factory ProductsPage.fromJson(dynamic json) =>
      ProductsPage.fromResponse(json);

  factory ProductsPage.fromResponse(dynamic response) {
    final products = parseProductList(response);
    final root = response is Map ? Map<String, dynamic>.from(response) : null;
    final data = root?['data'] is Map
        ? Map<String, dynamic>.from(root!['data'] as Map)
        : root;
    final metaSource = data?['meta'] ??
        data?['pagination'] ??
        root?['meta'] ??
        root?['pagination'];
    final meta = metaSource is Map
        ? Map<String, dynamic>.from(metaSource)
        : const <String, dynamic>{};

    final current = _toInt(meta['current_page']) ??
        _toInt(data?['current_page']) ??
        _toInt(root?['current_page']) ??
        1;
    var last = _toInt(meta['last_page']) ??
        _toInt(data?['last_page']) ??
        _toInt(root?['last_page']);

    final linksSource = data?['links'] ?? root?['links'];
    final links = linksSource is Map
        ? Map<String, dynamic>.from(linksSource)
        : null;
    final next = links?['next']?.toString().trim() ?? '';
    final hasNext = next.isNotEmpty && next.toLowerCase() != 'null';
    last ??= hasNext ? current + 1 : current;

    return ProductsPage(
      products: products,
      currentPage: current < 1 ? 1 : current,
      lastPage: last < current ? current : last,
    );
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString());
}

List<dynamic> _extractList(dynamic response) {
  if (response is List) return response;

  if (response is! Map) return const [];

  final root = Map<String, dynamic>.from(response);

  // { products: [...] } or { items: [...] }
  for (final key in const ['products', 'items', 'result', 'results']) {
    final value = root[key];
    if (value is List) return value;
  }

  final data = root['data'];
  if (data is List) return data;

  if (data is Map) {
    final nested = Map<String, dynamic>.from(data);
    for (final key in const [
      'products',
      'items',
      'data',
      'result',
      'results',
    ]) {
      final value = nested[key];
      if (value is List) return value;
    }

    // { data: { category: { products: [...] } } }
    final category = nested['category'];
    if (category is Map) {
      final products = category['products'] ?? category['items'];
      if (products is List) return products;
    }
  }

  return const [];
}
