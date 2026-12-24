import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/api_handler.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/payment_config.dart';
import '../../../core/utils/validator.dart';
import '../../../service/api/api_service.dart';
import '../../address/data/models/address_model.dart';
import '../../address/service/address_remote_data_source.dart';
import '../../orders/models/created_order_response.dart';
import '../../product/data/models/payment_destination_model.dart';
import '../models/upload_url_response.dart';
import 'custom_order_state.dart';

class CustomOrderCubit extends Cubit<CustomOrderState> {
  final ApiService _apiService = ApiService(DioClient().dio);
  String? serviceTitle;
  final String? serviceId;
  final String? storeId;
  String? description;
  String storeType;
  AddressModel? dropoffAddress;

  CustomOrderCubit({
    required this.serviceTitle,
    this.serviceId,
    this.storeId,
    this.description,
    String? storeType,
  }) : storeType = storeType?.trim() ?? '',
       super(CustomOrderInitial()) {
    _loadUserContact();
    _loadDropoffAddress();
    fetchPaymentDestinations();
    fetchStoreDetails();
  }

  Future<void> fetchStoreDetails() async {
    final currentServiceId = serviceId?.trim() ?? '';
    final currentStoreId = storeId?.trim() ?? '';
    if (currentServiceId.isEmpty || currentStoreId.isEmpty) return;

    try {
      final details = await _apiService.getStoresCategory(
        currentServiceId,
        currentStoreId,
      );
      if (details.name.trim().isNotEmpty) {
        serviceTitle = details.name.trim();
      }
      if (details.description.trim().isNotEmpty) {
        description = details.description.trim();
      }
      if (details.storeType.trim().isNotEmpty) {
        storeType = details.storeType.trim();
      }
      if (!isClosed) emit(CustomOrderInitial());
    } catch (e) {
      debugPrint('Error fetching custom order store details: $e');
    }
  }

  final detailsController = TextEditingController();
  final phoneController = TextEditingController();
  final recipientNameController = TextEditingController();
  final pickupAddressController = TextEditingController();
  final dropoffAddressController = TextEditingController();

  File? selectedImage;
  File? transferReceiptImage;

  String selectedPaymentMethod = PaymentConfig.cash;
  int? selectedDestinationId;

  List<PaymentDestinationModel> paymentDestinations = [];
  bool destinationsLoading = false;
  String? destinationsError;

  bool get isTransfer => selectedPaymentMethod == PaymentConfig.wallet;

  bool get isDeliver => storeType.trim().toLowerCase() == 'deliver';

