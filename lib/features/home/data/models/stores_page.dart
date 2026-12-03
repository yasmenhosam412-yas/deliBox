import 'sub_category_model.dart';

/// One page of `GET /services/{serviceId}/stores`.
class StoresPage {
  final List<StoreItemModel> stores;
  final int currentPage;
  final int lastPage;

  const StoresPage({
    required this.stores,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;

  factory StoresPage.fromJson(dynamic response) {
    final sources = <Map<String, dynamic>>[];
    final storesData = _extractStoreList(response, sources);

    if (storesData == null) {
      throw FormatException(
        'استجابة المتاجر غير متوقعة: ${response.runtimeType}',
      );
    }

    final stores = storesData.whereType<Map>().map((storeJson) {
      return StoreItemModel.fromJson(Map<String, dynamic>.from(storeJson));
    }).toList();

    final current =
        _firstInt(sources, const ['current_page', 'currentPage']) ?? 1;
    var last = _firstInt(sources, const ['last_page', 'lastPage']);
    last ??= _lastPageFromTotal(sources, current);
    if (last == null && _hasNextPage(sources)) last = current + 1;
    last ??= current;

    final safeCurrent = current < 1 ? 1 : current;
    return StoresPage(
      stores: stores,
      currentPage: safeCurrent,
      lastPage: last < safeCurrent ? safeCurrent : last,
    );
  }
}

/// Walks `{data: {stores: [...]}}`, `{data: {data: [...]}}`, and a bare list.
/// [sources] collects every map that may hold `current_page` / `last_page`.
List<dynamic>? _extractStoreList(
  dynamic node,
  List<Map<String, dynamic>> sources, [
  int depth = 0,
]) {
  if (node is List) return node;
  if (node is! Map || depth > 4) return null;

  final map = Map<String, dynamic>.from(node);
  sources.add(map);

  for (final key in const ['stores', 'items', 'results']) {
    final value = map[key];
    if (value is List) return value;
    if (value is Map) {
      final nested = Map<String, dynamic>.from(value);
      sources.add(nested);
      final inner = nested['data'] ?? nested['stores'] ?? nested['items'];
      if (inner is List) return inner;
    }
  }

  final data = map['data'];
  if (data is List) return data;
  if (data is Map) return _extractStoreList(data, sources, depth + 1);
  return null;
}

int? _firstInt(List<Map<String, dynamic>> sources, List<String> keys) {
  for (final source in sources.reversed) {
    for (final map in _pageMaps(source)) {
      for (final key in keys) {
        final value = _toInt(map[key]);
        if (value != null) return value;
      }
    }
  }
  return null;
}

int? _lastPageFromTotal(List<Map<String, dynamic>> sources, int current) {
  final total = _firstInt(sources, const ['total']);
  final perPage = _firstInt(sources, const ['per_page', 'perPage']);
  if (total == null || perPage == null || perPage <= 0) return null;
  if (total <= 0) return current;
  final pages = (total / perPage).ceil();
  return pages < 1 ? 1 : pages;
}

bool _hasNextPage(List<Map<String, dynamic>> sources) {
  for (final source in sources.reversed) {
    for (final map in _pageMaps(source)) {
      final links = map['links'];
      if (links is Map) {
        if (_isNextLink(links['next'])) return true;
      } else if (links is List) {
        for (final link in links.whereType<Map>()) {
          final label = link['label']?.toString().toLowerCase() ?? '';
          final isNext = label.contains('next') || label.contains('»');
          if (isNext && _isNextLink(link['url'])) return true;
        }
      }
      if (_isNextLink(map['next_page_url']) || _isNextLink(map['next'])) {
        return true;
      }
    }
  }
  return false;
}

List<Map<String, dynamic>> _pageMaps(Map<String, dynamic> source) {
  final maps = <Map<String, dynamic>>[source];
  for (final key in const ['meta', 'pagination']) {
    final value = source[key];
    if (value is Map) maps.add(Map<String, dynamic>.from(value));
  }
  return maps;
}

bool _isNextLink(dynamic value) {
  if (value == null) return false;
  final next = value.toString().trim();
  return next.isNotEmpty && next.toLowerCase() != 'null';
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString());
}
