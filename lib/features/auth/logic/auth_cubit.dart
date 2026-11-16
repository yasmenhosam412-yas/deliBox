import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/dio_client.dart';
import '../../../service/socket_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final _dio = DioClient().dio;

  AuthCubit() : super(AuthInitial());

  final TextEditingController phoneController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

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
        '/auth/otp/send',
        data: {
          'phone': phoneController.text.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(AuthSuccess());
      } else {
        emit(AuthError(error: "حدث خطأ غير متوقع من السيرفر"));
      }
    } catch (e) {
      emit(AuthError(error: "فشل الاتصال بالسيرفر، تأكدي من البيانات المدخلة"));
    }
  }

  void verifyOtp() async {
    emit(AuthLoading());
    try {
      final String fullOtpCode = getFullOtp();

      final response = await _dio.post(
        '/auth/otp/verify',
        data: {
          'phone': phoneController.text.trim(),
          'otp': fullOtpCode,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        String? token;
        int? userId;

        // استخراج التوكن
        if (response.data['token'] != null) {
          token = response.data['token'];
        } else if (response.data['data'] != null && response.data['data']['token'] != null) {
          token = response.data['data']['token'];
        }

        // استخراج الـ userId (مع مراعاة اختلاف شكل الاستجابة من الباك اند)
        if (response.data['user'] != null && response.data['user']['id'] != null) {
          userId = response.data['user']['id'];
        } else if (response.data['data'] != null && response.data['data']['user'] != null) {
          userId = response.data['data']['user']['id'];
        }

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);
          if (userId != null) {
            await prefs.setInt('user_id', userId);
          }
          userToken = token;

          // 🔌 تشغيل خدمة الـ Socket فور نجاح التحقق وحفظ البيانات
          await NotificationSocketService().initNotificationSocket();
        }

        emit(OtpVerified());
      } else {
        emit(AuthError(error: "كود التحقق غير صحيح"));
      }
    } catch (e) {
      emit(AuthError(error: "كود التحقق غير صحيح أو منتهي الصلاحية"));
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