  PaymentDestinationModel? get selectedDestination {
    final id = selectedDestinationId;
    if (id == null) return null;
    for (final destination in paymentDestinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  Future<void> _loadUserContact() async {
    final prefs = await SharedPreferences.getInstance();
    var phone = prefs.getString('user_phone')?.trim() ?? '';
    var name = '';

    final cached = prefs.getString('cached_profile_data');
    if (cached != null && cached.isNotEmpty) {
      try {
        final data = jsonDecode(cached);
        if (data is Map) {
          if (phone.isEmpty) {
            phone = (data['phone'] ?? data['phone_number'] ?? '')
                .toString()
                .trim();
          }
          name = (data['name'] ?? data['full_name'] ?? '').toString().trim();
        }
      } catch (_) {}
    }

    if (isClosed) return;
    if (phone.isNotEmpty) {
      phoneController.text = AppValidator.normalizePhoneNumber(phone);
    }
    if (name.isNotEmpty) recipientNameController.text = name;
    if (phone.isNotEmpty || name.isNotEmpty) emit(CustomOrderInitial());
  }

  Future<void> _loadDropoffAddress() async {
    try {
      final addresses = await AddressRemoteDataSource().getAddresses();
      if (isClosed || addresses.isEmpty) return;
      final selected = addresses.where((address) => address.isDefault).firstOrNull ??
          addresses.first;
      selectDropoffAddress(selected);
    } catch (e) {
      debugPrint('Error loading dropoff address: $e');
    }
  }

  void selectDropoffAddress(AddressModel address) {
    dropoffAddress = address;
    final text = _formatAddress(address);
    if (text.isNotEmpty) dropoffAddressController.text = text;
    if (!isClosed) emit(CustomOrderInitial());
  }

  void onDropoffAddressEdited(String value) {
    final selected = dropoffAddress;
    if (selected == null) return;
    if (value.trim() == _formatAddress(selected)) return;
    dropoffAddress = null;
  }

  String _formatAddress(AddressModel address) {
    return [
      address.cityName,
      address.regionName,
      address.streetDetails,
      address.landmark,
    ].where((part) => part != null && part.trim().isNotEmpty).join('، ');
  }

  Future<void> fetchPaymentDestinations() async {
    destinationsLoading = true;
    destinationsError = null;
    if (!isClosed) emit(CustomOrderInitial());

    try {
      final response = await _apiService.getPaymentDestinations();
      if (response is Map && response['success'] == false) {
        paymentDestinations = [];
        selectedDestinationId = null;
        destinationsError =
            (response['message']?.toString().trim().isNotEmpty ?? false)
                ? response['message'].toString()
                : 'تعذر تحميل أرقام التحويل';
      } else {
        paymentDestinations = PaymentDestinationModel.listFromResponse(response);

        if (paymentDestinations.isEmpty) {
          destinationsError = 'لا توجد أرقام تحويل متاحة حالياً';
          selectedDestinationId = null;
        } else if (selectedDestination == null) {
          selectedDestinationId = paymentDestinations.first.id;
        }
      }
    } catch (e) {
      debugPrint('Error fetching payment destinations: $e');
      destinationsError = ApiExceptionHandler.getErrorMessage(e);
    } finally {
      destinationsLoading = false;
      if (!isClosed) emit(CustomOrderInitial());
    }
  }

  void changePaymentMethod(String method) {
    selectedPaymentMethod = method;
    if (isTransfer &&
        selectedDestination == null &&
        paymentDestinations.isNotEmpty) {
      selectedDestinationId = paymentDestinations.first.id;
    }
    emit(CustomOrderPaymentChanged());
  }

  void selectPaymentDestination(int id) {
    selectedDestinationId = id;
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

  String _mimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) return 'image/heic';
    return 'image/jpeg';
  }

  String _uploadUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    final origin = Uri.parse(ApiConfig.origin);
    if (uri.scheme == 'http' &&
        origin.scheme == 'https' &&
        uri.host == origin.host) {
      return uri.replace(scheme: 'https').toString();
    }
    return url;
  }

  Future<String> _uploadCustomOrderImage(File file) async {
    final bytes = await file.readAsBytes();
    final mimeType = _mimeType(file.path);
    final created = await DioClient().dio.post(
      '/custom-orders/uploads',
      data: {
        'file_type': 'image',
        'mime_type': mimeType,
        'file_size': bytes.length,
      },
    );
    final upload = UploadUrlResponse.fromJson(created.data);
    if (!upload.success || upload.key.isEmpty || upload.uploadUrl.isEmpty) {
      throw Exception(
        upload.message.isNotEmpty
            ? upload.message
            : 'تعذر تجهيز رفع صورة الطلب',
      );
    }

    final contentType = upload.contentType.isNotEmpty
        ? upload.contentType
        : mimeType;
    await DioClient().dio.put(
      _uploadUrl(upload.uploadUrl),
      data: bytes,
      options: Options(
        contentType: contentType,
        headers: {
          ...upload.headers,
          'Content-Type': contentType,
        },
      ),
    );
    return upload.key;
  }

