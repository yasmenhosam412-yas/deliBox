import 'package:delibox/core/network/api_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/validator.dart';
import '../../../service/order_alerts_service.dart';
import '../../../service/socket_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final _dio = DioClient().dio;

  AuthCubit() : super(AuthInitial());

  final TextEditingController phoneController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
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

  Future<void> sendOtp() async {
    emit(AuthLoading());

    try {
      final phone = AppValidator.normalizePhoneNumber(phoneController.text);
      phoneController.text = phone;
      final response = await _dio.post(
        '/auth/otp/send',
        data: {'phone': phone},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(AuthSuccess());
      } else {
        emit(AuthError(error: 'حدث خطأ غير متوقع من السيرفر'));
      }
    } catch (e) {
      emit(AuthError(error: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  Future<void> verifyOtp() async {
    emit(AuthLoading());

    try {
      final phone = AppValidator.normalizePhoneNumber(phoneController.text);
      phoneController.text = phone;
      final response = await _dio.post(
        '/auth/otp/verify',
        data: {'phone': phone, 'otp': getFullOtp()},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        final token = data['token'] ?? data['data']?['token'];

        final userId = data['user']?['id'] ?? data['data']?['user']?['id'];

        if (token == null) {
          emit(AuthError(error: 'لم يتم استلام رمز الدخول من السيرفر'));
          return;
        }

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('auth_token', token.toString());

        if (userId != null) {
          await prefs.setInt(
            'user_id',
            userId is int ? userId : int.parse(userId.toString()),
          );
        }

        userToken = token.toString();

        // Fresh token → drop any old socket and subscribe again.
        await NotificationSocketService().disconnect();
        await NotificationSocketService().initNotificationSocket();
        await OrderAlerts.start();

        emit(OtpVerified());
      } else {
        emit(AuthError(error: 'فشل التحقق من الكود'));
      }
    } catch (e) {
      emit(AuthError(error: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// Deletes the signed-in token and drops the live session.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('cached_profile_data');
    userToken = null;
    phoneController.clear();
    await NotificationSocketService().disconnect();
    await OrderAlerts.stop();
    if (!isClosed) emit(AuthInitial());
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
