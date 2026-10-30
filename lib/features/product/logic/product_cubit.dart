import 'package:deli_box/features/product/logic/product_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deli_box/core/network/dio_client.dart';
import '../../../service/api/api_service.dart';

class ProductCubit extends Cubit<ProductState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  ProductCubit() : super(ProductInitial());

  Future<void> fetchProducts({
    required String serviceId,
    required String storeId,
  }) async {
    emit(ProductLoadingState());
    try {
      final products = await _apiService.getProductsByServiceAndStore(
        serviceId,
        storeId,
      );
      emit(ProductsLoadedState(products: products));
    } catch (e) {
      emit(ProductErrorState(message: e.toString()));
    }
  }

  Future<void> fetchProductDetails({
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
      emit(ProductErrorState(message: e.toString()));
    }
  }
}