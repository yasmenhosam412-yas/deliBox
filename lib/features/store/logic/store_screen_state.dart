import '../../product/data/models/product_item_model.dart';

abstract class StoreScreenState {}

class StoreScreenInitial extends StoreScreenState {}

class StoreScreenLoading extends StoreScreenState {}

class StoreScreenSuccess extends StoreScreenState {
  final List<String> categories;
  final List<ProductItemModel> products;
  final String selectedCategory; // القسم المختار حالياً

  StoreScreenSuccess({
    required this.categories,
    required this.products,
    required this.selectedCategory,
  });

  // إضافة دالة copyWith لتسهيل تحديث الحالة
  StoreScreenSuccess copyWith({
    List<String>? categories,
    List<ProductItemModel>? products,
    String? selectedCategory,
  }) {
    return StoreScreenSuccess(
      categories: categories ?? this.categories,
      products: products ?? this.products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class StoreScreenError extends StoreScreenState {
  final String message;
  StoreScreenError(this.message);
}