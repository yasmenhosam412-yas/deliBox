
class PaymentDestinationModel {
  final int id;
  final String name;
  final String accountNumber;
  final String accountName;
  final String type;

  const PaymentDestinationModel({
    required this.id,
    required this.name,
    required this.accountNumber,
    required this.accountName,
    required this.type,
  });

  factory PaymentDestinationModel.fromJson(Map<String, dynamic> json) {
    return PaymentDestinationModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      accountNumber: json['account_number'] ?? '',
      accountName: json['account_name'] ?? '',
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'account_number': accountNumber,
      'account_name': accountName,
      'type': type,
    };
  }

  factory PaymentDestinationModel.dummy() {
    return const PaymentDestinationModel(
      id: 1,
      name: 'Vodafone Cash',
      accountNumber: '01012345678',
      accountName: 'Store Owner',
      type: 'wallet',
    );
  }
}
