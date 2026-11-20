import '../../../service/api/api_service.dart';
import '../models/order_model.dart';

class OrdersRepository {
  final ApiService _apiService;

  OrdersRepository(this._apiService);

  Future<List<OrderModel>> getOrders() async {
    final response = await _apiService.getOrders();
    return OrderModel.listFromResponse(response);
  }

  Future<OrderModel?> getOrder(int orderId) async {
    final response = await _apiService.getOrder(orderId);
    return OrderModel.fromResponse(response);
  }
}
