import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  late final Dio dio;

  static const String baseUrl = "https://enable-overtly-dorsal.ngrok-free.dev";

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
          // حط التوكن يدوياً هنا مباشرة وثابت
          options.headers['Authorization'] = 'Bearer 4|4BDptM2dOx93OJGlIOa8qdP15ceRetaoyFhLyszG62ba7de2';

          return handler.next(options);
        },
      ),
    );
  }
}