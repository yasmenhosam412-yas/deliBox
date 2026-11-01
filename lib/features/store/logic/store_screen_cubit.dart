import 'package:flutter_bloc/flutter_bloc.dart';
import '../../product/data/models/product_item_model.dart';
import '../repositories/store_screen_repository.dart';
import 'store_screen_state.dart';

class StoreScreenCubit extends Cubit<StoreScreenState> {
  final StoreScreenRepository _repository;

  StoreScreenCubit(this._repository) : super(StoreScreenInitial());

  void fetchStoreData(String serviceId, String storeId) async {
    emit(StoreScreenLoading());
    try {
      // 1. جلب تفاصيل المتجر والأقسام الحقيقية باستخدام الدالة الجديدة
      final storeResponse = await _repository.getStoreDetails(serviceId, storeId);

      // 2. جلب المنتجات الخاصة بالمتجر
      final products = await _repository.getProducts(serviceId, storeId);

      // 3. استخراج أسماء الأقسام الحقيقية من الـ Response مع إضافة "الكل" في البداية
      List<String> categories = ["الكل"];
      for (var cat in storeResponse.data.categories) {
        categories.add(cat.name);
      }

      // 4. إرسال البيانات بنجاح للشاشة
      emit(StoreScreenSuccess(categories: categories, products: products));

    } catch (e) {
      emit(StoreScreenError(e.toString()));
    }
  }

  void filterByCategory(String categoryName) {
    // منطق تصفية المنتجات حسب القسم عند الضغط عليه
  }
}