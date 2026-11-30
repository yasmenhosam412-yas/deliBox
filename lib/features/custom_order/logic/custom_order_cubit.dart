import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import 'custom_order_state.dart';

class CustomOrderCubit extends Cubit<CustomOrderState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  CustomOrderCubit() : super(CustomOrderInitial()) {
    _loadUserPhone(); // جلب رقم الهاتف تلقائياً عند فتح الصفحة
  }

  final detailsController = TextEditingController();
  final phoneController = TextEditingController(); // تم تفريغه ليُملأ من الكاش

  File? selectedImage;
  String selectedPaymentMethod = 'cash';
  File? transferReceiptImage;


  void setTransferReceiptImage(File image) {
    transferReceiptImage = image;
    emit(CustomOrderInitial()); // أو قم بإنشاء State جديد إذا فضلت ذلك
  }

  Future<void> _loadUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    // تأكد أن المفتاح 'user_phone' هو نفس المستخدم في صفحة تسجيل الدخول (AuthCubit)
    String? phone = prefs.getString('user_phone');
    if (phone != null) {
      phoneController.text = phone;
      emit(CustomOrderInitial()); // تحديث الواجهة لعرض الرقم
    }
  }

  void changePaymentMethod(String method) {
    selectedPaymentMethod = method;
    emit(CustomOrderPaymentChanged());
  }

  void addSuggestionToFields(String text) {
    if (detailsController.text.isEmpty) {
      detailsController.text = text;
    } else {
      detailsController.text += "، $text";
    }
    emit(CustomOrderInitial());
  }

  void setCompressedImage(File image) {
    selectedImage = image;
    emit(CustomOrderImagePicked());
  }

  /// إرسال الطلب الخاص للسيرفر
  Future<void> submitCustomOrder() async {
    if (detailsController.text
        .trim()
        .isEmpty) {
      emit(CustomOrderError("برجاء كتابة تفاصيل الطلب أولاً"));
      return;
    }

    emit(CustomOrderLoading());

    try {
      // 1. تجهيز بيانات الطلب
      final Map<String, dynamic> body = {
        "details": detailsController.text.trim(),
        "phone": phoneController.text.trim(),
        "payment_method": selectedPaymentMethod,
      };

      await _apiService.createCustomOrder(body: body);

      emit(CustomOrderSuccess());
    } catch (e) {
      emit(CustomOrderError("حدث خطأ أثناء إرسال طلبك، حاول مجدداً"));
    }
  }

  @override
  Future<void> close() {
    detailsController.dispose();
    phoneController.dispose();
    return super.close();
  }
}