class CityModel {
  final int id;
  final String name;
  final String code;

  CityModel({required this.id, required this.name, required this.code});

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'],
      name: json['name'] ?? '',
      code: json['code'] ?? '',
    );
  }
}