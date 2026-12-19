import 'package:delibox/features/store/models/store_response_model.dart';
import '../models/best_seller_model.dart';
import '../../../service/api/api_service.dart';
import '../../product/data/models/product_item_model.dart';

class StoreScreenRepository {
  final ApiService _apiService;

  StoreScreenRepository(this._apiService);

  Future<StoreResponseModel> getStoreDetails(
    String serviceId,
    String storeId,
  ) async {
    return await _apiService.getStoresCategory(serviceId, storeId);
  }

  Future<List<ProductItemModel>> getProducts(
    String serviceId,
    String storeId,
  ) async {
    final response =
        await _apiService.getProductsByServiceAndStore(serviceId, storeId);
    return response.products;
  }

  Future<List<BestSellerModel>> getBestSalesProducts(
    String serviceId,
    String storeId,
  ) async {
    final response =
        await _apiService.getBestSalesProducts(serviceId, storeId);
    return response.items;
  }

  Future<List<ProductItemModel>> getProductsByCategory({
    required String serviceId,
    required String storeId,
    required int categoryId,
  }) async {
    final response = await _apiService.getProductsByStoreCategory(
      serviceId,
      storeId,
      categoryId.toString(),
    );
    return response.products;
  }
}
