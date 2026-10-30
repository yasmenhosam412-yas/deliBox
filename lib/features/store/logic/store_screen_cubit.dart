import 'package:flutter_bloc/flutter_bloc.dart';
import '../../product/data/models/product_item_model.dart';
import 'store_screen_state.dart';

class StoreScreenCubit extends Cubit<StoreScreenState> {
  StoreScreenCubit() : super(StoreScreenInitial());

  void fetchStoreData(int serviceId, int storeId) async {
    emit(StoreScreenLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final categories = ["الكل", "وجبات سريعة", "برجر", "بيتزا", "مشروبات"];
      final products = <ProductItemModel>[];

      emit(StoreScreenSuccess(categories: categories, products: products));
    } catch (e) {
      emit(StoreScreenError(e.toString()));
    }
  }

  void filterByCategory(String categoryName) {
  }
}