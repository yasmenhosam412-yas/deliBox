class PaymentDestinationModel {
  final int id;
  final String name;
  final String phone;

  const PaymentDestinationModel({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory PaymentDestinationModel.fromJson(Map<String, dynamic> json) {
    return PaymentDestinationModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      phone: (json['phone'] ?? '').toString().trim(),
    );
  }

  /// Reads `GET /api/v1/client/payment-destinations`.
  static List<PaymentDestinationModel> listFromResponse(dynamic response) {
    dynamic data = response;
    if (data is Map) {
      data = data['data'] ?? data;
    }
    if (data is Map) {
      data = data['payment_destinations'] ?? data['data'] ?? const [];
    }
    if (data is! List) return const [];

    return data
        .whereType<Map>()
        .map(
          (item) => PaymentDestinationModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((item) => item.id > 0 && item.phone.isNotEmpty)
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
    };
  }

  factory PaymentDestinationModel.dummy() {
    return const PaymentDestinationModel(
      id: 4,
      name: 'فودافون',
      phone: '01205179358',
    );
  }
}
