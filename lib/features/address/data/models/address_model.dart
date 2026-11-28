class AddressModel {
  final int? id;
  final int regionId;
  final String addressLabel; // مثل: المنزل، العمل
  final String streetDetails;
  final double latitude;
  final double longitude;
  final String? landmark;
  final bool isDefault;
  final String? cityName;
  final String? regionName;
  final int? cityId;
  AddressModel({
    this.id,
    required this.regionId,
    required this.addressLabel,
    required this.streetDetails,
    required this.latitude,
    required this.longitude,
    this.landmark,
    this.isDefault = false,
    this.cityName,
    this.regionName,
    this.cityId,
  });
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final region = json['region'] is Map
        ? Map<String, dynamic>.from(json['region'] as Map)
        : null;
    final city = region?['city'] is Map
        ? Map<String, dynamic>.from(region!['city'] as Map)
        : null;
    return AddressModel(
      id: _asInt(json['id']),
      regionId: _asInt(json['region_id'] ?? region?['id']) ?? 0,
      addressLabel: _asString(json['address_label']),
      streetDetails: _asString(json['street_details']),
      latitude: double.tryParse(json['latitude']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ?? 0.0,
      landmark: _asString(json['landmark']),
      isDefault: json['is_default'] == true || json['is_default'] == 1,
      cityName: _asString(city?['name']),
      regionName: _asString(region?['name']),
      cityId: _asInt(city?['id']),
    );
  }
  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
  static String _asString(dynamic value) => value?.toString().trim() ?? '';

  AddressModel copyWith({bool? isDefault}) {
    return AddressModel(
      id: id,
      regionId: regionId,
      addressLabel: addressLabel,
      streetDetails: streetDetails,
      latitude: latitude,
      longitude: longitude,
      landmark: landmark,
      isDefault: isDefault ?? this.isDefault,
      cityName: cityName,
      regionName: regionName,
      cityId: cityId,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'region_id': regionId,
      'address_label': addressLabel,
      'street_details': streetDetails,
      'latitude': latitude,
      'longitude': longitude,
      'landmark': landmark,
      'is_default': isDefault ? 1 : 0,
    };
  }
}