import '../../../store/models/store_response_model.dart';
import '../models/sub_category_model.dart';
import '../web_services/sub_category_api_service.dart';

class SubCategoryRepository {
  final SubCategoryApiService _apiService;

  SubCategoryRepository(this._apiService);

  // جلب قائمة المتاجر التابعة للخدمة
  Future<List<StoreItemModel>> getStoresByService(String serviceId) async {
    return await _apiService.getStoresByService(serviceId);
  }

  // جلب تفاصيل المتجر والأقسام الخاصة به
  Future<StoreResponseModel> getStoreDetails(String serviceId, String storeId) async {
    final response = await _apiService.getStoresCategory(serviceId, storeId);
    return StoreResponseModel.fromJson(response);
  }
}