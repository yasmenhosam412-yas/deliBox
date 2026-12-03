import '../../../../service/api/api_service.dart';
import '../models/service_model.dart';

class HomeRepository {
  final ApiService _apiService;

  HomeRepository(this._apiService);

  Future<List<ServiceModel>> getServices() async {
    final response = await _apiService.fetchServices();
    return response.services;
  }
}
