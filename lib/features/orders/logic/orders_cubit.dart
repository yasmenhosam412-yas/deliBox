import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../../../service/pending_rating_service.dart';
import '../../../service/socket_service.dart';
import '../models/order_model.dart';
import '../models/order_status.dart';
import '../repositories/orders_repository.dart';

abstract class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;
  final List<OrderModel> customOrders;
  final bool hasMore;
  final bool customHasMore;
  final bool isLoadingMore;

  OrdersLoaded(
    this.orders, {
    this.customOrders = const [],
    this.hasMore = false,
    this.customHasMore = false,
    this.isLoadingMore = false,
  });
}

class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
}

/// Loads GET /orders, then refreshes a single order when the socket reports a change.
class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repository;

  StreamSubscription<AppNotification>? _eventsSub;
  final List<OrderModel> _orders = [];
  final List<OrderModel> _customOrders = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _customPage = 1;
  int _customLastPage = 1;
  bool _customListAvailable = false;
  bool _loading = false;
  bool _loadingMore = false;

  OrdersCubit(this._repository) : super(OrdersInitial()) {
    _eventsSub = NotificationSocketService().events.listen(_applySocketStatus);
  }

  /// GET /api/v1/client/orders?page=1
  Future<void> fetchOrders({bool silent = false}) async {
    if (isClosed || _loading) return;
    _loading = true;
    if (!silent) emit(OrdersLoading());
    try {
      final page = await _repository.getOrders(page: 1);
      final customPage = await _repository.getCustomOrders(page: 1);
      if (isClosed) return;
      _orders
        ..clear()
        ..addAll(page.orders);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      _customOrders.clear();
      _customListAvailable = customPage != null;
      if (customPage != null) {
        _customOrders.addAll(customPage.orders);
        _customPage = customPage.currentPage;
        _customLastPage = customPage.lastPage;
      }
      await _queueNewestDeliveredForRating([..._orders, ..._customOrders]);
      _emitLoaded();
    } catch (e) {
      if (isClosed) return;
      if (silent && (_orders.isNotEmpty || _customOrders.isNotEmpty)) {
        _emitLoaded();
        return;
      }
      emit(OrdersError(ApiExceptionHandler.getErrorMessage(e)));
    } finally {
      _loading = false;
    }
  }

  /// Next page from `data.meta` (`current_page` / `last_page`).
  Future<void> loadMore({bool custom = false}) async {
    if (custom) {
      await _loadMoreCustom();
      return;
    }
    if (isClosed || _loading || _loadingMore || _currentPage >= _lastPage) {
      return;
    }
    _loadingMore = true;
    _emitLoaded(isLoadingMore: true);
    try {
      final requested = _currentPage + 1;
      final page = await _repository.getOrders(page: requested);
      if (isClosed) return;
      if (page.currentPage < requested || page.orders.isEmpty) {
        _lastPage = _currentPage;
        _emitLoaded();
        return;
      }
      final known = _orders.map((order) => order.id).toSet();
      for (final order in page.orders) {
        if (known.add(order.id)) _orders.add(order);
      }
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      _emitLoaded();
    } catch (_) {
      if (!isClosed) _emitLoaded();
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> _loadMoreCustom() async {
    if (!_customListAvailable) {
      await loadMore();
      return;
    }
    if (isClosed ||
        _loading ||
        _loadingMore ||
        _customPage >= _customLastPage) {
      return;
    }
    _loadingMore = true;
    _emitLoaded(isLoadingMore: true);
    try {
      final requested = _customPage + 1;
      final page = await _repository.getCustomOrders(page: requested);
      if (isClosed) return;
      if (page == null ||
          page.currentPage < requested ||
          page.orders.isEmpty) {
        _customLastPage = _customPage;
        _emitLoaded();
        return;
      }
      final known = _customOrders.map((order) => order.id).toSet();
      for (final order in page.orders) {
        if (known.add(order.id)) _customOrders.add(order);
      }
      _customPage = page.currentPage;
      _customLastPage = page.lastPage;
      _emitLoaded();
    } catch (_) {
      if (!isClosed) _emitLoaded();
    } finally {
      _loadingMore = false;
    }
  }

  void _applySocketStatus(AppNotification event) {
    final orderId = event.orderId;
    final status = event.status;
    if (isClosed || orderId == null || orderId <= 0 || status == null) return;

    final next = OrderStatus.parse(status);
    final index = _orders.indexWhere((order) => order.id == orderId);
    final customIndex = _customOrders.indexWhere((order) => order.id == orderId);
    if (index < 0 && customIndex < 0) return;

    if (index >= 0 && next.replaces(_orders[index].status)) {
      _orders[index] = _orders[index].copyWith(status: next);
    }
    if (customIndex >= 0 && next.replaces(_customOrders[customIndex].status)) {
      _customOrders[customIndex] =
          _customOrders[customIndex].copyWith(status: next);
    }
    _queueNewestDeliveredForRating([..._orders, ..._customOrders]);
    _emitLoaded();
  }

  List<OrderModel> get _regularOrders {
    final customIds = _visibleCustomOrders.map((order) => order.id).toSet();
    return _orders
        .where((order) => !order.isCustomOrder && !customIds.contains(order.id))
        .toList();
  }

  List<OrderModel> get _visibleCustomOrders {
    final merged = <int, OrderModel>{
      for (final order in _customOrders) order.id: order,
      for (final order in _orders)
        if (order.isCustomOrder) order.id: order,
    };
    return merged.values.toList();
  }

  void _emitLoaded({bool isLoadingMore = false}) {
    if (isClosed) return;
    emit(OrdersLoaded(
      List.unmodifiable(_regularOrders),
      customOrders: List.unmodifiable(_visibleCustomOrders),
      hasMore: _currentPage < _lastPage,
      customHasMore: _customListAvailable
          ? _customPage < _customLastPage
          : _currentPage < _lastPage,
      isLoadingMore: isLoadingMore,
    ));
  }

  Future<void> _queueNewestDeliveredForRating(List<OrderModel> orders) async {
    final delivered = orders.where(
      (o) =>
          !o.isCustomOrder &&
          o.status.stage == OrderStage.delivered &&
          o.id > 0,
    );
    for (final order in delivered) {
      if (await PendingRatingService.instance.isStoreRated(order.storeId)) {
        continue;
      }
      final rated = await PendingRatingService.instance.isRated(order.id);
      if (rated) continue;
      await PendingRatingService.instance.openRatingForDeliveredOrder(
        orderId: order.id,
        storeName: order.storeName,
        storeId: order.storeId,
      );
      break;
    }
  }

  @override
  Future<void> close() {
    _eventsSub?.cancel();
    return super.close();
  }
}
