import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../models/cart_response_model.dart';
import '../repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;

  /// كميات عُدّلت محلياً (item.id -> quantity).
  /// لا تُرسل للسيرفر عند التعديل؛ تُرسل مع الطلب عند الدفع.
  final Map<int, int> _localQuantities = {};

  CartCubit(this._cartRepository) : super(CartInitial());

  /// 1. جلب بيانات السلة
  ///
  /// [silent] لا يعرض مؤشر تحميل. عند فشل التحديث الصامت نُبقي السلة الحالية
  /// ظاهرة ونعرض رسالة خطأ فقط (بدل استبدال الشاشة بالكامل)، إلا إذا كان
  /// [keepCartOnError] = false.
  Future<void> fetchCart({
    bool silent = false,
    bool? keepCartOnError,
  }) async {
    if (!silent) emit(CartLoading());
    try {
      final response = await _cartRepository.getCart();
      if (isClosed) return;
      emit(CartSuccess(cartModel: _withLocalQuantities(response)));
    } catch (e) {
      if (isClosed) return;

      final message = _loadErrorMessage(e);
      final current = state;
      if ((keepCartOnError ?? silent) && current is CartSuccess) {
        emit(current.copyWith(isUpdating: false, errorMessage: message));
      } else {
        emit(CartError(message, isNetworkError: _isNetworkError(e)));
      }
    }
  }

  bool _isNetworkError(Object e) =>
      ApiExceptionHandler.isNetworkError(e) ||
      e.toString().contains('SocketException');

  String _loadErrorMessage(Object e) {
    if (_isNetworkError(e)) {
      return "لا يوجد اتصال بالإنترنت، تأكد من اتصالك ثم حاول مرة أخرى";
    }
    if (e is DioException) return ApiExceptionHandler.getErrorMessage(e);
    return "تعذر تحميل السلة، حاول مرة أخرى";
  }

  /// 2. إضافة منتج للسلة (من شاشات المنتجات)
  Future<void> addToCart({
    required int productId,
    required int quantity,
    String? notes,
    List<Map<String, dynamic>>? options,
  }) async {
    // إذا كانت السلة محملة بالفعل، نظهر مؤشر تحديث علوي
    if (state is CartSuccess) {
      emit((state as CartSuccess).copyWith(isUpdating: true));
    } else {
      emit(CartLoading());
    }

    try {
      final response = await _cartRepository.addToCart(
        productId: productId,
        quantity: quantity,
        notes: notes,
        options: options,
      );
      emit(CartSuccess(cartModel: _withLocalQuantities(response)));
    } catch (e) {
      if (state is CartSuccess) {
        emit(
          (state as CartSuccess).copyWith(
            isUpdating: false,
            errorMessage: "عذراً، تعذر إضافة المنتج",
          ),
        );
      } else {
        emit(
          CartError(
            e is DioException
                ? ApiExceptionHandler.getErrorMessage(e)
                : "تعذر الإضافة للسلة، حاول مرة أخرى",
            isNetworkError: _isNetworkError(e),
          ),
        );
      }
      rethrow; // لإتاحة الفرصة للـ UI للإمساك بالخطأ وعرض SnackBar
    }
  }

  /// 3. تحديث الكمية محلياً فقط (بدون أي طلب للسيرفر)
  void updateItemQuantity(CartItemModel item, int newQuantity) {
    if (newQuantity < 1) return;

    final currentState = state;
    if (currentState is! CartSuccess) return;

    final currentData = currentState.cartModel.data;
    if (currentData == null) return;

    _localQuantities[item.id] = newQuantity;

    final newItems = currentData.items
        .map((i) => i.id == item.id ? i.copyWith(quantity: newQuantity) : i)
        .toList();

    emit(
      currentState.copyWith(
        cartModel: currentState.cartModel.copyWith(
          data: currentData.copyWithItems(newItems),
        ),
      ),
    );
  }

  /// يطبّق الكميات المعدّلة محلياً على بيانات السيرفر حتى لا تُمحى عند التحديث.
  CartResponseModel _withLocalQuantities(CartResponseModel response) {
    final data = response.data;
    if (data == null) return response;

    final serverIds = data.items.map((i) => i.id).toSet();
    _localQuantities.removeWhere((id, _) => !serverIds.contains(id));
    if (_localQuantities.isEmpty) return response;

    final items = data.items.map((i) {
      final quantity = _localQuantities[i.id];
      return quantity == null ? i : i.copyWith(quantity: quantity);
    }).toList();

    return response.copyWith(data: data.copyWithItems(items));
  }

  /// حذف عنصر من السلة: يختفي فوراً محلياً ثم يُحذف من السيرفر.
  Future<void> removeItem(CartItemModel item) async {
    final currentState = state;
    if (currentState is! CartSuccess) return;

    final currentData = currentState.cartModel.data;
    if (currentData == null) return;

    _localQuantities.remove(item.id);

    final newItems = currentData.items.where((i) => i.id != item.id).toList();
    emit(
      currentState.copyWith(
        cartModel: currentState.cartModel.copyWith(
          data: currentData.copyWithItems(newItems),
        ),
      ),
    );

    try {
      await _cartRepository.removeItem(item.id.toString());
    } catch (e) {
      if (isClosed) return;

      // نرجع لحالة السيرفر الحقيقية؛ نعرض الخطأ فقط إذا لم يُحذف العنصر فعلاً.
      await fetchCart(silent: true);
      if (isClosed) return;

      final latest = state;
      if (latest is CartSuccess) {
        final stillInCart =
            latest.cartModel.data?.items.any((i) => i.id == item.id) ?? false;
        if (stillInCart) {
          emit(latest.copyWith(errorMessage: "تعذر حذف المنتج من السلة"));
        }
      }
    }
  }

  Future<void> clearCart() async {
    _localQuantities.clear();
    emit(CartLoading());

    var failed = false;
    try {
      await _cartRepository.clearCart();
    } catch (e) {
      failed = true;
    }

    await fetchCart();
    if (isClosed || !failed) return;

    final latest = state;
    if (latest is CartSuccess &&
        (latest.cartModel.data?.items.isNotEmpty ?? false)) {
      emit(latest.copyWith(errorMessage: "تعذر إفراغ السلة"));
    }
  }

  /// 4. إتمام الطلب
  /// الكميات المعدّلة محلياً تُرسل ضمن `items` في جسم الطلب.
  Future<void> checkout({
    required int addressId,
    String paymentMethod = 'cash_on_delivery',
    String? notes,
    File? transferReceipt,
  }) async {
    final current = state;
    if (current is! CartSuccess || current.isUpdating) return;

    final cartItems = current.cartModel.data?.items ?? const <CartItemModel>[];
    if (cartItems.isEmpty) {
      emit(current.copyWith(errorMessage: "السلة فارغة"));
      return;
    }

    emit(CartSuccess(cartModel: current.cartModel, isUpdating: true));

    try {
      final result = await _cartRepository.checkoutOrder(
        body: {
          'address_id': addressId,
          'payment_method': paymentMethod,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          'items': cartItems.map(_orderItemJson).toList(),
        },
        transferReceipt: transferReceipt,
      );
      if (isClosed) return;

      _localQuantities.clear();
      emit(
        CartCheckoutSuccess(
          cartModel: current.cartModel,
          orderId: result.orderId,
          message: result.message,
        ),
      );
      // السيرفر يفرغ السلة بعد الطلب؛ نعيد جلبها لتظهر الحالة الصحيحة.
      // لو فشل التحديث لا نُبقي السلة القديمة ظاهرة حتى لا يُكرَّر الطلب.
      await fetchCart(silent: true, keepCartOnError: false);
    } catch (e) {
      if (isClosed) return;
      emit(
        CartSuccess(
          cartModel: current.cartModel,
          isUpdating: false,
          errorMessage: _checkoutErrorMessage(e),
        ),
      );
    }
  }

  Map<String, dynamic> _orderItemJson(CartItemModel item) {
    final notes = item.notes;
    return {
      'product_id': item.product.id,
      'quantity': item.quantity,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (item.optionsJson.isNotEmpty) 'options_json': item.optionsJson,
    };
  }

  String _checkoutErrorMessage(Object e) {
    if (e is CheckoutException && e.message.isNotEmpty) return e.message;
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return ApiExceptionHandler.getErrorMessage(e);
    }
    return "تعذر إتمام الطلب، حاول مرة أخرى";
  }
}
