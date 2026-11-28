import 'package:delibox/core/network/api_handler.dart';
import 'package:delibox/core/network/dio_client.dart';
import 'package:delibox/features/product/logic/product_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../service/api/api_service.dart';
import '../../store/models/store_response_model.dart';
import '../data/models/product_item_model.dart';
import '../data/product_list_parser.dart';

class ProductCubit extends Cubit<ProductState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  ProductCubit() : super(ProductInitial());

  String? _serviceId;
  String? _storeId;
  int? _categoryId;
  List<StoreCategoryModel> _categories = [];
  int _currentPage = 1;
  int _lastPage = 1;
  bool _loadingMore = false;

  Future<void> fetchProducts({
    required String serviceId,
    required String storeId,
  }) async {
    _serviceId = serviceId;
    _storeId = storeId;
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

      _categories = categories;

      if (categories.isEmpty) {
        final products = await _loadAllProducts(serviceId, storeId);
        emit(
          ProductsLoadedState(
            allProducts: List.unmodifiable(products),
            products: products,
            categories: const [],
            selectedCategoryId: null,
            selectedCategoryName: null,
          ),
        );
        return;
      }

      // Show categories only — user must pick one to load products.
      emit(
        ProductsLoadedState(
          allProducts: const [],
          products: const [],
          categories: List.unmodifiable(_categories),
          selectedCategoryId: null,
          selectedCategoryName: null,
        ),
      );
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// Loads products for one category directly
  /// (`/services/{serviceId}/stores/{storeId}/categories/{categoryId}/products`).
  Future<void> fetchProductsByCategory({
    required String serviceId,
    required String storeId,
    required int categoryId,
    String? categoryName,
  }) async {
    _serviceId = serviceId;
    _storeId = storeId;
    _categoryId = categoryId;
    _currentPage = 1;
    _lastPage = 1;
    emit(ProductLoadingState());
    try {
      final page = await _loadCategoryProducts(
        serviceId: serviceId,
        storeId: storeId,
        categoryId: categoryId,
        page: 1,
      );
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      emit(
        ProductsLoadedState(
          allProducts: List.unmodifiable(page.products),
          products: page.products,
          categories: const [],
          selectedCategoryId: categoryId,
          selectedCategoryName: categoryName,
          hasMore: page.hasMore,
        ),
      );
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// Next page from `data.meta` (`current_page` / `last_page`).
  Future<void> loadMore() async {
    final serviceId = _serviceId;
    final storeId = _storeId;
    final categoryId = _categoryId;
    if (serviceId == null || storeId == null || categoryId == null) return;
    if (isClosed || _loadingMore || _currentPage >= _lastPage) return;

    final current = state;
    if (current is! ProductsLoadedState) return;

    _loadingMore = true;
    emit(current.copyWith(isLoadingMore: true));
    try {
      final requested = _currentPage + 1;
      final page = await _loadCategoryProducts(
        serviceId: serviceId,
        storeId: storeId,
        categoryId: categoryId,
        page: requested,
      );
      if (isClosed) return;
      final latest = state;
      if (latest is! ProductsLoadedState) return;

      if (page.currentPage < requested || page.products.isEmpty) {
        _lastPage = _currentPage;
        emit(latest.copyWith(hasMore: false, isLoadingMore: false));
        return;
      }

      final known = latest.products.map((product) => product.id).toSet();
      final merged = List<ProductItemModel>.from(latest.products);
      for (final product in page.products) {
        if (known.add(product.id)) merged.add(product);
      }
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      emit(
        latest.copyWith(
          products: merged,
          allProducts: List.unmodifiable(merged),
          hasMore: _currentPage < _lastPage,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      final latest = state;
      if (!isClosed && latest is ProductsLoadedState) {
        emit(latest.copyWith(isLoadingMore: false));
      }
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> selectCategory(StoreCategoryModel category) async {
    final serviceId = _serviceId;
    final storeId = _storeId;
    final current = state;
    if (serviceId == null || storeId == null) return;
    if (current is! ProductsLoadedState) return;
    if (current.selectedCategoryId == category.id) return;

    emit(
      current.copyWith(
        selectedCategoryId: category.id,
        selectedCategoryName: category.name,
        products: const [],
      ),
    );

    try {
      _categoryId = category.id;
      final page = await _loadCategoryProducts(
        serviceId: serviceId,
        storeId: storeId,
        categoryId: category.id,
        page: 1,
      );
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;

      final latest = state;
      if (latest is! ProductsLoadedState) return;

      emit(
        latest.copyWith(
          selectedCategoryId: category.id,
          selectedCategoryName: category.name,
          products: page.products,
          allProducts: page.products,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  Future<ProductsPage> _loadCategoryProducts({
    required String serviceId,
    required String storeId,
    required int categoryId,
    int page = 1,
  }) async {
    if (kDebugMode) {
      debugPrint(
        '🛒 GET /services/$serviceId/stores/$storeId/categories/$categoryId/products?page=$page',
      );
    }

    final response = await _apiService.getProductsByStoreCategory(
      serviceId,
      storeId,
      categoryId.toString(),
      page: page,
    );
    return ProductsPage.fromResponse(response);
  }

  Future<List<ProductItemModel>> _loadAllProducts(
    String serviceId,
    String storeId,
  ) async {
    final response = await _apiService.getProductsByServiceAndStore(
      serviceId,
      storeId,
    );
    return parseProductList(response);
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
