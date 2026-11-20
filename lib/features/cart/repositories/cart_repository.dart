import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../models/cart_response_model.dart';

class CartRepository {
  final ApiService _apiService;

  CartRepository(this._apiService);
  Future<CartResponseModel> getCart() async {
    return _apiService.getCart();
  }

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

    return _apiService.addToCart(body: body);
  }

  /// حذف عنصر معين من السلة
  Future<CartResponseModel> removeItem(String itemId) async {
    return _apiService.removeCartItem(itemId);
  }

  /// مسح السلة بالكامل
  Future<CartResponseModel> clearCart() async {
    return _apiService.clearCart();
  }

  /// إتمام الطلب (POST /orders)
  /// createOrder يُرجع dynamic لذلك نقرأ الـ JSON يدوياً.
  ///
  /// عند وجود [transferReceipt] (دفع بالتحويل) يُرسل الطلب كـ multipart
  /// ويُرفق الإيصال في الحقل `transfer_receipt`.
  Future<CheckoutResult> checkoutOrder({
    required Map<String, dynamic> body,
    File? transferReceipt,
  }) async {
    final dynamic response;
    if (transferReceipt != null) {
      final form = FormData.fromMap({
        ...body,
        'transfer_receipt': await MultipartFile.fromFile(
          transferReceipt.path,
          filename: transferReceipt.path.split(RegExp(r'[\\/]')).last,
        ),
      });
      final raw = await DioClient().dio.post('/orders', data: form);
      response = raw.data;
    } else {
      response = await _apiService.createOrder(body: body);
    }

    final json = response as Map<String, dynamic>;

    if (json['success'] == false) {
      throw CheckoutException(json['message']?.toString() ?? '');
    }

    final data = json['data'];
    return CheckoutResult(
      message: json['message']?.toString() ?? '',
      orderId: data is Map ? _toInt(data['id']) : null,
    );
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}

class CheckoutResult {
  final String message;
  final int? orderId;

  const CheckoutResult({required this.message, this.orderId});
}

/// يُرمى عندما يُرجع السيرفر success = false مع HTTP 200.
class CheckoutException implements Exception {
  final String message;
  const CheckoutException(this.message);

  @override
  String toString() => message;
}
