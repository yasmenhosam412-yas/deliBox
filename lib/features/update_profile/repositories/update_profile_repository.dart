import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../service/api/api_service.dart';

class UpdateProfileRepository {
  final ApiService _apiService;
  static const String _profileKey = 'cached_user_profile';

  UpdateProfileRepository(this._apiService);

  Future<Map<String, dynamic>> fetchUserProfile() async {
    final response = await _apiService.getProfile();
    Map<String, dynamic> userData;

    if (response is Map<String, dynamic>) {
      if (response.containsKey('data') && response['data'] is Map) {
        userData = Map<String, dynamic>.from(response['data']);
      } else {
        userData = response;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, jsonEncode(userData));

      return userData;
    }

    throw Exception("تنسيق بيانات غير مدعوم");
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