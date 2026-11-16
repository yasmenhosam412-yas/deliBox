import 'package:delibox/features/store/models/store_response_model.dart';
import '../../../service/api/api_service.dart';
import '../../product/data/models/product_item_model.dart';

class StoreScreenRepository {
  final ApiService _apiService;

  StoreScreenRepository(this._apiService);

  Future<StoreResponseModel> getStoreDetails(String serviceId, String storeId) async {
    return await _apiService.getStoresCategory(serviceId, storeId);
  }

  Future<List<ProductItemModel>> getProducts(String serviceId, String storeId) async {
    final response = await _apiService.getProductsByServiceAndStore(serviceId, storeId);

    // التحقق الذكي لفك الـ List سواء جاءت مباشرة أو داخل Map
    List<dynamic> productsList = [];

    if (response is List) {
      productsList = response;
    } else if (response is Map) {
      // البحث عن المفتاح الذي يحتوي على المنتجات
      productsList = response['data'] ?? response['products'] ?? response['items'] ?? [];
    }

    return productsList
        .map((productJson) => ProductItemModel.fromJson(Map<String, dynamic>.from(productJson)))
        .toList();
  }
}