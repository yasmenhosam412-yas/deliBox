import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../../product/data/models/product_item_model.dart';
import '../repositories/store_screen_repository.dart';
import 'store_screen_state.dart';

class StoreScreenCubit extends Cubit<StoreScreenState> {
  final StoreScreenRepository _repository;

  StoreScreenCubit(this._repository) : super(StoreScreenInitial());

  List<ProductItemModel> _allProducts = [];

  /// الطلب قد ينتهي بعد مغادرة الشاشة (وإغلاق الـ cubit)؛ نتجاهل النتيجة
  /// بدل رمي "Cannot emit new states after calling close".
  @override
  void emit(StoreScreenState state) {
    if (isClosed) return;
    super.emit(state);
  }

  void fetchStoreData(String serviceId, String storeId) async {
    emit(StoreScreenLoading());
    try {
      final storeResponse = await _repository.getStoreDetails(serviceId, storeId);
      _allProducts = await _repository.getProducts(serviceId, storeId);

      List<String> categories = ["الكل"];
      for (var cat in storeResponse.categories) {
        categories.add(cat.name);
      }

      emit(StoreScreenSuccess(
        categories: categories,
        products: _allProducts,
        selectedCategory: "الكل",
      ));
    } catch (e) {
      emit(StoreScreenError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  void filterByCategory(String categoryName) {
    if (state is StoreScreenSuccess) {
      final currentState = state as StoreScreenSuccess;

      List<ProductItemModel> filteredProducts;
      if (categoryName == "الكل") {
        filteredProducts = _allProducts;
      } else {
        filteredProducts = _allProducts.where((product) {
          return true; // عدلها حسب حقل القسم في موديل المنتج لديك إن وجد
        }).toList();
      }

      emit(currentState.copyWith(
        selectedCategory: categoryName,
        products: filteredProducts,
      ));
    }
  }
}