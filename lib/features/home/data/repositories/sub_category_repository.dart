import '../../../../service/api/api_service.dart';
import '../../../store/models/store_response_model.dart';
import '../models/sub_category_model.dart';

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
}

class SubCategoryRepository {
  final ApiService _apiService;

  SubCategoryRepository(this._apiService);

  Future<StoresPage> getStoresByService(
    String serviceId, {
    int page = 1,
  }) async {
    final response = await _apiService.getStoresByService(serviceId, page: page);
    return _parseStoresPage(response, page);
  }

  StoresPage _parseStoresPage(dynamic response, int page) {
    dynamic storesData = response;
    Map<String, dynamic>? root;
    if (response is Map) {
      root = Map<String, dynamic>.from(response);
      storesData = root['data'] ?? root['stores'];
      if (storesData is Map) {
        storesData = storesData['stores'];
      }
    }

    if (storesData is! List) {
      throw FormatException(
        'استجابة المتاجر غير متوقعة: ${storesData.runtimeType}',
      );
    }

    final stores = storesData.map((storeJson) {
      return StoreItemModel.fromJson(Map<String, dynamic>.from(storeJson));
    }).toList();

    final data = root?['data'] is Map
        ? Map<String, dynamic>.from(root!['data'] as Map)
        : root;
    final metaSource = data?['meta'] ?? root?['meta'];
    final meta = metaSource is Map
        ? Map<String, dynamic>.from(metaSource)
        : const <String, dynamic>{};
    final current = _toInt(meta['current_page']) ?? page;
    final last = _toInt(meta['last_page']) ?? current;

    return StoresPage(
      stores: stores,
      currentPage: current < 1 ? 1 : current,
      lastPage: last < current ? current : last,
    );
  }

  Future<StoreResponseModel> getStoreDetails(
    String serviceId,
    String storeId,
  ) async {
    try {
      return await _apiService.getStoresCategory(serviceId, storeId);
    } catch (e) {
      rethrow;
    }
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString());
}