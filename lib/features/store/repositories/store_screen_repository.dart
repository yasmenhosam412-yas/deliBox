import '../../../service/api/api_service.dart';
import '../../product/data/models/product_item_model.dart';
// تأكدي من استيراد موديل استجابة المتجر والأقسام الذي أنشأناه سابقاً
// import '../models/sub_category_model.dart';

class StoreScreenRepository {
final ApiService _apiService;

StoreScreenRepository(this._apiService);

// 1. أضيفي هذه الدالة لحل المشكلة (جلب تفاصيل المتجر والأقسام)
Future<dynamic> getStoreDetails(String serviceId, String storeId) async {
return await _apiService.getStoresCategory(serviceId, storeId);
}

// 2. دالة جلب المنتجات الموجودة مسبقاً
Future<List<ProductItemModel>> getProducts(String serviceId, String storeId) async {
return await _apiService.getProductsByServiceAndStore(serviceId, storeId);
}
}