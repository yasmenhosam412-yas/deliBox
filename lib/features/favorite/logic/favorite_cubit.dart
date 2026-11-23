import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../product/data/models/product_item_model.dart';

abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteUpdatedState extends FavoriteState {
  final List<ProductItemModel> favoriteProducts;

  FavoriteUpdatedState(this.favoriteProducts);
}

class FavoriteCubit extends Cubit<FavoriteState> {
  static const String _storageKey = 'user_favorites_prefs';
  final List<ProductItemModel> _favorites = [];

  FavoriteCubit() : super(FavoriteInitial()) {
    _loadFromPrefs();
  }

  List<ProductItemModel> get favorites => List.unmodifiable(_favorites);

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _favorites.clear();
      _favorites.addAll(
          decoded.map((item) => ProductItemModel.fromJson(item)).toList());
      emit(FavoriteUpdatedState(List.from(_favorites)));
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
        _favorites.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void toggleFavorite(ProductItemModel product) {
    final index = _favorites.indexWhere((item) => item.id == product.id);
    if (index >= 0) {
      _favorites.removeAt(index);
      product.isFavorite = false;
    } else {
      _favorites.add(product);
      product.isFavorite = true;
    }
    _saveToPrefs();
    emit(FavoriteUpdatedState(List.from(_favorites)));
  }

  bool isProductFavorite(String productId) {
    return _favorites.any((item) => item.id == productId);
  }
}