import 'package:deli_box/core/network/dio_client.dart';
import '../../../product/data/models/product_item_model.dart';
import '../models/sub_category_model.dart';
// استيردي أيضاً موديل المنتجات لديكِ

class SubCategoryApiService {
  final DioClient _dioClient = DioClient();

  // جلب المتاجر التابعة للخدمة
  Future<List<StoreItemModel>> getStoresByService(String serviceId) async {
    try {
      final response = await _dioClient.dio.get("/api/v1/client/services/$serviceId/stores");

      final List data = response.data;
      return data.map((jsonItem) => StoreItemModel.fromJson(jsonItem)).toList();
    } catch (e) {
      throw Exception("فشل في جلب متاجر هذه الخدمة: $e");
    }
  }

  // الدالة الجديدة: جلب المنتجات الخاصة بالمتجر عند الضغط عليه
  Future<List<ProductItemModel>> getProductsByServiceAndStore(String serviceId, String storeId) async {
    try {
      final response = await _dioClient.dio.get("/api/v1/client/services/$serviceId/stores/$storeId/products");

      // التأكد من استخراج الـ List من الـ Response بشكل صحيح (سواء كانت مباشرة أو داخل data)
      final responseData = response.data;
      final List data = responseData is Map
          ? (responseData['data'] ?? [])
          : responseData;

      return data.map((jsonItem) => ProductItemModel.fromJson(jsonItem)).toList();
    } catch (e) {
      throw Exception("فشل في جلب منتجات هذا المتجر: $e");
    }
  }
}