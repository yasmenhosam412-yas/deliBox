import '../../../../service/api/api_service.dart';
import '../../../store/models/store_response_model.dart';
import '../models/sub_category_model.dart';

class SubCategoryRepository {
  final ApiService _apiService;

  SubCategoryRepository(this._apiService);

  Future<List<StoreItemModel>> getStoresByService(String serviceId) async {
    try {
      final response = await _apiService.getStoresByService(serviceId);

      dynamic storesData = response;

      // التعامل الآمن مع استجابة السيرفر سواء كانت Map تحتوي على مفتاح data أو stores
      if (response is Map) {
        storesData = response['data'] ?? response['stores'];
        if (storesData is Map) {
          storesData = storesData['stores'];
        }
      }

      // التأكد من أن البيانات الناتجة هي عبارة عن قائمة (List)
      if (storesData is! List) {
        throw FormatException('استجابة المتاجر غير متوقعة: ${storesData.runtimeType}');
      }

      // تحويل العناصر إلى Model
      return storesData.map((storeJson) {
        return StoreItemModel.fromJson(Map<String, dynamic>.from(storeJson));
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<StoreResponseModel> getStoreDetails(String serviceId, String storeId) async {
    try {
      return await _apiService.getStoresCategory(serviceId, storeId);
    } catch (e) {
      rethrow;
    }
  }
}