import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../../product/data/models/payment_destination_model.dart';
import 'custom_order_state.dart';

class CustomOrderCubit extends Cubit<CustomOrderState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  CustomOrderCubit() : super(CustomOrderInitial()) {
    _loadUserPhone();
    fetchPaymentDestinations();
  }

  final detailsController = TextEditingController();
  final phoneController = TextEditingController();

  File? selectedImage;
  File? transferReceiptImage;
  String selectedPaymentMethod = 'cash';

  List<PaymentDestinationModel> paymentDestinations = [];

  Future<void> _loadUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    String? phone = prefs.getString('user_phone');
    if (phone != null) {
      phoneController.text = phone;
      emit(CustomOrderInitial());
    }
  }

  Future<void> fetchPaymentDestinations() async {
    try {
      final response = await _apiService.getPaymentDestinations();
      if (response['success'] == true) {
        final List data = response['data']['payment_destinations'];
        paymentDestinations =
            data.map((e) => PaymentDestinationModel.fromJson(e)).toList();
        emit(CustomOrderInitial());
      }
    } catch (e) {
      debugPrint("Error fetching payment destinations: $e");
    }
  }

  void changePaymentMethod(String method) {
    selectedPaymentMethod = method;
    emit(CustomOrderPaymentChanged());
  }

  void setTransferReceiptImage(File image) {
    transferReceiptImage = image;
    emit(CustomOrderInitial());
  }

  void setCompressedImage(File image) {
    selectedImage = image;
    emit(CustomOrderImagePicked());
  }

  void addSuggestionToFields(String text) {
    if (detailsController.text.isEmpty) {
      detailsController.text = text;
    } else {
      detailsController.text += "، $text";
    }
    emit(CustomOrderInitial());
  }

  Future<void> submitCustomOrder() async {
    if (detailsController.text
        .trim()
        .isEmpty) {
      emit(CustomOrderError("برجاء كتابة تفاصيل الطلب أولاً"));
      return;
    }

    emit(CustomOrderLoading());
    try {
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
    // تم إصلاح استدعاء التخلص من المتحكمات
    detailsController.dispose();
    phoneController.dispose();
    return super.close();
  }
}