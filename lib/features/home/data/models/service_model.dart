import 'package:json_annotation/json_annotation.dart';

part 'service_model.g.dart';

@JsonSerializable()
class ServiceModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'name')
  final String title;

  @JsonKey(name: 'description')
  final String description;

  @JsonKey(name: 'icon_url')
  final String imagePath;

  @JsonKey(name: 'badge_text')
  final String badgeText;

  @JsonKey(name: 'tag_text')
  final String tagText;

  @JsonKey(name: 'is_pro')
  final bool isPro;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.badgeText,
    required this.tagText,
    this.isPro = false,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) => _$ServiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceModelToJson(this);
}