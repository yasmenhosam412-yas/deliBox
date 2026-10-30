import '../models/sub_category_model.dart';
import '../web_services/sub_category_api_service.dart';

class SubCategoryRepository {
  final SubCategoryApiService _apiService;

  SubCategoryRepository(this._apiService);

  Future<List<StoreItemModel>> getStoresByService(int serviceId) async {
    return await _apiService.fetchStoresByService(serviceId);
  }
}