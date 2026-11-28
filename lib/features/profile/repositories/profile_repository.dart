import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../service/api/api_service.dart';

class ProfileRepository {
  final ApiService _apiService;
  static const String _profileKey = 'cached_profile_data';

  ProfileRepository(this._apiService);

  Future<dynamic> getProfile() async {
    final response = await _apiService.getProfile();
    if (response != null) {
      // Persist only the user object inside `data` when present.
      await saveProfileLocally(response);
    }
    return response;
  }

  Future<dynamic> updateProfile(Map<String, dynamic> body) async {
    final response = await _apiService.updateProfile(body);
    await saveProfileLocally(body);
    return response;
  }

  Future<void> saveProfileLocally(dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> userData = data is Map &&
        data.containsKey('data')
        ? Map<String, dynamic>.from(data['data'])
        : Map<String, dynamic>.from(data);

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