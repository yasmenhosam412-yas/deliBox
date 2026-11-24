import 'package:delibox/core/network/api_handler.dart';
import 'package:delibox/core/network/dio_client.dart';
import 'package:delibox/features/product/logic/product_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../service/api/api_service.dart';
import '../../store/models/store_response_model.dart';
import '../data/models/product_item_model.dart';

class ProductCubit extends Cubit<ProductState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  ProductCubit() : super(ProductInitial());

  List<ProductItemModel> _allProducts = [];
  List<StoreCategoryModel> _categories = [];

  Future<void> fetchProducts({
    required String serviceId,
    required String storeId,
  }) async {
    emit(ProductLoadingState());
    try {
      List<StoreCategoryModel> categories = const [];
      try {
        final store = await _apiService.getStoresCategory(serviceId, storeId);
        categories = List<StoreCategoryModel>.from(store.categories)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      } catch (_) {
        // Categories are optional; we can still show products.
      }

      final response = await _apiService.getProductsByServiceAndStore(
        serviceId,
        storeId,
      );

      dynamic productsData = response;
      if (response is Map) {
        productsData = response['data'] ?? response['products'] ?? [];
      }

      if (productsData is! List) {
        throw const FormatException('استجابة المنتجات غير متوقعة');
      }

      final products = productsData
          .whereType<Map>()
          .map(
            (json) =>
                ProductItemModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();

      // If the store endpoint had no categories, derive them from products.
      if (categories.isEmpty) {
        categories = _categoriesFromProducts(products);
      }

      _allProducts = products;
      _categories = categories;

      // Require a category selection — pick the first one, never "all".
      // If the store has no categories at all, show products unfiltered.
      final first = categories.isNotEmpty ? categories.first : null;
      final visible = first == null
          ? List<ProductItemModel>.from(_allProducts)
          : _filterProducts(
              categoryId: first.id,
              categoryName: first.name,
            );

      emit(
        ProductsLoadedState(
          allProducts: List.unmodifiable(_allProducts),
          products: visible,
          categories: List.unmodifiable(_categories),
          selectedCategoryId: first?.id,
          selectedCategoryName: first?.name,
        ),
      );
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  void selectCategory(StoreCategoryModel category) {
    final current = state;
    if (current is! ProductsLoadedState) return;

    emit(
      current.copyWith(
        selectedCategoryId: category.id,
        selectedCategoryName: category.name,
        products: _filterProducts(
          categoryId: category.id,
          categoryName: category.name,
        ),
      ),
    );
  }

  List<ProductItemModel> _filterProducts({
    required int categoryId,
    required String categoryName,
  }) {
    final filtered = _allProducts
        .where(
          (p) => p.belongsToCategory(
            categoryId: categoryId,
            categoryName: categoryName,
          ),
        )
        .toList();

    // If nothing matched by id/name (API shape mismatch), fall back to all
    // products only when every product lacks category data.
    if (filtered.isEmpty &&
        _allProducts.every((p) => p.categoryId == null && (p.categoryName == null || p.categoryName!.isEmpty))) {
      return List<ProductItemModel>.from(_allProducts);
    }
    return filtered;
  }

  List<StoreCategoryModel> _categoriesFromProducts(
    List<ProductItemModel> products,
  ) {
    final seen = <String>{};
    final result = <StoreCategoryModel>[];

    for (final product in products) {
      final name = product.categoryName?.trim();
      if (name == null || name.isEmpty) continue;
      final key = '${product.categoryId ?? name}::$name';
      if (!seen.add(key)) continue;
      result.add(
        StoreCategoryModel(
          id: product.categoryId ?? result.length + 1,
          name: name,
          iconUrl: null,
          sortOrder: result.length,
        ),
      );
    }
    return result;
  }

  Future<void> getProductDetails({
    required String serviceId,
    required String storeId,
    required String productId,
  }) async {
    emit(ProductLoadingState());
    try {
      final product = await _apiService.getProductDetails(
        serviceId,
        storeId,
        productId,
      );
      emit(ProductDetailsLoadedState(product: product));
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }
}
