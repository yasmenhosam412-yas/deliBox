import 'package:dio/dio.dart';
import '../../../service/api/api_service.dart';
import '../models/cart_response_model.dart';

class CartRepository {
  final ApiService _apiService;

  CartRepository(this._apiService);

  Future<CartResponseModel> getCart() async {
    return await _apiService.getCart();
  }

  Future<dynamic> addToCart({
    required int productId,
    required int quantity,
    String? notes,
    dynamic options,
  }) async {
    final Map<String, dynamic> body = {
      "product_id": productId,
      "quantity": quantity,
      if (notes != null && notes.isNotEmpty) "notes": notes,
      if (options != null) "options": options,
    };
    return await _apiService.addToCart(body: body);
  }

  Future<dynamic> removeItem(String itemId) async {
    return await _apiService.removeCartItem(itemId);
  }

  Future<dynamic> clearCart() async {
    return await _apiService.clearCart();
  }

  Future<dynamic> checkoutOrder({required Map<String, dynamic> body}) async {
    return await _apiService.createOrder(body: body);
  }
}