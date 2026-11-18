import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../models/cart_response_model.dart';
import '../repositories/cart_repository.dart';
import 'cart_state.dart';

/// Cart logic with an *optimistic* UI:
///
/// * quantity changes, removals and "clear" update the screen instantly;
/// * quantity taps are debounced, so tapping "+" five times sends **one**
///   request with the final quantity;
/// * if the server rejects a change, the cart is reloaded (rolled back) and an
///   error message is shown.
class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;

  CartCubit(this._cartRepository) : super(CartInitial());

  static const Duration _quantityDebounce = Duration(milliseconds: 450);

  /// Message of the last failed action, for callers outside the cart screen.
  String? lastError;

  // Debounced quantity updates, keyed by cart item id.
  final Map<int, Timer> _quantityTimers = {};
  final Map<int, int> _pendingQuantities = {};

  // Requests currently running against the server.
  int _inFlight = 0;

  /// True while local (optimistic) changes haven't been confirmed yet.
  bool get _hasPendingChanges => _quantityTimers.isNotEmpty || _inFlight > 0;

  /// Number of items currently in the cart (used for badges, etc.).
  int get itemCount {
    final s = state;
    return s is CartSuccess ? (s.cartModel.data?.itemCount ?? 0) : 0;
  }

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  /// Loads the cart.
  ///
  /// The full-screen loader is shown only when there is no cart on screen yet.
  /// Pass [silent] to never show it (pull-to-refresh, background syncs).
  Future<void> fetchCart({bool silent = false}) async {
    final current = state;
    final hasCart = current is CartSuccess;

    if (!silent && !hasCart) emit(CartLoading());

    try {
      final cartResponse = await _cartRepository.getCart();
      if (isClosed) return;

      // The user changed something while this request was running; the
      // response is already outdated. The pending change will re-sync.
      if (_hasPendingChanges) return;

      emit(CartSuccess(cartResponse));
    } catch (e) {
      if (isClosed) return;
      _log('fetchCart', e);
      final message = ApiExceptionHandler.getErrorMessage(e);
      if (hasCart) {
        emit(
          (state as CartSuccess).copyWith(
            isUpdating: false,
            errorMessage: message,
          ),
        );
      } else {
        emit(
          CartError(
            message,
            isNetworkError: ApiExceptionHandler.isNetworkError(e),
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Add (from product screens)
  // ---------------------------------------------------------------------------

  /// Adds a product to the cart (or sets its quantity, depending on backend).
  /// Returns `true` on success.
  Future<bool> addProductToCart({
    required int productId,
    required int quantity,
    String? notes,
    dynamic options,
  }) async {
    final current = state;
    if (current is CartSuccess) emit(current.copyWith(isUpdating: true));

    _inFlight++;
    try {
      await _cartRepository.addToCart(
        productId: productId,
        quantity: quantity,
        notes: notes,
        options: options,
      );
    } catch (e) {
      _inFlight--;
      _log('addProductToCart', e);
      lastError = ApiExceptionHandler.getErrorMessage(e);
      if (!isClosed && state is CartSuccess) {
        emit(
          (state as CartSuccess).copyWith(
            isUpdating: false,
            errorMessage: lastError,
          ),
        );
      }
      return false;
    }
    _inFlight--;

    await fetchCart(silent: true);
    return true;
  }

  // ---------------------------------------------------------------------------
  // Quantity (optimistic + debounced)
  // ---------------------------------------------------------------------------

  /// Changes the quantity of an existing cart line. A quantity lower than 1
  /// removes the line. The screen updates immediately.
  void updateItemQuantity(CartItemModel item, int newQuantity) {
    if (newQuantity < 1) {
      removeCartItem(item.id.toString());
      return;
    }

    final changed = _mutateLocally(
      (items) => [
        for (final i in items)
          if (i.id == item.id) i.copyWith(quantity: newQuantity) else i,
      ],
    );
    if (!changed) return;

    _pendingQuantities[item.id] = newQuantity;
    _quantityTimers[item.id]?.cancel();
    _quantityTimers[item.id] = Timer(
      _quantityDebounce,
      () => _flushQuantity(item.id),
    );
  }

  Future<void> _flushQuantity(int itemId) async {
    _quantityTimers.remove(itemId);
    final quantity = _pendingQuantities.remove(itemId);
    if (quantity == null || isClosed) return;

    final item = _findItem(itemId);
    if (item == null) return;

    _inFlight++;
    try {
      await _cartRepository.addToCart(
        productId: item.product?.id ?? 0,
        quantity: quantity,
        notes: item.notes,
        options: item.requestOptions,
      );
    } catch (e) {
      _inFlight--;
      await _rollback(e);
      return;
    }
    _inFlight--;

    await _syncIfIdle();
  }

  // ---------------------------------------------------------------------------
  // Remove / clear (optimistic)
  // ---------------------------------------------------------------------------

  Future<bool> removeCartItem(String itemId) async {
    final id = int.tryParse(itemId);

    if (id != null) {
      _quantityTimers.remove(id)?.cancel();
      _pendingQuantities.remove(id);
      _mutateLocally((items) => items.where((i) => i.id != id).toList());
    }

    _inFlight++;
    try {
      await _cartRepository.removeItem(itemId);
    } catch (e) {
      _inFlight--;
      await _rollback(e);
      return false;
    }
    _inFlight--;

    await _syncIfIdle();
    return true;
  }

  Future<bool> clearCart() async {
    for (final timer in _quantityTimers.values) {
      timer.cancel();
    }
    _quantityTimers.clear();
    _pendingQuantities.clear();

    _mutateLocally((_) => <CartItemModel>[]);

    _inFlight++;
    try {
      await _cartRepository.clearCart();
    } catch (e) {
      _inFlight--;
      await _rollback(e);
      return false;
    }
    _inFlight--;

    await _syncIfIdle();
    return true;
  }

  /// Clears local cart data (call on logout).
  void reset() {
    for (final timer in _quantityTimers.values) {
      timer.cancel();
    }
    _quantityTimers.clear();
    _pendingQuantities.clear();
    emit(CartInitial());
  }

  @override
  Future<void> close() {
    for (final timer in _quantityTimers.values) {
      timer.cancel();
    }
    _quantityTimers.clear();
    return super.close();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Prints the raw error in debug builds only; users see the friendly
  /// message from [ApiExceptionHandler].
  void _log(String where, Object error) {
    if (kDebugMode) debugPrint('❌ CartCubit.$where: $error');
  }

  CartItemModel? _findItem(int id) {
    final s = state;
    if (s is! CartSuccess) return null;
    final items = s.cartModel.data?.items ?? const <CartItemModel>[];
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Applies [transform] to the items of the cart on screen and emits it.
  /// Returns `false` when there is no cart to change.
  bool _mutateLocally(
    List<CartItemModel> Function(List<CartItemModel> items) transform,
  ) {
    final s = state;
    if (s is! CartSuccess) return false;
    final data = s.cartModel.data;
    if (data == null) return false;

    final newItems = transform(data.items);
    final newData = data.copyWithItems(newItems);

    emit(
      CartSuccess(
        s.cartModel.copyWith(data: newData),
        isUpdating: true,
        errorMessage: null,
      ),
    );
    return true;
  }

  /// After a confirmed change, reload from the server once nothing else is
  /// waiting, so totals and ids are exactly what the backend has.
  Future<void> _syncIfIdle() async {
    if (_hasPendingChanges || isClosed) return;
    await fetchCart(silent: true);
  }

  /// A change was rejected: drop every pending edit, reload the real cart and
  /// tell the user.
  Future<void> _rollback(Object error) async {
    _log('rollback', error);
    final message = ApiExceptionHandler.getErrorMessage(error);
    lastError = message;

    for (final timer in _quantityTimers.values) {
      timer.cancel();
    }
    _quantityTimers.clear();
    _pendingQuantities.clear();

    if (isClosed) return;

    await fetchCart(silent: true);
    if (isClosed) return;

    final s = state;
    // fetchCart may already have reported a load error; don't show it twice.
    if (s is CartSuccess && s.errorMessage == null) {
      emit(s.copyWith(isUpdating: false, errorMessage: message));
    }
  }
}
