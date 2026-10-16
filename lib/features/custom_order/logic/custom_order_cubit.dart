import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'custom_order_state.dart';

class CustomOrderCubit extends Cubit<CustomOrderState> {

  CustomOrderCubit() : super(CustomOrderInitial());


  File? transferReceiptImage;

  void setTransferReceiptImage(File image) {
    transferReceiptImage = image;
    emit(CustomOrderImagePicked()); // Fires state to refresh the UI immediately
  }

  final detailsController = TextEditingController();
  final phoneController = TextEditingController(text: "01205179358"); // Static Phone

  File? selectedImage;
  String selectedPaymentMethod = 'cash';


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

  void submitCustomOrder() async {
    if (detailsController.text.trim().isEmpty) {
      emit(CustomOrderError("برجاء كتابة تفاصيل الطلب أولاً"));
      return;
    }
    emit(CustomOrderLoading());
    try {

      // API


      await Future.delayed(const Duration(seconds: 2));
      emit(CustomOrderSuccess());
    } catch (e) {
      emit(CustomOrderError("حدث خطأ أثناء إرسال طلبك، حاول مجدداً"));
    }
  }
}
