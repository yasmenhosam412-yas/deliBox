import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_handler.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/payment_config.dart';
import '../../../service/api/api_service.dart';
import '../../address/data/models/address_model.dart';
import '../../address/service/address_remote_data_source.dart';
import 'custom_order_state.dart';

class _UploadSlot {
  const _UploadSlot({
    required this.uploadUrl,
    required this.headers,
    this.fileUrl,
  });

  final String uploadUrl;
  final String? fileUrl;
  final Map<String, dynamic> headers;
}

class CustomOrderCubit extends Cubit<CustomOrderState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  CustomOrderCubit({this.serviceTitle}) : super(CustomOrderInitial()) {
    _prepare();
  }

  /// Hatly service name chosen before this screen, when one was passed.
  final String? serviceTitle;

  final detailsController = TextEditingController();
  final recipientNameController = TextEditingController();
  final phoneController = TextEditingController();
  final pickupAddressController = TextEditingController();
  final dropoffAddressController = TextEditingController();

  File? selectedImage;
  String selectedPaymentMethod = PaymentConfig.cash;
  File? transferReceiptImage;

  int? addressId;
  String? addressLabel;

  Future<void> _prepare() async {
    await _loadProfile();
    await refreshDeliveryAddress();
  }

  void setTransferReceiptImage(File image) {
    transferReceiptImage = image;
    if (!isClosed) emit(CustomOrderInitial());
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = _cachedProfile(prefs.getString('cached_profile_data')) ??
        _cachedProfile(prefs.getString('cached_user_profile'));
    _applyProfile(cached, prefsPhone: prefs.getString('user_phone'));

    try {
      final response = await _apiService.getProfile();
      final fresh = _profileMap(response);
      if (fresh == null || isClosed) return;
      final phone = _readPhone(fresh);
      if (phone != null) await prefs.setString('user_phone', phone);
      _applyProfile(fresh);
    } catch (_) {}
  }

  void _applyProfile(Map<dynamic, dynamic>? profile, {String? prefsPhone}) {
    if (isClosed) return;
    var changed = false;
    if (recipientNameController.text.trim().isEmpty) {
      final name = profile == null ? null : _readName(profile);
      if (name != null) {
        recipientNameController.text = name;
        changed = true;
      }
    }
    if (phoneController.text.trim().isEmpty) {
      final phone = profile == null ? prefsPhone : _readPhone(profile) ?? prefsPhone;
      if (phone != null && phone.isNotEmpty) {
        phoneController.text = phone;
        changed = true;
      }
    }
    if (changed) emit(CustomOrderInitial());
  }

  Future<void> refreshDeliveryAddress({bool overwriteDropoff = false}) async {
    try {
      final addresses = await AddressRemoteDataSource().getAddresses();
      final chosen = addresses.where((item) => item.isDefault).firstOrNull ??
          (addresses.isEmpty ? null : addresses.first);
      addressId = chosen?.id;
      addressLabel = chosen == null ? null : _addressText(chosen);
      final canFill = overwriteDropoff ||
          dropoffAddressController.text.trim().isEmpty;
      if (canFill && addressLabel != null && addressLabel!.isNotEmpty) {
        dropoffAddressController.text = addressLabel!;
      }
    } catch (_) {
      addressId = null;
      addressLabel = null;
    }
    if (!isClosed) emit(CustomOrderInitial());
  }

  void changePaymentMethod(String method) {
    selectedPaymentMethod = method;
    if (method != PaymentConfig.wallet) transferReceiptImage = null;
    if (!isClosed) emit(CustomOrderPaymentChanged());
  }

  void addSuggestionToFields(String text) {
    if (detailsController.text.isEmpty) {
      detailsController.text = text;
    } else {
      detailsController.text += "، $text";
    }
    if (!isClosed) emit(CustomOrderInitial());
  }

  void setCompressedImage(File image) {
    selectedImage = image;
    if (!isClosed) emit(CustomOrderImagePicked());
  }

  /// إرسال الطلب الخاص للسيرفر
  Future<void> submitCustomOrder() async {
    final recipientName = recipientNameController.text.trim();
    if (recipientName.isEmpty) {
      emit(CustomOrderError("برجاء كتابة اسم المستلم"));
      return;
    }

    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      emit(CustomOrderError("برجاء إضافة هاتف المستلم"));
      return;
    }

    final pickup = pickupAddressController.text.trim();
    if (pickup.isEmpty) {
      emit(CustomOrderError("برجاء كتابة عنوان الاستلام"));
      return;
    }

    final dropoff = dropoffAddressController.text.trim();
    if (dropoff.isEmpty) {
      emit(CustomOrderError("برجاء كتابة عنوان التسليم"));
      return;
    }

    final details = detailsController.text.trim();
    if (details.isEmpty) {
      emit(CustomOrderError("برجاء كتابة تفاصيل الطلب أولاً"));
      return;
    }

    if (selectedPaymentMethod == PaymentConfig.wallet &&
        transferReceiptImage == null) {
      emit(CustomOrderError("برجاء إرفاق إيصال التحويل"));
      return;
    }

    emit(CustomOrderLoading());

    try {
      final description = (serviceTitle == null || serviceTitle!.trim().isEmpty)
          ? details
          : '${serviceTitle!.trim()}\n$details';

      final images = await _uploadOrderImages();
      final body = <String, dynamic>{
        'pickup_address_text': pickup,
        'recipient_name': recipientName,
        'recipient_phone': phone,
        'dropoff_address_text': dropoff,
        'details': description,
        'description': description,
        'phone': phone,
        'payment_method': selectedPaymentMethod,
        if (images.isNotEmpty) 'images_json': images,
        if (addressId != null && dropoff == addressLabel) 'address_id': addressId,
      };

      final dynamic response;
      if (transferReceiptImage != null ||
          (selectedImage != null && images.isEmpty)) {
        final form = FormData.fromMap({
          ...body,
          if (selectedImage != null && images.isEmpty)
            'images_json': [await _filePart(selectedImage!)],
          if (transferReceiptImage != null)
            'payment_image': await _filePart(transferReceiptImage!),
        });
        final raw = await DioClient().dio.post('/custom-orders', data: form);
        response = raw.data;
      } else {
        response = await _apiService.createCustomOrder(body: body);
      }

      if (response is Map && response['success'] == false) {
        emit(
          CustomOrderError(
            response['message']?.toString().trim().isNotEmpty == true
                ? response['message'].toString()
                : 'حدث خطأ أثناء إرسال طلبك، حاول مجدداً',
          ),
        );
        return;
      }

      if (!isClosed) {
        emit(CustomOrderSuccess(orderId: _orderIdFrom(response)));
      }
    } catch (e) {
      if (!isClosed) emit(CustomOrderError(_errorMessage(e)));
    }
  }

  int? _orderIdFrom(dynamic response) {
    if (response is! Map) return null;
    final data = response['data'];
    final nested = data is Map ? data['order'] : null;
    final candidates = <dynamic>[
      response['id'],
      response['order_id'],
      if (data is Map) data['id'],
      if (data is Map) data['order_id'],
      if (nested is Map) nested['id'],
    ];
    for (final value in candidates) {
      final id = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
      if (id != null && id > 0) return id;
    }
    return null;
  }

  Future<MultipartFile> _filePart(File file) {
    final name = file.path.split(RegExp(r'[\\/]')).last;
    return MultipartFile.fromFile(file.path, filename: name);
  }

  /// Upload the product photo, then send the stored address as images_json.
  Future<List<String>> _uploadOrderImages() async {
    final file = selectedImage;
    if (file == null) return const [];

    try {
      final raw = await DioClient().dio.post(
        '/custom-orders/uploads',
        data: FormData.fromMap({'image': await _filePart(file)}),
      );
      final slot = _readUploadSlot(raw.data);
      if (slot != null) {
        await _putUploadedFile(slot, file);
        final fileUrl = slot.fileUrl;
        if (fileUrl != null) return [fileUrl];
      }
      return _storedImageUrls(raw.data);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _putUploadedFile(_UploadSlot slot, File file) {
    return Dio().put(
      slot.uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          'Content-Type': _contentType(file),
          ...slot.headers,
        },
      ),
    );
  }

  _UploadSlot? _readUploadSlot(dynamic response) {
    final maps = <Map>[
      if (response is Map) response,
      if (response is Map && response['data'] is Map) response['data'] as Map,
    ];
    for (final map in maps) {
      final upload = map['upload_url'] ?? map['signed_url'] ?? map['presigned_url'];
      final uploadUrl = upload?.toString().trim() ?? '';
      if (uploadUrl.isEmpty) continue;
      final file = map['file_url'] ?? map['public_url'] ?? map['url'] ?? map['path'];
      final fileUrl = file?.toString().trim() ?? '';
      final headers = map['headers'];
      return _UploadSlot(
        uploadUrl: uploadUrl,
        fileUrl: fileUrl.isEmpty || fileUrl == uploadUrl ? null : fileUrl,
        headers: headers is Map
            ? headers.map((key, value) => MapEntry('$key', value))
            : const {},
      );
    }
    return null;
  }

  List<String> _storedImageUrls(dynamic response) {
    if (response is! Map) return const [];
    return _collectImageUrls(response['data'] ?? response);
  }

  List<String> _collectImageUrls(dynamic node) {
    if (node is String) {
      final text = node.trim();
      return text.isEmpty ? const [] : [text];
    }
    if (node is List) {
      return [for (final item in node) ..._collectImageUrls(item)];
    }
    if (node is! Map) return const [];

    const keys = [
      'url',
      'path',
      'image',
      'image_url',
      'file_url',
      'public_url',
      'full_url',
      'original_url',
      'location',
      'images',
      'urls',
      'paths',
      'files',
    ];
    return [
      for (final key in keys)
        if (node[key] != null) ..._collectImageUrls(node[key]),
    ];
  }

  String _contentType(File file) {
    final path = file.path.toLowerCase();
    if (path.endsWith('.png')) return 'image/png';
    if (path.endsWith('.webp')) return 'image/webp';
    if (path.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  Map<dynamic, dynamic>? _cachedProfile(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return decoded;
    } catch (_) {}
    return null;
  }

  Map<dynamic, dynamic>? _profileMap(dynamic response) {
    if (response is! Map) return null;
    final data = response['data'];
    if (data is Map) return data;
    return response;
  }

  String? _readName(Map<dynamic, dynamic> map) {
    final value = map['name'] ?? map['full_name'];
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  String? _readPhone(Map<dynamic, dynamic> map) {
    final value = map['phone'] ?? map['phone_number'] ?? map['mobile'];
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  String _addressText(AddressModel address) {
    final label = address.addressLabel.trim();
    final street = address.streetDetails.trim();
    if (label.isEmpty) return street;
    if (street.isEmpty) return label;
    return '$label — $street';
  }

  String _fieldError(String field, String raw) {
    const labels = {
      'pickup_address_text': 'عنوان الاستلام',
      'recipient_name': 'اسم المستلم',
      'recipient_phone': 'هاتف المستلم',
      'dropoff_address_text': 'عنوان التسليم',
    };
    final label = labels[field];
    if (label != null &&
        (raw.isEmpty || raw == 'validation.required' || raw.contains('required'))) {
      return 'حقل $label مطلوب';
    }
    if (raw.isNotEmpty && raw != 'validation.required') return raw;
    return label == null ? 'بعض البيانات ناقصة' : 'حقل $label مطلوب';
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final entry = errors.entries.first;
          final raw = entry.value is List && (entry.value as List).isNotEmpty
              ? (entry.value as List).first.toString()
              : entry.value?.toString() ?? '';
          return _fieldError(entry.key.toString(), raw);
        }
        final message = data['message']?.toString().trim() ?? '';
        if (message.isNotEmpty) return message;
      }
      return ApiExceptionHandler.getErrorMessage(error);
    }
    return 'حدث خطأ أثناء إرسال طلبك، حاول مجدداً';
  }

  @override
  Future<void> close() {
    detailsController.dispose();
    recipientNameController.dispose();
    phoneController.dispose();
    pickupAddressController.dispose();
    dropoffAddressController.dispose();
    return super.close();
  }
}
