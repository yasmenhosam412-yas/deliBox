import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../../../service/socket_service.dart';
import '../models/order_model.dart';
import '../repositories/orders_repository.dart';

abstract class OrdersState {}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;
  OrdersLoaded(this.orders);
}

class OrdersError extends OrdersState {
  final String message;
  OrdersError(this.message);
}

/// Loads the user's orders and keeps them fresh: it refreshes instantly when
/// a push event for an order arrives, and polls quietly as a safety net.
class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repository;

  StreamSubscription<AppNotification>? _eventsSub;
  Timer? _pollTimer;
  bool _fetching = false;

  static const Duration _pollInterval = Duration(seconds: 30);

  OrdersCubit(this._repository) : super(OrdersInitial()) {
    _eventsSub = NotificationSocketService().events.listen((event) {
      if (event.orderId != null || event.status != null) {
        fetchOrders(silent: true);
      }
    });
    _pollTimer = Timer.periodic(
      _pollInterval,
      (_) => fetchOrders(silent: true),
    );
  }

  /// [silent] keeps the current list on screen (no spinner, no error screen)
  /// — used for background refreshes.
  Future<void> fetchOrders({bool silent = false}) async {
    if (_fetching || isClosed) return;
    _fetching = true;

    if (!silent || state is! OrdersLoaded) emit(OrdersLoading());

    try {
      final orders = await _repository.getOrders();
      // Newest first.
      orders.sort((a, b) {
        final byDate = (b.createdAt ?? DateTime(0)).compareTo(
          a.createdAt ?? DateTime(0),
        );
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
      if (!isClosed) emit(OrdersLoaded(orders));
    } catch (e) {
      if (!isClosed && !(silent && state is OrdersLoaded)) {
        emit(OrdersError(ApiExceptionHandler.getErrorMessage(e)));
      }
    } finally {
      _fetching = false;
    }
  }

  @override
  Future<void> close() {
    _eventsSub?.cancel();
    _pollTimer?.cancel();
    return super.close();
  }
}
