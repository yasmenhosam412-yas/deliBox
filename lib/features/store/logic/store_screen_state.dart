import '../../product/data/models/product_item_model.dart';
import '../models/store_response_model.dart';

abstract class StoreScreenState {}

class StoreScreenInitial extends StoreScreenState {}

class StoreScreenLoading extends StoreScreenState {}

class StoreScreenSuccess extends StoreScreenState {
  final List<String> categories;
  final List<StoreCategoryModel> categoryModels;
  final List<ProductItemModel> products;
  final String selectedCategory;
  final int? selectedCategoryId;

  StoreScreenSuccess({
    required this.categories,
    required this.categoryModels,
    required this.products,
    required this.selectedCategory,
    this.selectedCategoryId,
  });

  StoreScreenSuccess copyWith({
    List<String>? categories,
    List<StoreCategoryModel>? categoryModels,
    List<ProductItemModel>? products,
    String? selectedCategory,
    int? selectedCategoryId,
  }) {
    return StoreScreenSuccess(
      categories: categories ?? this.categories,
      categoryModels: categoryModels ?? this.categoryModels,
      products: products ?? this.products,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    );
  }
}

class StoreScreenError extends StoreScreenState {
  final String message;
  StoreScreenError(this.message);
}
