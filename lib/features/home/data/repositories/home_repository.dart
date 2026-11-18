import '../../../../service/api/api_service.dart';
import '../models/service_model.dart';

class HomeRepository {
  final ApiService _apiService;

  HomeRepository(this._apiService);

  Future<List<ServiceModel>> getServices() async {
    final response = await _apiService.fetchServices();

    dynamic servicesData = response;

    if (response is Map) {
      servicesData =
          response['data'] ??
          response['services'] ??
          response['data']?['services'];
    }

    if (servicesData is! List) {
      throw const FormatException('Invalid services response format');
    }

    return servicesData.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid service item format');
      }

      return ServiceModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }
}
