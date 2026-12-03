import '../../../../service/api/api_service.dart';
import '../../../store/models/store_response_model.dart';
import '../models/stores_page.dart';

export '../models/stores_page.dart';

class SubCategoryRepository {
  final ApiService _apiService;

  SubCategoryRepository(this._apiService);

  Future<StoresPage> getStoresByService(
    String serviceId, {
    int page = 1,
  }) async {
    return _apiService.getStoresByService(serviceId, page: page);
  }

  Future<StoreResponseModel> getStoreDetails(
    String serviceId,
    String storeId,
  ) async {
    return _apiService.getStoresCategory(serviceId, storeId);
  }
}
