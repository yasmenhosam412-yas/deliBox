import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../../product/data/models/product_item_model.dart';
import '../models/store_response_model.dart';
import '../repositories/store_screen_repository.dart';
import 'store_screen_state.dart';

class StoreScreenCubit extends Cubit<StoreScreenState> {
  final StoreScreenRepository _repository;

  StoreScreenCubit(this._repository) : super(StoreScreenInitial());

  List<ProductItemModel> _allProducts = [];
  List<StoreCategoryModel> _categoryModels = [];

  @override
  void emit(StoreScreenState state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> fetchStoreData(String serviceId, String storeId) async {
    emit(StoreScreenLoading());
    try {
      final storeResponse =
          await _repository.getStoreDetails(serviceId, storeId);
      _allProducts = await _repository.getProducts(serviceId, storeId);

      _categoryModels = List<StoreCategoryModel>.from(storeResponse.categories)
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      if (_categoryModels.isEmpty) {
        _categoryModels = _categoriesFromProducts(_allProducts);
      }

      // No "الكل" — user browses one category at a time.
      // If the store has no categories at all, show products unfiltered.
      final first =
          _categoryModels.isNotEmpty ? _categoryModels.first : null;
      final visible = first == null
          ? List<ProductItemModel>.from(_allProducts)
          : _filterProducts(first);

      emit(
        StoreScreenSuccess(
          categories: _categoryModels.map((c) => c.name).toList(),
          categoryModels: _categoryModels,
          products: visible,
          selectedCategory: first?.name ?? '',
          selectedCategoryId: first?.id,
        ),
      );
    } catch (e) {
      emit(StoreScreenError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  void filterByCategory(String categoryName) {
    final current = state;
    if (current is! StoreScreenSuccess) return;

    StoreCategoryModel? category;
    for (final c in _categoryModels) {
      if (c.name == categoryName) {
        category = c;
        break;
      }
    }
    if (category == null) return;

    emit(
      current.copyWith(
        selectedCategory: category.name,
        selectedCategoryId: category.id,
        products: _filterProducts(category),
      ),
    );
  }

  void selectCategory(StoreCategoryModel category) {
    filterByCategory(category.name);
  }

  List<ProductItemModel> _filterProducts(StoreCategoryModel category) {
    final filtered = _allProducts
        .where(
          (p) => p.belongsToCategory(
            categoryId: category.id,
            categoryName: category.name,
          ),
        )
        .toList();

    if (filtered.isEmpty &&
        _allProducts.every(
          (p) =>
              p.categoryId == null &&
              (p.categoryName == null || p.categoryName!.isEmpty),
        )) {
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
}
