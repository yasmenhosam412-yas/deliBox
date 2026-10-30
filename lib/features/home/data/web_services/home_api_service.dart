import 'package:deli_box/core/network/dio_client.dart';
import '../models/service_model.dart';

class HomeApiService {
  final DioClient _dioClient = DioClient();

  Future<List<ServiceModel>> getHomeServices() async {
    try {
      final response = await _dioClient.dio.get("/api/v1/client/services");

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((jsonItem) => ServiceModel.fromJson(jsonItem)).toList();
      } else {
        throw Exception("فشل في تحميل البيانات من السيرفر");
      }
    } catch (e) {
      throw Exception("حدث خطأ أثناء الاتصال بالشبكة: $e");
    }
  }
}