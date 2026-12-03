import 'address_model.dart';
import 'city_model.dart';
import 'region_model.dart';

/// `GET /city`.
class CityListResponse {
  final List<CityModel> cities;

  const CityListResponse({required this.cities});

  factory CityListResponse.fromJson(dynamic json) {
    final raw = json is Map ? (json['data'] ?? const []) : json;
    if (raw is! List) {
      throw FormatException('استجابة المدن غير متوقعة: ${raw.runtimeType}');
    }
    return CityListResponse(
      cities: [
        for (final item in raw)
          if (item is Map) CityModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

/// `GET /cities/{cityId}/regions`.
class RegionListResponse {
  final List<RegionModel> regions;

  const RegionListResponse({required this.regions});

  factory RegionListResponse.fromJson(dynamic json) {
    final raw = json is Map ? (json['data'] ?? json) : json;
    if (raw is! List) {
      throw FormatException('استجابة المناطق غير متوقعة: ${raw.runtimeType}');
    }
    return RegionListResponse(
      regions: [
        for (final item in raw)
          if (item is Map)
            RegionModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

/// `GET /addresses`.
class AddressListResponse {
  final List<AddressModel> addresses;

  const AddressListResponse({required this.addresses});

  factory AddressListResponse.fromJson(dynamic json) {
    return AddressListResponse(
      addresses: [
        for (final item in _extractList(json))
          if (item is Map)
            AddressModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

/// `POST /addresses`, `GET /addresses/{id}`, and `PUT /addresses/{id}`.
class AddressResponse {
  final bool success;
  final String message;
  final AddressModel? address;

  const AddressResponse({
    required this.success,
    required this.message,
    this.address,
  });

  factory AddressResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return const AddressResponse(success: true, message: '');
    }
    final root = Map<String, dynamic>.from(json);
    final data = root['data'];
    final addressMap = data is Map
        ? (data['address'] is Map ? data['address'] as Map : data)
        : (root['address'] is Map ? root['address'] as Map : null);
    return AddressResponse(
      success: root['success'] != false,
      message: root['message']?.toString() ?? '',
      address: addressMap == null
          ? null
          : AddressModel.fromJson(Map<String, dynamic>.from(addressMap)),
    );
  }
}

List<dynamic> _extractList(dynamic response) {
  if (response is List) return response;
  if (response is! Map) return const [];
  final data = response['data'];
  if (data is List) return data;
  if (data is Map) {
    for (final key in ['addresses', 'items', 'data']) {
      if (data[key] is List) return data[key] as List;
    }
  }
  if (response['addresses'] is List) return response['addresses'] as List;
  return const [];
}
