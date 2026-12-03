import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../service/api/api_service.dart';

class UpdateProfileRepository {
  final ApiService _apiService;
  static const String _profileKey = 'cached_user_profile';

  UpdateProfileRepository(this._apiService);

  Future<Map<String, dynamic>> fetchUserProfile() async {
    final response = await _apiService.getProfile();
    final userData = response.user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(userData));

    return userData;
  }

  Future<Map<String, dynamic>?> getCachedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedData = prefs.getString(_profileKey);
    if (cachedData != null) {
      return jsonDecode(cachedData) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    await _apiService.updateProfile(data);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(data));
  }
}