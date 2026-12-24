import '../../../service/api/api_service.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final ApiService _apiService;

  OrdersRepository(this._apiService);

  /// `GET /api/v1/client/orders`. Custom / Hatley orders are included here
  /// and filtered in the cubit. `/custom-orders` is POST-only.
  Future<OrdersPage> getOrders({int page = 1}) async {
    return _apiService.getOrders(page: page);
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
      if (!result.hasMore) return null;
      page++;
    }
    return null;
  }
}
