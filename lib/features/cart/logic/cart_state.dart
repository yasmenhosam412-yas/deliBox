import '../../orders/models/order_model.dart';
import '../models/cart_response_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartSuccess extends CartState {
  final CartResponseModel cartModel;
  final bool isUpdating;
  final String? errorMessage;

  CartSuccess({
    required this.cartModel,
    this.isUpdating = false,
    this.errorMessage,
  });

  CartSuccess copyWith({
    CartResponseModel? cartModel,
    bool? isUpdating,
    String? errorMessage,
  }) {
    return CartSuccess(
      cartModel: cartModel ?? this.cartModel,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage,
    );
  }
}

/// تم إنشاء الطلب بنجاح. يمتد من CartSuccess حتى تبقى الشاشة معروضة
/// ويُستخدم الـ listener لإظهار تأكيد الطلب مرة واحدة.
class CartCheckoutSuccess extends CartSuccess {
  final int? orderId;
  final OrderModel? order;
  final String message;

  CartCheckoutSuccess({
    required super.cartModel,
    this.orderId,
    this.order,
    this.message = '',
  });
}

class CartError extends CartState {
  final String message;
  final bool isNetworkError;

  CartError(this.message, {this.isNetworkError = false});
}
