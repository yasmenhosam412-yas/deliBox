import 'product_option_group_model.dart';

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'base_price': basePrice,
      'discount_price': discountPrice,
      'is_available': isAvailable,
      'is_active': isActive,
      'is_best_seller': isBestSeller,
      'quantity': quantity,
      'options': options.map((o) => o.toJson()).toList(),
    };
  }

  factory ProductItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = json.containsKey('data') &&
        json['data'] is Map<String, dynamic>
        ? json['data']
        : json;

    return ProductItemModel(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['image_url'] ?? '',
      basePrice: double.tryParse(data['base_price']?.toString() ?? '0') ?? 0.0,
      discountPrice: data['discount_price'] != null ? double.tryParse(
          data['discount_price'].toString()) : null,
      isAvailable: data['is_available'] ?? true,
      isActive: data['is_active'] ?? true,
      isBestSeller: data['is_best_seller'] ?? false,
      quantity: data['quantity']?.toString() ?? '',
      options: data['options'] != null
          ? (data['options'] as List).map((group) =>
          ProductOptionGroup.fromJson(group)).toList()
          : [],
    );
  }
}