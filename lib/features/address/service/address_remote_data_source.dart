import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../data/models/address_model.dart';
import '../data/models/city_model.dart';
import '../data/models/region_model.dart';

class AddressRemoteDataSource {
  final ApiService _apiService = ApiService(DioClient().dio);

  Future<List<CityModel>> getCities() async {
    final response = await _apiService.getClientCity();
    final List data = response is Map ? (response['data'] ?? []) : response;
    return data.map((e) => CityModel.fromJson(e)).toList();
  }

  Future<List<RegionModel>> getRegions(int cityId) async {
    final response = await _apiService.getRegionsByCity(cityId);
    final List data = response is Map ? (response['data'] ?? response) : response;
    return data.map((e) => RegionModel.fromJson(e)).toList();
  }

  Future<void> addAddress(AddressModel model) async {
    await _apiService.addAddress(model.toJson());
  }

  Future<void> updateAddress(int addressId, AddressModel model) async {
    await _apiService.updateAddress(addressId, model.toJson());
  }

  Future<List<AddressModel>> getAddresses() async {
    final response = await _apiService.getAddresses();
    return _extractList(response)
        .whereType()
        .map((item) => AddressModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> deleteAddress(int addressId) async {
    await _apiService.deleteAddress(addressId);
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) return response;
    if (response is! Map) return [];
    final data = response['data'];
    if (data is List) return data;
    if (data is Map) {
      for (final key in ['addresses', 'items', 'data']) {
        if (data[key] is List) return data[key] as List;
      }
    }
    if (response['addresses'] is List) return response['addresses'] as List;
    return [];
  }
}