import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../product/data/models/product_item_model.dart';

abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteUpdatedState extends FavoriteState {
  final List<ProductItemModel> favoriteProducts;

  FavoriteUpdatedState(this.favoriteProducts);
}

/// App-wide favorites, persisted in SharedPreferences.
class FavoriteCubit extends Cubit<FavoriteState> {
  FavoriteCubit() : super(FavoriteInitial()) {
    loadFavorites();
  }

  static const String _prefsKey = 'favorite_products';

  final List<ProductItemModel> _favorites = [];
  bool _loaded = false;

  List<ProductItemModel> get favorites => List.unmodifiable(_favorites);

  bool get isEmpty => _favorites.isEmpty;

  int get count => _favorites.length;

  bool get isLoaded => _loaded;

  bool isProductFavorite(String productId) {
    return _favorites.any((item) => item.id == productId);
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      _favorites.clear();

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map) continue;
            final product = ProductItemModel.fromJson(
              Map<String, dynamic>.from(item),
            );
            product.isFavorite = true;
            _favorites.add(product);
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ Failed to load favorites: $e');
      _favorites.clear();
    }

    _loaded = true;
    if (!isClosed) {
      emit(FavoriteUpdatedState(List<ProductItemModel>.from(_favorites)));
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = _favorites.map((p) => p.toFavoriteJson()).toList();
      await prefs.setString(_prefsKey, jsonEncode(payload));
    } catch (e) {
      if (kDebugMode) print('❌ Failed to save favorites: $e');
    }
  }

  Future<void> toggleFavorite(
    ProductItemModel product, {
    String? serviceId,
    String? storeId,
  }) async {
    final index = _favorites.indexWhere((item) => item.id == product.id);

    if (index >= 0) {
      _favorites.removeAt(index);
      product.isFavorite = false;
    } else {
      product.isFavorite = true;
      // Persist a snapshot so image/price survive after leaving the product list.
      _favorites.add(
        product.copyForFavorite(serviceId: serviceId, storeId: storeId),
      );
    }

    emit(FavoriteUpdatedState(List<ProductItemModel>.from(_favorites)));
    await _persist();
  }

  Future<void> removeById(String productId) async {
    final removed = _favorites.any((item) => item.id == productId);
    if (!removed) return;

    _favorites.removeWhere((item) => item.id == productId);
    emit(FavoriteUpdatedState(List<ProductItemModel>.from(_favorites)));
    await _persist();
  }

  Future<void> clear() async {
    if (_favorites.isEmpty) return;
    for (final product in _favorites) {
      product.isFavorite = false;
    }
    _favorites.clear();
    emit(FavoriteUpdatedState(const []));
    await _persist();
  }
}
