import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../data/models/address_model.dart';
import '../data/models/city_model.dart';
import '../data/models/region_model.dart';

class AddressRemoteDataSource {
  final ApiService _apiService = ApiService(DioClient().dio);

  Future<List<CityModel>> getCities() async {
    final response = await _apiService.getClientCity();
    return response.cities;
  }

  Future<List<RegionModel>> getRegions(int cityId) async {
    final response = await _apiService.getRegionsByCity(cityId);
    return response.regions;
  }

  Future<void> addAddress(AddressModel model) async {
    await _apiService.addAddress(model.toJson());
  }

  Future<void> updateAddress(int addressId, AddressModel model) async {
    await _apiService.updateAddress(addressId, model.toJson());
  }

  Future<List<AddressModel>> getAddresses() async {
    final response = await _apiService.getAddresses();
    return response.addresses;
  }

  Future<void> deleteAddress(int addressId) async {
    await _apiService.deleteAddress(addressId);
  }
}