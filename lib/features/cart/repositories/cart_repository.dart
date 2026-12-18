import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../../orders/models/order_model.dart';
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
        'payment_image': await MultipartFile.fromFile(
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
    final parsed = OrderModel.fromResponse(json);
    var orderId = parsed != null && parsed.id > 0 ? parsed.id : null;
    if (orderId == null && data is Map) {
      orderId = _toInt(data['id'] ?? data['order_id']);
      final nested = data['order'];
      if (orderId == null && nested is Map) {
        orderId = _toInt(nested['id']);
      }
    }

    return CheckoutResult(
      message: json['message']?.toString() ?? '',
      orderId: orderId,
      order: parsed != null && parsed.id > 0 ? parsed : null,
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
