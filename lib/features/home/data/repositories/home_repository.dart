import '../../../../service/api/api_service.dart';
import '../models/service_model.dart';

class HomeRepository {
  final ApiService _apiService;

  HomeRepository(this._apiService);

  Future<List<ServiceModel>> getServices() async {
    try {
      final response = await _apiService.fetchServices();

      dynamic servicesData = response;

      // فك الاستجابة بأمان إذا كانت Map
      if (response is Map) {
        servicesData = response['data'] ?? response['services'];
      }

      // التأكد من أنها أصبحت List قبل التحويل
      if (servicesData is! List) {
        throw FormatException('استجابة الخدمات غير متوقعة: ${servicesData.runtimeType}');
      }

      return servicesData.map((item) {
        return ServiceModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } catch (e) {
      rethrow;
    }
  }
}