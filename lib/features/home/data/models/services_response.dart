import 'service_model.dart';

/// `GET /services`.
class ServicesResponse {
  final List<ServiceModel> services;

  const ServicesResponse({required this.services});

  factory ServicesResponse.fromJson(dynamic json) {
    dynamic servicesData = json;
    if (json is Map) {
      final data = json['data'];
      servicesData = data ?? json['services'];
      if (servicesData is! List && data is Map) {
        servicesData = data['services'] ?? data['data'];
      }
    }

    if (servicesData is! List) {
      throw const FormatException('Invalid services response format');
    }

    return ServicesResponse(
      services: [
        for (final item in servicesData)
          if (item is Map)
            ServiceModel.fromJson(Map<String, dynamic>.from(item))
          else
            throw const FormatException('Invalid service item format'),
      ],
    );
  }
}
