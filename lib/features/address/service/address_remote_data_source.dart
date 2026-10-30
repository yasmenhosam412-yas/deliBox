import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../data/models/adress_model.dart';
import '../data/models/city_model.dart';
import '../data/models/region_model.dart';

class AddressRemoteDataSource {
  final ApiService _apiService = ApiService(DioClient().dio);

  Future<List<CityModel>> getCities() async {
    final cityModel = await _apiService.getClientCity();
    return [cityModel];
  }

  Future<List<RegionModel>> getRegions(int cityId) async {
    final response = await _apiService.getRegionsByCity(cityId);
    final List data = response['data'] ?? response;
    return data.map((e) => RegionModel.fromJson(e)).toList();
  }

  Future<void> addAddress(AddressModel model) async {
    await _apiService.addAddress(model.toJson());
  }
}