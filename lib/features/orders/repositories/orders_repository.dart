import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final ApiService _apiService;

  OrdersRepository(this._apiService);

  Future<OrdersPage> getOrders({int page = 1}) async {
    return _apiService.getOrders(page: page);
  }

  /// `GET /custom-orders`. Returns null when the list route is unavailable.
  Future<OrdersPage?> getCustomOrders({int page = 1}) async {
    try {
      final response = await DioClient().dio.get(
        '/custom-orders',
        queryParameters: {'page': page},
      );
      return OrdersPage.fromResponse(response.data, customOrder: true);
    } catch (_) {
      return null;
    }
  }

  /// Finds one order by walking `GET /orders` pages. There is no `/orders/{id}`.
  Future<OrderModel?> getOrder(int orderId) async {
    if (orderId <= 0) return null;

    var page = 1;
    var lastPage = 1;
    const maxPages = 10;
    while (page <= lastPage && page <= maxPages) {
      final result = await getOrders(page: page);
      for (final order in result.orders) {
        if (order.id == orderId) return order;
      }
      lastPage = result.lastPage;
      if (!result.hasMore) break;
      page++;
    }

    page = 1;
    lastPage = 1;
    while (page <= lastPage && page <= maxPages) {
      final result = await getCustomOrders(page: page);
      if (result == null) return null;
      for (final order in result.orders) {
        if (order.id == orderId) return order;
      }
      lastPage = result.lastPage;
      if (!result.hasMore) return null;
      page++;
    }
    return null;
  }
}
