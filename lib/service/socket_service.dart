import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSocketService {
  static final NotificationSocketService _instance = NotificationSocketService._internal();
  factory NotificationSocketService() => _instance;
  NotificationSocketService._internal();

  late PusherChannelsFlutter pusher;
  bool _isConnected = false;

  Future<void> initNotificationSocket() async {
    if (_isConnected) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');
    int? userId = prefs.getInt('user_id');

    if (token == null || userId == null) {
      if (kDebugMode) {
        print("⚠️ لا يمكن الاتصال بالـ Socket لعدم توفر التوكن أو الـ User ID");
      }
      return;
    }

    pusher = PusherChannelsFlutter.getInstance();
    try {
      await pusher.init(
        apiKey: "your_reverb_app_key",
        cluster: "mt1",
        authEndpoint: "https://your-backend-api.com/broadcasting/auth",
        authParams: {
          "headers": {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        },
      );


      await pusher.subscribe(
        channelName: "private-App.Models.User.$userId",
        onEvent: (event) {
          if (kDebugMode) {
            print("📥 وصل إشعار جديد: ${event.data}");
          }
        },
      );

      await pusher.connect();
      _isConnected = true;
      if (kDebugMode) {
        print("✅ تم الاتصال بنجاح");
      }
    } catch (e) {
      if (kDebugMode) {
        print("❌ Socket Connection Error: $e");
      }
    }
  }

  Future<void> disconnect() async {
    try {
      await pusher.disconnect();
      _isConnected = false;
    } catch (e) {
      if (kDebugMode) {
        print("❌ Disconnect Error: $e");
      }
    }
  }
}