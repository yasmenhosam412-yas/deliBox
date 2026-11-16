import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;

  CartCubit(this._cartRepository) : super(CartInitial()) {
    fetchCart();
  }

  void fetchCart() async {
    emit(CartLoading());
    try {
      final cartResponse = await _cartRepository.getCart();
      emit(CartSuccess(cartResponse));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  void addProductToCart({
    required int productId,
    required int quantity,
    String? notes,
    dynamic options,
  }) async {
    emit(CartLoading());
    try {
      await _cartRepository.addToCart(
        productId: productId,
        quantity: quantity,
        notes: notes,
        options: options,
      );

      fetchCart();

    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  void removeCartItem(String itemId) async {
    emit(CartLoading());
    try {
      await _cartRepository.removeItem(itemId);
      fetchCart();
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }

  void clearCart() async {
    emit(CartLoading());
    try {
      await _cartRepository.clearCart();
      fetchCart();
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }
}