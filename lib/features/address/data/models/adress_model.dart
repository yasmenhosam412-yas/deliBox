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
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      regionId: json['region_id'] ?? 0,
      addressLabel: json['address_label'] ?? '',
      streetDetails: json['street_details'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '0') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0') ?? 0.0,
      landmark: json['landmark'],
      isDefault: json['is_default'] == 1 || json['is_default'] == true,
      cityName: json['region']?['city']?['name'] ?? '',
      regionName: json['region']?['name'] ?? '',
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