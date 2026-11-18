import '../../../service/api/api_service.dart';
import '../models/cart_response_model.dart';

class CartRepository {
  final ApiService _apiService;

  CartRepository(this._apiService);

  /// جلب بيانات السلة
  Future<CartResponseModel> getCart() async {
    final response = await _apiService.getCart();
    // تحويل الـ Map القادم من ApiService إلى CartResponseModel
    return CartResponseModel.fromJson(response as Map<String, dynamic>);
  }

  /// إضافة منتج للسلة أو تحديث الكمية
  Future<CartResponseModel> addToCart({
    required int productId,
    required int quantity,
    String? notes,
    List<Map<String, dynamic>>? options,
  }) async {
    final Map<String, dynamic> body = {
      "product_id": productId,
      "quantity": quantity,
      if (notes != null && notes.isNotEmpty) "notes": notes,
      if (options != null) "options_json": options,
    };

    final response = await _apiService.addToCart(body: body);
    return CartResponseModel.fromJson(response as Map<String, dynamic>);
  }

  /// حذف عنصر معين من السلة
  Future<CartResponseModel> removeItem(String itemId) async {
    final response = await _apiService.removeCartItem(itemId);
    return CartResponseModel.fromJson(response as Map<String, dynamic>);
  }

  /// مسح السلة بالكامل
  Future<CartResponseModel> clearCart() async {
    final response = await _apiService.clearCart();
    return CartResponseModel.fromJson(response as Map<String, dynamic>);
  }

  /// إتمام الطلب
  Future<CartResponseModel> checkoutOrder(
      {required Map<String, dynamic> body}) async {
    final response = await _apiService.createOrder(body: body);
    return CartResponseModel.fromJson(response as Map<String, dynamic>);
  }
}