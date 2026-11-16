import '../models/cart_response_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartSuccess extends CartState {
  final CartResponseModel cartModel;
  CartSuccess(this.cartModel);
}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}