import '../../../service/api/api_service.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final ApiService _apiService;

  OrdersRepository(this._apiService);

  Future<OrdersPage> getOrders({int page = 1}) async {
    final response = await _apiService.getOrders(page: page);
    return OrdersPage.fromResponse(response);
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
