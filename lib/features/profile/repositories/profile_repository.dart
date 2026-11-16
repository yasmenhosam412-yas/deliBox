import '../../../../service/api/api_service.dart';

class ProfileRepository {
  final ApiService _apiService;

  ProfileRepository(this._apiService);

  Future<dynamic> getProfile() async {
    return await _apiService.getProfile();
  }

  Future<dynamic> updateProfile(Map<String, dynamic> body) async {
    return await _apiService.updateProfile(body);
  }
}