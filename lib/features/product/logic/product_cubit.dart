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

  String? _serviceId;
  String? _storeId;
  int? _categoryId; // لتتبع القسم الحالي عند التمرير
  String? _categoryName;
  List<StoreCategoryModel> _categories = [];

  // متغيرات الترقيم (Pagination)
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoadingMore = false;
  String _searchQuery = '';

  Future<void> fetchProducts({
    required String serviceId,
    required String storeId,
  }) async {
    _serviceId = serviceId;
    _storeId = storeId;
    _categoryId = null; // إعادة تعيين القسم
    emit(ProductLoadingState());
    try {
      List<StoreCategoryModel> categories = const [];
      try {
        final store = await _apiService.getStoresCategory(serviceId, storeId);
        categories = List<StoreCategoryModel>.from(store.categories)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      } catch (_) {}

      _categories = categories;

      if (categories.isEmpty) {
        final products = await _loadAllProducts(serviceId, storeId);
        emit(ProductsLoadedState(
          allProducts: List.unmodifiable(products),
          products: products,
          categories: const [],
          selectedCategoryId: null,
          selectedCategoryName: null,
        ));
        return;
      }

      emit(ProductsLoadedState(
        allProducts: const [],
        products: const [],
        categories: List.unmodifiable(_categories),
        selectedCategoryId: null,
        selectedCategoryName: null,
      ));
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  Future<void> fetchProductsByCategory({
    required String serviceId,
    required String storeId,
    required int categoryId,
    String? categoryName,
  }) async {
    _serviceId = serviceId;
    _storeId = storeId;
    _categoryId = categoryId;
    _categoryName = categoryName;
    _searchQuery = '';
    _currentPage = 1;
    _lastPage = 1;

    emit(ProductLoadingState());
    try {
      final page = await _apiService.getProductsByStoreCategory(
        serviceId,
        storeId,
        categoryId.toString(),
        page: 1,
      );
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;

      emit(ProductsLoadedState(
        allProducts: List.unmodifiable(page.products),
        products: page.products,
        categories: _categories,
        selectedCategoryId: categoryId,
        selectedCategoryName: categoryName,
        hasMore: page.hasMore,
      ));
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// دالة تحميل المزيد من المنتجات (Pagination)
  Future<void> loadMore() async {
    final serviceId = _serviceId;
    final storeId = _storeId;
    final categoryId = _categoryId;

    if (_searchQuery.isNotEmpty ||
        _isLoadingMore ||
        _currentPage >= _lastPage ||
        serviceId == null ||
        storeId == null ||
        categoryId == null) {
      return;
    }

    final currentState = state;
    if (currentState is! ProductsLoadedState) return;

    _isLoadingMore = true;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = _currentPage + 1;
      final page = await _apiService.getProductsByStoreCategory(
        serviceId,
        storeId,
        categoryId.toString(),
        page: nextPage,
      );
      _currentPage = page.currentPage < nextPage ? nextPage : page.currentPage;
      if (page.lastPage > _lastPage) _lastPage = page.lastPage;

      final seen = currentState.products.map((item) => item.id).toSet();
      final extra =
          page.products.where((item) => seen.add(item.id)).toList();
      final mergedProducts = [
        ...currentState.products,
        ...extra,
      ];
      final hasMore = extra.isNotEmpty && _currentPage < _lastPage;

      emit(currentState.copyWith(
        products: mergedProducts,
        allProducts: List.unmodifiable(mergedProducts),
        hasMore: hasMore,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> searchProducts({
    required String query,
    int page = 1,
    int perPage = 15,
  }) async {
    final serviceId = _serviceId;
    final storeId = _storeId;

    if (serviceId == null || storeId == null) return;

    _searchQuery = query.trim();
    if (_searchQuery.isEmpty) {
      final categoryId = _categoryId;
      if (categoryId != null) {
        await fetchProductsByCategory(
          serviceId: serviceId,
          storeId: storeId,
          categoryId: categoryId,
          categoryName: _categoryName,
        );
        return;
      }
      await _showAllProducts(serviceId, storeId);
      return;
    }

    emit(ProductLoadingState());

    try {
      final response = await _apiService.searchProducts(
        serviceId,
        storeId,
        query: query,
        page: page,
        perPage: perPage,
      );

      final products = response.products;

      emit(
        ProductsLoadedState(
          allProducts: List.unmodifiable(products),
          products: products,
          categories: _categories,
          selectedCategoryId: null,
          selectedCategoryName: "نتائج البحث عن: $query",
        ),
      );
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  Future<void> selectCategory(StoreCategoryModel category) async {
    if (_serviceId == null || _storeId == null) return;

    await fetchProductsByCategory(
      serviceId: _serviceId!,
      storeId: _storeId!,
      categoryId: category.id,
      categoryName: category.name,
    );
  }

  Future<void> _showAllProducts(String serviceId, String storeId) async {
    emit(ProductLoadingState());
    try {
      final products = await _loadAllProducts(serviceId, storeId);
      emit(ProductsLoadedState(
        allProducts: List.unmodifiable(products),
        products: products,
        categories: List.unmodifiable(_categories),
        selectedCategoryId: null,
        selectedCategoryName: null,
      ));
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  Future<List<ProductItemModel>> _loadAllProducts(String serviceId, String storeId) async {
    final response = await _apiService.getProductsByServiceAndStore(
      serviceId,
      storeId,
    );
    return response.products;
  }
}