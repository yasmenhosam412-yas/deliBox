import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  late final Dio dio;

  static const String baseUrl = "https://enable-overtly-dorsal.ngrok-free.dev/api/v1/client";

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();


          final token = (prefs.getString('auth_token') ?? prefs.getString('token'))?.trim();
          print("----------------------------------------");
          print("🌐 API Request URL: ${options.uri}");
          print("🔑 Retrieved Token: $token");
          print("----------------------------------------");

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            print("⚠️ تحذير: يتم إرسال الطلب بدون توكن (Token is null or empty)");
          }

          return handler.next(options);
        },
        onError: (DioException e, handler) {
          print("❌ Dio Error [${e.response?.statusCode}]: ${e.requestOptions.path}");
          print("Response Data: ${e.response?.data}");
          return handler.next(e);
        },
      ),
    );
  }
}