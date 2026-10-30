class UserProfileModel {
  final String name;
  final String email;
  final String phone;
  final String? gender;

  UserProfileModel({
    required this.name,
    required this.email,
    required this.phone,
    this.gender,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      gender: json['gender']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      if (gender != null) 'gender': gender,
    };
  }
}