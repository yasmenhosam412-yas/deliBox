import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../../orders/models/created_order_response.dart';
import '../../orders/models/order_model.dart';
import '../../product/data/models/payment_destination_model.dart';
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
      "notes": notes ?? '',
      if (options != null && options.isNotEmpty) "options_json": options,
    };

    final response = await _apiService.addToCart(body: body);
    if (!response.success) {
      final message = response.message.trim();
      throw DioException(
        requestOptions: RequestOptions(path: '/cart/items'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/cart/items'),
          statusCode: 422,
          data: {
            'success': false,
            'message': message.isEmpty
                ? 'تعذر إضافة المنتج للسلة'
                : message,
          },
        ),
      );
    }
    return response;
  }

  /// حذف عنصر معين من السلة
  Future<CartResponseModel> removeItem(String itemId) async {
    return _apiService.removeCartItem(itemId);
  }

  /// مسح السلة بالكامل
  Future<CartResponseModel> clearCart() async {
    return _apiService.clearCart();
  }

  /// أرقام التحويل من `GET /payment-destinations`.
  Future<List<PaymentDestinationModel>> getPaymentDestinations() async {
    final response = await _apiService.getPaymentDestinations();
    if (response is Map && response['success'] == false) {
      final message = response['message']?.toString().trim() ?? '';
      throw CheckoutException(
        message.isEmpty ? 'تعذر تحميل أرقام التحويل' : message,
      );
    }
    return PaymentDestinationModel.listFromResponse(response);
  }

  /// إتمام الطلب (POST /orders).
  ///
  /// عند وجود [transferReceipt] (دفع بالتحويل) يُرسل الطلب كـ multipart
  /// ويُرفق الإيصال في الحقل `payment_image`.
  Future<CheckoutResult> checkoutOrder({
    required Map<String, dynamic> body,
    File? transferReceipt,
  }) async {
    final CreatedOrderResponse response;
    if (transferReceipt != null) {
      final form = FormData.fromMap({
        ...body,
        'payment_image': await MultipartFile.fromFile(
          transferReceipt.path,
          filename: transferReceipt.path.split(RegExp(r'[\\/]')).last,
        ),
      });
      final raw = await DioClient().dio.post('/orders', data: form);
      response = CreatedOrderResponse.fromJson(raw.data);
    } else {
      response = await _apiService.createOrder(body: body);
    }

    if (!response.success) {
      throw CheckoutException(response.message);
    }

    return CheckoutResult(
      message: response.message,
      orderId: response.orderId,
      order: response.order,
    );
  }
}

class CheckoutResult {
  final String message;
  final int? orderId;
  final OrderModel? order;

  const CheckoutResult({
    required this.message,
    this.orderId,
    this.order,
  });
}

/// يُرمى عندما يُرجع السيرفر success = false مع HTTP 200.
class CheckoutException implements Exception {
  final String message;
  const CheckoutException(this.message);

  @override
  String toString() => message;
}
