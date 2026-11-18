import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_response_model.dart';
import '../repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;
  final Map<int, Timer> _quantityTimers = {};

  CartCubit(this._cartRepository) : super(CartInitial());

  /// 1. جلب بيانات السلة
  Future<void> fetchCart({bool silent = false}) async {
    if (!silent) emit(CartLoading());
    try {
      final response = await _cartRepository.getCart();
      emit(CartSuccess(cartModel: response));
    } catch (e) {
      emit(CartError("فشل تحميل السلة",
          isNetworkError: e.toString().contains('SocketException')));
    }
  }

  /// 2. دالة الإضافة الأساسية (التي تسببت في الخطأ في unified_products_screen)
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
      // تحديث الحالة بالسلة الجديدة القادمة من السيرفر
      emit(CartSuccess(cartModel: response, isUpdating: false));
    } catch (e) {
      if (state is CartSuccess) {
        emit((state as CartSuccess).copyWith(
          isUpdating: false,
          errorMessage: "عذراً، تعذر إضافة المنتج",
        ));
      } else {
        emit(CartError("فشل الإضافة للسلة"));
      }
      rethrow; // لإتاحة الفرصة للـ UI للإمساك بالخطأ وعرض SnackBar
    }
  }

  /// 3. تحديث الكمية (للعناصر الموجودة بالفعل في السلة)
  void updateItemQuantity(CartItemModel item, int newQuantity) {
    if (newQuantity < 1) return;

    final currentState = state;
    if (currentState is CartSuccess) {
      final currentData = currentState.cartModel.data;
      if (currentData != null) {
        // Optimistic UI Update
        final newItems = currentData.items.map((i) =>
        i.id == item.id ? i.copyWith(quantity: newQuantity) : i).toList();

        final updatedModel = currentState.cartModel.copyWith(
            data: currentData.copyWithItems(newItems));

        emit(currentState.copyWith(cartModel: updatedModel, isUpdating: true));

        // Debounce لتقليل الطلبات المرسلة للسيرفر
        _quantityTimers[item.id]?.cancel();
        _quantityTimers[item.id] = Timer(const Duration(milliseconds: 500), () {
          _sendUpdateToServer(item, newQuantity);
        });
      }
    }
  }

  Future<void> _sendUpdateToServer(CartItemModel item, int quantity) async {
    try {
      await _cartRepository.addToCart(
        productId: item.product.id,
        quantity: quantity,
        notes: item.notes,
        options: item.optionsJson.whereType<Map<String, dynamic>>().toList(),
      );
      final freshCart = await _cartRepository.getCart();
      if (!isClosed) emit(CartSuccess(cartModel: freshCart, isUpdating: false));
    } catch (e) {
      if (!isClosed && state is CartSuccess) {
        emit((state as CartSuccess).copyWith(
            isUpdating: false, errorMessage: "تعذر التحديث"));
        fetchCart(silent: true);
      }
    }
  }

  Future<void> clearCart() async {
    emit(CartLoading());
    try {
      await _cartRepository.clearCart();
      fetchCart();
    } catch (e) {
      emit(CartError("فشل إفراغ السلة"));
    }
  }

  @override
  Future<void> close() {
    _quantityTimers.values.forEach((t) => t.cancel());
    return super.close();
  }
}