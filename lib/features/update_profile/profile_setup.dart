import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../service/api/api_service.dart';
import '../profile/repositories/profile_repository.dart';

/// Soft prompt: show complete-profile once before shopping, unless the user skips.
class ProfileSetup {
  static const skippedKey = 'profile_setup_skipped';

  static Future<bool> wasSkipped() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(skippedKey) ?? false;
  }

  static Future<void> markSkipped() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(skippedKey, true);
  }

  static String readName(Map<String, dynamic> data) {
    final raw = data['name'] ?? data['full_name'];
    if (raw == null) return '';
    final text = raw.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    return text;
  }

  /// True when the account has no name yet and the user has not skipped.
  static Future<bool> shouldPrompt() async {
    if (await wasSkipped()) return false;
    try {
      final response = await ProfileRepository(
        ApiService(DioClient().dio),
      ).getProfile();
      return readName(response.user).isEmpty;
    } catch (_) {
      return false;
    }
  }
}
