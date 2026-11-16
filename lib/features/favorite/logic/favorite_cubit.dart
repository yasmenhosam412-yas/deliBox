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

  final List<ProductItemModel> _favorites = [];

  List<ProductItemModel> get favorites => List.unmodifiable(_favorites);

  void toggleFavorite(ProductItemModel product) {
    final index = _favorites.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      _favorites.removeAt(index);
      product.isFavorite = false;
    } else {
      _favorites.add(product);
      product.isFavorite = true;
    }

    emit(FavoriteUpdatedState(List.from(_favorites)));
  }

  bool isFavorite(ProductItemModel product) {
    return _favorites.any((item) => item.id == product.id);
  }
}