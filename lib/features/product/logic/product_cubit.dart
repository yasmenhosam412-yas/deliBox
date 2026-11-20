import 'package:delibox/features/product/logic/product_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delibox/core/network/dio_client.dart';
import 'package:delibox/core/network/api_handler.dart';
import '../../../service/api/api_service.dart';
import '../data/models/product_item_model.dart';

class ProductCubit extends Cubit<ProductState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  ProductCubit() : super(ProductInitial());

  Future<void> fetchProducts({
    required String serviceId,
    required String storeId,
  }) async {
    emit(ProductLoadingState());
    try {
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

      final List<ProductItemModel> products = (productsData)
          .map((json) => ProductItemModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      emit(ProductsLoadedState(products: products));
    } catch (e) {
      emit(ProductErrorState(message: ApiExceptionHandler.getErrorMessage(e)));
    }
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