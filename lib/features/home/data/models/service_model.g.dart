
part of 'service_model.dart';


ServiceModel _$ServiceModelFromJson(Map<String, dynamic> json) => ServiceModel(
  id: json['id']?.toString() ?? '',
  title: json['name'] as String? ?? '',
  description: json['description'] as String? ?? '',
  imagePath: json['icon_url'] as String? ?? '',
  badgeText: json['badge_text'] as String? ?? '',
  tagText: json['tag_text'] as String? ?? '',
  isPro: json['is_pro'] as bool? ?? false,
);

Map<String, dynamic> _$ServiceModelToJson(ServiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.title,
      'description': instance.description,
      'icon_url': instance.imagePath,
      'badge_text': instance.badgeText,
      'tag_text': instance.tagText,
      'is_pro': instance.isPro,
    };