class ServiceModel {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final String categoryType;
  final String badgeText;
  final String tagText;
  final bool isPro;

  bool get isCustomOrder =>
      categoryType.trim().toLowerCase() == 'custom_order';

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.categoryType,
    required this.badgeText,
    required this.tagText,
    this.isPro = false,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id']?.toString() ?? '',
      title: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imagePath: json['icon_url']?.toString() ?? '',
      categoryType: json['category_type']?.toString() ?? '',
      badgeText: json['badge_text']?.toString() ?? '',
      tagText: json['tag_text']?.toString() ?? '',
      isPro: json['is_pro'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': title,
      'description': description,
      'icon_url': imagePath,
      'category_type': categoryType,
      'badge_text': badgeText,
      'tag_text': tagText,
      'is_pro': isPro,
    };
  }
}