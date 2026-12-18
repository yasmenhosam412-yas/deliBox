import 'package:delibox/core/network/api_handler.dart';
import 'package:delibox/core/network/dio_client.dart';
import 'package:delibox/features/product/logic/product_state.dart';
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
  int? _categoryId; // لتتبع القسم الحالي عند التمرير
  String? _categoryName;
  List<StoreCategoryModel> _categories = [];

  // متغيرات الترقيم (Pagination)
  int _currentPage = 1;
  int _lastPage = 1;
  bool _isLoadingMore = false;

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
    _currentPage = 1; // إعادة التعيين للصفحة الأولى

    emit(ProductLoadingState());
    try {
      final response = await _apiService.getProductsByStoreCategory(
        serviceId,
        storeId,
        categoryId.toString(),
        page: 1,
      );

      final products = parseProductList(response);

      // استخراج معلومات الصفحات من الرد إذا كان يدعم pagination
      if (response is Map<String, dynamic> && response.containsKey('meta')) {
        _lastPage = response['meta']['last_page'] ?? 1;
      }

      emit(ProductsLoadedState(
        allProducts: List.unmodifiable(products),
        products: products,
        categories: _categories,
        selectedCategoryId: categoryId,
        selectedCategoryName: categoryName,
        hasMore: _currentPage < _lastPage,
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

    if (_isLoadingMore || _currentPage >= _lastPage || serviceId == null || storeId == null || categoryId == null) {
      return;
    }

    final currentState = state;
    if (currentState is! ProductsLoadedState) return;

    _isLoadingMore = true;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = _currentPage + 1;
      final response = await _apiService.getProductsByStoreCategory(
        serviceId,
        storeId,
        categoryId.toString(),
        page: nextPage,
      );

      final newProducts = parseProductList(response);
      _currentPage = nextPage;

      final mergedProducts = List<ProductItemModel>.from(currentState.products)..addAll(newProducts);

      emit(currentState.copyWith(
        products: mergedProducts,
        allProducts: List.unmodifiable(mergedProducts),
        hasMore: _currentPage < _lastPage,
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

    if (query.trim().isEmpty) {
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

      final products = parseProductList(response);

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
    final response = await _apiService.getProductsByServiceAndStore(serviceId, storeId);
    return parseProductList(response);
  }
}