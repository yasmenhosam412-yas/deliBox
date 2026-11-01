import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final TextEditingController phoneController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

  final Dio _dio = Dio();
  final String _baseUrl = "https://enable-overtly-dorsal.ngrok-free.dev/api/v1";

  static String? userToken;

  void handleOtpChange(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      otpFocusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }

  String getFullOtp() {
    return otpControllers.map((c) => c.text).join();
  }

  void sendOtp() async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '$_baseUrl/auth/otp/send',
        data: {
          'phone': phoneController.text.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(AuthSuccess());
      } else {
        emit(AuthError(error: "حدث خطأ غير متوقع من السيرفر"));
      }
    } on DioException catch (e) {
      String errorMessage = "فشل الاتصال بالسيرفر، تأكدي من بث الـ IP";
      if (e.response != null && e.response?.data != null) {
        errorMessage = e.response?.data['message'] ?? "خطأ في إرسال الرقم";
      }
      emit(AuthError(error: errorMessage));
    }
  }

  void verifyOtp() async {
    emit(AuthLoading());
    try {
      final String fullOtpCode = getFullOtp();

      final response = await _dio.post(
        '$_baseUrl/auth/otp/verify',
        data: {
          'phone': phoneController.text.trim(),
          'otp': fullOtpCode,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        String? token;
        if (response.data['token'] != null) {
          token = response.data['token'];
        } else if (response.data['data'] != null && response.data['data']['token'] != null) {
          token = response.data['data']['token'];
        }

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);

          userToken = token;
        }

        emit(OtpVerified());
      } else {
        emit(AuthError(error: "كود التحقق غير صحيح"));
      }
    } on DioException catch (e) {
      String errorMessage = "كود التحقق غير صحيح أو منتهي الصلاحية";
      if (e.response != null && e.response?.data != null) {
        errorMessage = e.response?.data['message'] ?? "فشلت عملية التحقق";
      }
      emit(AuthError(error: errorMessage));
    }
  }

  @override
  Future<void> close() {
    phoneController.dispose();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in otpFocusNodes) {
      f.dispose();
    }
    return super.close();
  }
}