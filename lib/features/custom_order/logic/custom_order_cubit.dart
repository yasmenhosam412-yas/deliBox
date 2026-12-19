import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/dio_client.dart';
import '../../../service/api/api_service.dart';
import '../../orders/models/created_order_response.dart';
import '../../product/data/models/payment_destination_model.dart';
import 'custom_order_state.dart';

class CustomOrderCubit extends Cubit<CustomOrderState> {
  final ApiService _apiService = ApiService(DioClient().dio);
  final String? serviceTitle;

  CustomOrderCubit({required this.serviceTitle}) : super(CustomOrderInitial()) {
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

    final phone = prefs.getString('user_phone');

    if (phone != null && !isClosed) {
      phoneController.text = phone;
      emit(CustomOrderInitial());
    }
  }

  Future<void> fetchPaymentDestinations() async {
    try {
      final response = await _apiService.getPaymentDestinations();

      if (response['success'] == true) {
        final List data = response['data']['payment_destinations'];

        paymentDestinations = data
            .map((e) => PaymentDestinationModel.fromJson(e))
            .toList();

        if (!isClosed) {
          emit(CustomOrderInitial());
        }
      }
    } catch (e) {
      debugPrint('Error fetching payment destinations: $e');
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
      detailsController.text += '، $text';
    }

    emit(CustomOrderInitial());
  }

  Future<MultipartFile> _filePart(File file) {
    final name = file.path.split(RegExp(r'[\\/]')).last;

    return MultipartFile.fromFile(file.path, filename: name);
  }

  Future<void> submitCustomOrder() async {
    if (detailsController.text.trim().isEmpty) {
      emit(CustomOrderError('برجاء كتابة تفاصيل الطلب أولاً'));
      return;
    }

    emit(CustomOrderLoading());

    try {
      final Map<String, dynamic> body = {
        'details': detailsController.text.trim(),
        'phone': phoneController.text.trim(),
        'payment_method': selectedPaymentMethod,
      };

      final CreatedOrderResponse response;

      if (selectedImage != null || transferReceiptImage != null) {
        final form = FormData.fromMap({
          ...body,
          if (selectedImage != null)
            'images_json': [await _filePart(selectedImage!)],
          if (transferReceiptImage != null)
            'payment_image': await _filePart(transferReceiptImage!),
        });

        final raw = await DioClient().dio.post('/custom-orders', data: form);

        response = CreatedOrderResponse.fromJson(raw.data);
      } else {
        response = await _apiService.createCustomOrder(body: body);
      }

      if (!response.success) {
        emit(
          CustomOrderError(
            response.message.trim().isNotEmpty
                ? response.message
                : 'حدث خطأ أثناء إرسال طلبك، حاول مجدداً',
          ),
        );
        return;
      }

      if (!isClosed) {
        emit(CustomOrderSuccess(orderId: response.orderId));
      }
    } catch (e) {
      debugPrint('Custom order error: $e');

      if (!isClosed) {
        emit(CustomOrderError('حدث خطأ أثناء إرسال طلبك، حاول مجدداً'));
      }
    }
  }

  @override
  Future<void> close() {
    detailsController.dispose();
    phoneController.dispose();

    return super.close();
  }
}
