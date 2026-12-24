import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../../orders/models/order_model.dart';
import '../../orders/models/order_status.dart';
import '../../product/data/models/payment_destination_model.dart';
import '../models/cart_response_model.dart';
import '../repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;

  /// كميات عُدّلت محلياً (item.id -> quantity).
  /// لا تُرسل للسيرفر عند التعديل؛ تُرسل مع الطلب عند الدفع.
  final Map<int, int> _localQuantities = {};

  /// يمنع طلبين متزامنين لنفس المنتج من إنشاء سطرين في السلة.
  final Map<String, Future<void>> _addLocks = {};

  List<PaymentDestinationModel> paymentDestinations = [];
  int? selectedDestinationId;
  bool destinationsLoading = false;
  String? destinationsError;

  CartCubit(this._cartRepository) : super(CartInitial());

  PaymentDestinationModel? get selectedDestination {
    final id = selectedDestinationId;
    if (id == null) return null;
    for (final destination in paymentDestinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  Future<void> fetchPaymentDestinations() async {
    destinationsLoading = true;
    destinationsError = null;
    _emitCartSnapshot();

    try {
      paymentDestinations = await _cartRepository.getPaymentDestinations();
      if (paymentDestinations.isEmpty) {
        destinationsError = 'لا توجد أرقام تحويل متاحة حالياً';
        selectedDestinationId = null;
      } else if (selectedDestination == null) {
        selectedDestinationId = paymentDestinations.first.id;
      }
    } catch (e) {
      debugPrint('Error fetching payment destinations: $e');
      paymentDestinations = [];
      selectedDestinationId = null;
      destinationsError = e is CheckoutException && e.message.isNotEmpty
          ? e.message
          : ApiExceptionHandler.getErrorMessage(e);
    } finally {
      destinationsLoading = false;
      _emitCartSnapshot();
    }
  }

  void selectPaymentDestination(int id) {
    selectedDestinationId = id;
    _emitCartSnapshot();
  }

  void ensureDestinationSelected() {
    if (selectedDestination == null && paymentDestinations.isNotEmpty) {
      selectedDestinationId = paymentDestinations.first.id;
      _emitCartSnapshot();
    }
  }

  void _emitCartSnapshot() {
    if (isClosed) return;
    final current = state;
    if (current is CartSuccess) {
      emit(
        CartSuccess(
          cartModel: current.cartModel,
          isUpdating: current.isUpdating,
        ),
      );
    }
  }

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

  /// 2. إضافة منتج للسلة (من شاشات المنتجات).
  /// لو المنتج موجود بنفس الخيارات، تزيد كميته بدل إنشاء سطر جديد.
  Future<void> addToCart({
    required int productId,
    required int quantity,
    String? notes,
    List<Map<String, dynamic>>? options,
  }) {
    final key = _lineKey(productId: productId, options: options);
    final pending = _addLocks[key];
    if (pending != null) {
      return pending.catchError((_) {}).then(
        (_) => addToCart(
          productId: productId,
          quantity: quantity,
          notes: notes,
          options: options,
        ),
      );
    }

    final future = _addToCartNow(
      productId: productId,
      quantity: quantity,
      notes: notes,
      options: options,
    );
    _addLocks[key] = future;
    return future.whenComplete(() {
      if (_addLocks[key] == future) _addLocks.remove(key);
    });
  }

  Future<void> _addToCartNow({
    required int productId,
    required int quantity,
    String? notes,
    List<Map<String, dynamic>>? options,
  }) async {
    final existing = _findSameProduct(productId, options);
    if (existing != null) {
      updateItemQuantity(existing, existing.quantity + quantity);
      return;
    }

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
      final message = ApiExceptionHandler.getErrorMessage(e);
      if (state is CartSuccess) {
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
            isNetworkError: _isNetworkError(e),
          ),
        );
      }
      rethrow; // لإتاحة الفرصة للـ UI للإمساك بالخطأ وعرض SnackBar
    }
  }

  CartItemModel? _findSameProduct(
    int productId,
    List<Map<String, dynamic>>? options,
  ) {
    final current = state;
    if (current is! CartSuccess) return null;
    final items = current.cartModel.data?.items;
    if (items == null) return null;

    final key = _lineKey(productId: productId, options: options);
    for (final item in items) {
      if (_lineKey(productId: item.product.id, options: item.optionsJson) ==
          key) {
        return item;
      }
    }
    return null;
  }

  /// نفس المنتج + نفس الخيارات = سطر واحد، والكميات تتجمع.
  List<CartItemModel> _mergeSameProducts(List<CartItemModel> items) {
    final merged = <String, CartItemModel>{};
    final order = <String>[];

    for (final item in items) {
      final key = _lineKey(
        productId: item.product.id,
        options: item.optionsJson,
      );
      final existing = merged[key];
      if (existing == null) {
        merged[key] = item;
        order.add(key);
        continue;
      }
      merged[key] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
    }

    return [for (final key in order) merged[key]!];
  }

  String _lineKey({required int productId, List<dynamic>? options}) {
    return '$productId|${_optionsKey(options)}';
  }

  String _optionsKey(List<dynamic>? options) {
    if (options == null || options.isEmpty) return '';
    final parts = options.map(_optionToken).toList()..sort();
    return parts.join(',');
  }

  /// Matches a line by option id and selected value ids, ignoring labels and prices.
  String _optionToken(dynamic option) {
    if (option is! Map) return option.toString();
    final id = option['option_id'] ?? option['id'] ?? '';
    final values = option['selected'] ?? option['values'] ?? option['value_ids'];
    final ids = <String>[];
    if (values is List) {
      for (final value in values) {
        if (value is Map) {
          ids.add('${value['id'] ?? value['value_id'] ?? ''}');
        } else {
          ids.add('$value');
        }
      }
    }
    ids.sort();
    return '$id:${ids.join('+')}';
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

    final mergedItems = _mergeSameProducts(data.items);
    final serverIds = mergedItems.map((i) => i.id).toSet();
    _localQuantities.removeWhere((id, _) => !serverIds.contains(id));

    final items = _localQuantities.isEmpty
        ? mergedItems
        : mergedItems.map((i) {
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
    int? paymentDestinationId,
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
      // The stored cart line is what the server prices. Rewrite it as
      // option_id + value ids before creating the order.
      await _replaceCartItems(cartItems);
      final result = await _cartRepository.checkoutOrder(
        body: {
          'address_id': addressId,
          'payment_method': paymentMethod,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          if (paymentDestinationId != null)
            'payment_destination_id': paymentDestinationId,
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
          order: _orderForDetails(result, cartItems, paymentMethod),
          message: result.message,
        ),
      );
      // السيرفر يفرغ السلة بعد الطلب؛ نعيد جلبها لتظهر الحالة الصحيحة.
      // لو فشل التحديث لا نُبقي السلة القديمة ظاهرة حتى لا يُكرَّر الطلب.
      await fetchCart(silent: true, keepCartOnError: false);
    } catch (e) {
      if (isClosed) return;
      _localQuantities.clear();
      await fetchCart(silent: true);
      if (isClosed) return;
      final latest = state;
      final message = _checkoutErrorMessage(e);
      if (latest is CartSuccess) {
        emit(latest.copyWith(isUpdating: false, errorMessage: message));
      } else {
        emit(
          CartSuccess(
            cartModel: current.cartModel,
            isUpdating: false,
            errorMessage: message,
          ),
        );
      }
    }
  }

  /// Saves each line again so the server stores `{option_id, values}` and
  /// can read the option price.
  Future<void> _replaceCartItems(List<CartItemModel> items) async {
    for (final item in items) {
      final options = _checkoutOptions(item.optionsJson);
      if (item.id > 0) {
        await _cartRepository.removeItem(item.id.toString());
      }
      await _cartRepository.addToCart(
        productId: item.product.id,
        quantity: item.quantity,
        notes: item.notes ?? '',
        options: options.isEmpty ? null : options,
      );
    }
  }

  OrderModel? _orderForDetails(
    CheckoutResult result,
    List<CartItemModel> cartItems,
    String paymentMethod,
  ) {
    final summary = cartItems
        .map((item) => '${item.product.name} ×${item.quantity}')
        .where((line) => line.trim().isNotEmpty && !line.startsWith(' ×'))
        .join('، ');
    final count = cartItems.fold<int>(0, (sum, item) => sum + item.quantity);
    final id = result.order?.id ?? result.orderId ?? 0;
    if (id <= 0 && result.order == null) return null;

    final base = result.order ??
        OrderModel(
          id: id,
          status: OrderStatus.parse('pending'),
          paymentMethod: paymentMethod,
          itemsCount: count,
          itemsSummary: summary.isEmpty ? null : summary,
        );

    if (summary.isEmpty) return base;
    return base.mergeWith(
      OrderModel(
        id: base.id,
        status: base.status,
        itemsSummary: summary,
        itemsCount: count,
      ),
    );
  }

  Map<String, dynamic> _orderItemJson(CartItemModel item) {
    final options = _checkoutOptions(item.optionsJson);
    return {
      'product_id': item.product.id,
      'quantity': item.quantity,
      'notes': item.notes ?? '',
      if (options.isNotEmpty) 'options_json': options,
    };
  }

  /// Server prices the line from option and value ids only.
  List<Map<String, dynamic>> _checkoutOptions(List<dynamic> raw) {
    final options = <Map<String, dynamic>>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final map = Map<String, dynamic>.from(entry);
      final hasValues = map.containsKey('values') || map.containsKey('selected');
      final optionId = _asInt(
        map['option_id'] ?? (hasValues ? map['id'] : null),
      );
      if (optionId == null) continue;
      final values = _valueIds(map['values'] ?? map['selected'] ?? map['value']);
      if (values.isEmpty) continue;
      options.add({
        'option_id': optionId,
        'values': values,
      });
    }
    return options;
  }

  List<int> _valueIds(dynamic raw) {
    final ids = <int>[];
    void add(dynamic value) {
      if (value is List) {
        for (final item in value) {
          add(item);
        }
        return;
      }
      if (value is Map) {
        add(value['id'] ?? value['value_id'] ?? value['option_value_id']);
        return;
      }
      final id = _asInt(value);
      if (id != null && !ids.contains(id)) ids.add(id);
    }

    add(raw);
    return ids;
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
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
