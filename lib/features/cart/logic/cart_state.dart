import '../models/cart_response_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

/// Shown only for the very first load (or a manual retry after an error).
class CartLoading extends CartState {}

class CartSuccess extends CartState {
  final CartResponseModel cartModel;

  /// True while an add / update / remove / clear request is in flight.
  /// The current cart stays on screen so the list never "flashes".
  final bool isUpdating;

  /// One-shot message set when an action (not the initial load) failed.
  /// The cart on screen is still the last known good one.
  final String? errorMessage;

  CartSuccess(this.cartModel, {this.isUpdating = false, this.errorMessage});

  CartSuccess copyWith({
    CartResponseModel? cartModel,
    bool? isUpdating,
    String? errorMessage,
  }) {
    return CartSuccess(
      cartModel ?? this.cartModel,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage,
    );
  }
}

class CartError extends CartState {
  final String message;

  /// True when the failure was caused by the connection (offline / timeout).
  final bool isNetworkError;

  CartError(this.message, {this.isNetworkError = false});
}
