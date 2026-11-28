import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  late final Dio dio;

  static const String baseUrl =
      "https://api.deilbox.cloud/api/v1/client";

  // Single shared client: one connection pool and one interceptor chain for
  // the whole app, instead of a new Dio on every `DioClient()` call.
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();

          final token =
              (prefs.getString('auth_token') ?? prefs.getString('token'))
                  ?.trim();
          if (kDebugMode) {
            print("----------------------------------------");
          }
          if (kDebugMode) {
            print("🌐 API Request URL: ${options.uri}");
          }
          if (kDebugMode) {
            print("🔑 Retrieved Token: $token");
          }
          if (kDebugMode) {
            print("----------------------------------------");
          }

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            if (kDebugMode) {
              print(
                "⚠️ تحذير: يتم إرسال الطلب بدون توكن (Token is null or empty)",
              );
            }
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            final path = response.requestOptions.uri.toString();
            if (path.contains('/categories/') && path.contains('/products')) {
              print('✅ Category products URL: $path');
              print('✅ Category products response: ${response.data}');
            }
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          if (kDebugMode) {
            print(
              "❌ Dio Error [${e.response?.statusCode}]: ${e.requestOptions.path}",
            );
          }
          if (kDebugMode) {
            print("Response Data: ${e.response?.data}");
          }
          return handler.next(e);
        },
      ),
    );
  }
}
