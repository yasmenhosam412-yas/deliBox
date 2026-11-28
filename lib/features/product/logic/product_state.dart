import '../../store/models/store_response_model.dart';
import '../data/models/product_item_model.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoadingState extends ProductState {}

class ProductsLoadedState extends ProductState {
  final List<ProductItemModel> allProducts;
  final List<ProductItemModel> products;
  final List<StoreCategoryModel> categories;
  final int? selectedCategoryId;
  final String? selectedCategoryName;
  final bool hasMore;
  final bool isLoadingMore;

  ProductsLoadedState({
    required this.allProducts,
    required this.products,
    required this.categories,
    this.selectedCategoryId,
    this.selectedCategoryName,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  ProductsLoadedState copyWith({
    List<ProductItemModel>? allProducts,
    List<ProductItemModel>? products,
    List<StoreCategoryModel>? categories,
    int? selectedCategoryId,
    String? selectedCategoryName,
    bool? hasMore,
    bool? isLoadingMore,
    bool clearSelection = false,
  }) {
    return ProductsLoadedState(
      allProducts: allProducts ?? this.allProducts,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategoryId:
          clearSelection ? null : (selectedCategoryId ?? this.selectedCategoryId),
      selectedCategoryName: clearSelection
          ? null
          : (selectedCategoryName ?? this.selectedCategoryName),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ProductDetailsLoadedState extends ProductState {
  final ProductItemModel product;
  ProductDetailsLoadedState({required this.product});
}

class ProductErrorState extends ProductState {
  final String message;
  ProductErrorState({required this.message});
}
