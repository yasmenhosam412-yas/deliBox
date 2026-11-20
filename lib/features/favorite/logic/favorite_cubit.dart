import 'package:flutter_bloc/flutter_bloc.dart';
import '../../product/data/models/product_item_model.dart';

abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteUpdatedState extends FavoriteState {
  final List<ProductItemModel> favoriteProducts;

  FavoriteUpdatedState(this.favoriteProducts);
}

class FavoriteCubit extends Cubit<FavoriteState> {
  FavoriteCubit() : super(FavoriteInitial());

  // قائمة المفضلة الداخلية
  final List<ProductItemModel> _favorites = [];

  // جلب القائمة الحالية (Unmodifiable لمنع التعديل الخارجي)
  List<ProductItemModel> get favorites => List.unmodifiable(_favorites);

  void toggleFavorite(ProductItemModel product) {
    // البحث عن المنتج باستخدام الـ ID لضمان الدقة
    final index = _favorites.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      // إذا كان موجوداً، نحذفه
      _favorites.removeAt(index);
      product.isFavorite = false; // تحديث حالة المنتج نفسه
    } else {
      // إذا لم يكن موجوداً، نضيفه
      _favorites.add(product);
      product.isFavorite = true; // تحديث حالة المنتج نفسه
    }

    // هــــام: إرسال نسخة جديدة (List.from) لضمان أن BlocBuilder سيعيد بناء الواجهة
    emit(FavoriteUpdatedState(List.from(_favorites)));
  }

  // دالة للتحقق من حالة المنتج (مفيد في الـ UI)
  bool isProductFavorite(String productId) {
    return _favorites.any((item) => item.id == productId);
  }
}