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
  int _revision = 0;

  List<ProductItemModel> get favorites => List.unmodifiable(_favorites);

  bool get isEmpty => _favorites.isEmpty;

  int get count => _favorites.length;

  bool get isLoaded => _loaded;

  bool isProductFavorite(String productId) {
    final id = productId.trim();
    return _favorites.any((item) => item.id.trim() == id);
  }

  Future<void> loadFavorites() async {
    final revision = _revision;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (revision != _revision || isClosed) return;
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
            if (product.id.trim().isEmpty) continue;
            product.isFavorite = true;
            _favorites.add(product);
          }
        }
      }
    } catch (e) {
      if (revision != _revision || isClosed) return;
      if (kDebugMode) print('❌ Failed to load favorites: $e');
      _favorites.clear();
    }

    if (revision != _revision || isClosed) return;
    _loaded = true;
    emit(FavoriteUpdatedState(List<ProductItemModel>.from(_favorites)));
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
    _revision++;
    final id = product.id.trim();
    if (id.isEmpty) return;

    final index = _favorites.indexWhere((item) => item.id.trim() == id);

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
    _revision++;
    final id = productId.trim();
    final removed = _favorites.any((item) => item.id.trim() == id);
    if (!removed) return;

    _favorites.removeWhere((item) => item.id.trim() == id);
    emit(FavoriteUpdatedState(List<ProductItemModel>.from(_favorites)));
    await _persist();
  }

  Future<void> clear() async {
    _revision++;
    if (_favorites.isEmpty) return;
    for (final product in _favorites) {
      product.isFavorite = false;
    }
    _favorites.clear();
    emit(FavoriteUpdatedState(const []));
    await _persist();
  }
}
