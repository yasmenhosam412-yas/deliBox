import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../service/api/api_service.dart';
import '../../../../service/api/models/profile_response.dart';

class ProfileRepository {
  final ApiService _apiService;
  static const String _profileKey = 'cached_profile_data';

  ProfileRepository(this._apiService);

  Future<ProfileResponse> getProfile() async {
    final response = await _apiService.getProfile();
    await saveProfileLocally(response.user);
    return response;
  }

  Future<ProfileResponse> updateProfile(Map<String, dynamic> body) async {
    final response = await _apiService.updateProfile(body);
    await saveProfileLocally(response.user.isEmpty ? body : response.user);
    return response;
  }

  Future<void> saveProfileLocally(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getProfileLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedData = prefs.getString(_profileKey);
    if (cachedData != null) {
      return jsonDecode(cachedData) as Map<String, dynamic>;
    }
    return null;
  }
}