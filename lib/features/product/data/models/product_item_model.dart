
import 'package:deli_box/features/product/data/models/product_option_group_model.dart';

class ProductItemModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double basePrice;
  final double? discountPrice;
  final bool isAvailable;
  final bool isActive;
  final bool isBestSeller;
  bool isFavorite = false;
  final String quantity;
  final List<ProductOptionGroup> options;

  ProductItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.basePrice,
    this.discountPrice,
    required this.isAvailable,
    required this.isActive,
    this.isBestSeller = false,
    required this.options,
    this.quantity = '',
  });

  double get price => basePrice;

  factory ProductItemModel.fromJson(Map<String, dynamic> json) {
    final basePriceVal = double.tryParse(json['base_price']?.toString() ?? '0') ?? 0.0;

    return ProductItemModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      basePrice: basePriceVal,
      discountPrice: json['discount_price'] != null
          ? double.tryParse(json['discount_price'].toString())
          : null,
      isAvailable: json['is_available'] ?? true,
      isActive: json['is_active'] ?? true,
      isBestSeller: json['is_is_best_seller'] ?? json['is_best_seller'] ?? false,
      quantity: json['quantity']?.toString() ?? '',
      options: json['options'] != null
          ? (json['options'] as List)
          .map((group) => ProductOptionGroup.fromJson(group))
          .toList()
          : [],
    );
  }
}