  Future<void> submitCustomOrder() async {
    if (pickupAddressController.text.trim().isEmpty) {
      emit(CustomOrderError('برجاء كتابة عنوان الاستلام أولاً'));
      return;
    }

    if (recipientNameController.text.trim().isEmpty) {
      emit(CustomOrderError('برجاء كتابة اسم المستلم أولاً'));
      return;
    }

    final phone = AppValidator.normalizePhoneNumber(phoneController.text);
    phoneController.text = phone;
    final phoneError = AppValidator.validatePhoneNumber(phone);
    if (phoneError != null) {
      emit(CustomOrderError(phoneError));
      return;
    }

    if (dropoffAddressController.text.trim().isEmpty) {
      emit(CustomOrderError('برجاء كتابة عنوان التسليم أولاً'));
      return;
    }

    if (detailsController.text.trim().isEmpty) {
      emit(CustomOrderError('برجاء كتابة تفاصيل الطلب أولاً'));
      return;
    }

    if (selectedImage == null) {
      emit(CustomOrderError('برجاء إرفاق صورة الطلب أولاً'));
      return;
    }

    if (isTransfer) {
      if (destinationsLoading) {
        emit(CustomOrderError('جاري تحميل أرقام التحويل، حاول بعد لحظات'));
        return;
      }
      if (selectedDestination == null) {
        emit(CustomOrderError('من فضلك اختر رقم التحويل أولاً'));
        return;
      }
      if (transferReceiptImage == null) {
        emit(CustomOrderError('من فضلك ارفع صورة التحويل أولاً'));
        return;
      }
    }

    emit(CustomOrderLoading());

    try {
      final destination = selectedDestination;
      final recipientPhone = AppValidator.normalizePhoneNumber(
        phoneController.text,
      );
      final recipientName = recipientNameController.text.trim();
      final dropoff = dropoffAddress;
      final imageKey = await _uploadCustomOrderImage(selectedImage!);
      final payload = <String, dynamic>{
        'details': detailsController.text.trim(),
        'phone': recipientPhone,
        'sender_name': recipientName,
        'sender_phone': recipientPhone,
        'pickup_address_text': pickupAddressController.text.trim(),
        'pickup_instructions': detailsController.text.trim(),
        'recipient_name': recipientName,
        'recipient_phone': recipientPhone,
        'dropoff_address_text': dropoffAddressController.text.trim(),
        if (dropoff != null) 'dropoff_latitude': dropoff.latitude,
        if (dropoff != null) 'dropoff_longitude': dropoff.longitude,
        if (dropoff?.landmark?.trim().isNotEmpty ?? false)
          'dropoff_instructions': dropoff!.landmark!.trim(),
        'payment_method': selectedPaymentMethod,
        if (serviceId != null && serviceId!.trim().isNotEmpty)
          'service_id': int.tryParse(serviceId!) ?? serviceId,
        if (storeId != null && storeId!.trim().isNotEmpty)
          'store_id': int.tryParse(storeId!) ?? storeId,
        if (isTransfer && destination != null)
          'payment_destination_id': destination.id,
        'images': [imageKey],
        'images_json': [imageKey],
      };

      final Object body;
      if (transferReceiptImage != null) {
        body = FormData.fromMap(
          {
            ...payload,
            'payment_image': await _filePart(transferReceiptImage!),
          },
          ListFormat.multiCompatible,
        );
      } else {
        body = payload;
      }

      final raw = await DioClient().dio.post('/custom-orders', data: body);
      final CreatedOrderResponse response =
          CreatedOrderResponse.fromJson(raw.data);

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
        emit(
          CustomOrderSuccess(
            orderId: response.orderId,
            message: response.message,
          ),
        );
      }
    } catch (e) {
      debugPrint('Custom order error: $e');

      if (!isClosed) {
        emit(CustomOrderError(ApiExceptionHandler.getErrorMessage(e)));
      }
    }
  }

  @override
  Future<void> close() {
    detailsController.dispose();
    phoneController.dispose();
    recipientNameController.dispose();
    pickupAddressController.dispose();
    dropoffAddressController.dispose();

    return super.close();
  }
}
