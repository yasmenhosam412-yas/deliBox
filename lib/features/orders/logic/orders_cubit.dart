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
  final bool hasMore;
  final bool isLoadingMore;

  OrdersLoaded(
    this.orders, {
    this.hasMore = false,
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
  int _currentPage = 1;
  int _lastPage = 1;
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
      if (isClosed) return;
      _orders
        ..clear()
        ..addAll(page.orders);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      await _queueNewestDeliveredForRating(_orders);
      _emitLoaded();
    } catch (e) {
      if (isClosed) return;
      if (silent && _orders.isNotEmpty) {
        _emitLoaded();
        return;
      }
      emit(OrdersError(ApiExceptionHandler.getErrorMessage(e)));
    } finally {
      _loading = false;
    }
  }

  /// Next page from `data.meta` (`current_page` / `last_page`).
  Future<void> loadMore() async {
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

  void _applySocketStatus(AppNotification event) {
    final orderId = event.orderId;
    final status = event.status;
    if (isClosed || orderId == null || orderId <= 0 || status == null) return;

    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return;

    final next = OrderStatus.parse(status);
    if (!next.replaces(_orders[index].status)) return;

    _orders[index] = _orders[index].copyWith(status: next);
    _queueNewestDeliveredForRating(_orders);
    _emitLoaded();
  }

  void _emitLoaded({bool isLoadingMore = false}) {
    if (isClosed) return;
    emit(OrdersLoaded(
      List.unmodifiable(_orders),
      hasMore: _currentPage < _lastPage,
      isLoadingMore: isLoadingMore,
    ));
  }

  Future<void> _queueNewestDeliveredForRating(List<OrderModel> orders) async {
    final delivered = orders.where(
      (o) => o.status.stage == OrderStage.delivered && o.id > 0,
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
