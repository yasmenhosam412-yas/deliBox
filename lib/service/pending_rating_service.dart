import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/routes/app_navigator.dart';
import '../core/routes/routes.dart';

/// Remembers a delivered store order that still needs a rating.
class PendingRating {
  final int orderId;
  final String? storeName;
  final int? storeId;

  const PendingRating({required this.orderId, this.storeName, this.storeId});

  Map<String, dynamic> toJson() => {
        'order_id': orderId,
        if (storeName != null && storeName!.isNotEmpty) 'store_name': storeName,
        if (storeId != null) 'store_id': storeId,
      };

  factory PendingRating.fromJson(Map<String, dynamic> json) {
    final id = json['order_id'] ?? json['orderId'];
    final storeRaw = json['store_id'] ?? json['storeId'];
    return PendingRating(
      orderId: id is num ? id.toInt() : int.parse(id.toString()),
      storeName: (json['store_name'] ?? json['storeName'])?.toString(),
      storeId: storeRaw is num
          ? storeRaw.toInt()
          : int.tryParse(storeRaw?.toString() ?? ''),
    );
  }
}

class PendingRatingService {
  PendingRatingService._() {
    ensureLoaded();
  }
  static final PendingRatingService instance = PendingRatingService._();

  static const _pendingKey = 'pending_store_rating';
  static const _ratedKey = 'rated_order_ids';
  static const _ratedStoresKey = 'rated_store_ids';

  /// Store ids the user already rated. The same place cannot be rated again.
  final ratedStores = ValueNotifier<Set<int>>(<int>{});
  bool _storesLoaded = false;

  /// Prevents stacking multiple rate screens for the same order in one session.
  int? _openedForOrderId;
  bool _opening = false;

  Future<PendingRating?> getPending() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pendingKey);
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final pending = PendingRating.fromJson(Map<String, dynamic>.from(map));
      if (await isStoreRated(pending.storeId) || await isRated(pending.orderId)) {
        await clearPending();
        return null;
      }
      return pending;
    } catch (e) {
      if (kDebugMode) print('❌ pending rating read: $e');
      return null;
    }
  }

  /// Queue a delivered place order for rating (ignored if this place was rated).
  Future<void> queueDeliveredOrder({
    required int orderId,
    String? storeName,
    int? storeId,
  }) async {
    if (orderId <= 0) return;
    if (await isStoreRated(storeId) || await isRated(orderId)) return;

    final prefs = await SharedPreferences.getInstance();
    final pending = PendingRating(
      orderId: orderId,
      storeName: storeName,
      storeId: storeId,
    );
    await prefs.setString(_pendingKey, jsonEncode(pending.toJson()));
    if (kDebugMode) {
      print('⭐ queued rating for order #$orderId (${storeName ?? 'store'})');
    }
  }

  /// Queue + open the rate screen as soon as an order is delivered.
  Future<void> openRatingForDeliveredOrder({
    required int orderId,
    String? storeName,
    int? storeId,
  }) async {
    if (orderId <= 0) return;
    if (await isStoreRated(storeId) || await isRated(orderId)) return;

    await queueDeliveredOrder(
      orderId: orderId,
      storeName: storeName,
      storeId: storeId,
    );

    if (_opening || _openedForOrderId == orderId) return;
    final nav = AppNavigator.state;
    if (nav == null) return;

    _opening = true;
    _openedForOrderId = orderId;
    try {
      await nav.pushNamed(
        Routes.rate,
        arguments: {
          'orderId': orderId,
          if (storeName != null && storeName.isNotEmpty) 'storeName': storeName,
          if (storeId != null) 'storeId': storeId,
        },
      );
    } catch (e) {
      if (kDebugMode) print('❌ open rating screen: $e');
      _openedForOrderId = null;
    } finally {
      _opening = false;
    }
  }

  Future<void> clearPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }

  Future<bool> isRated(int orderId) async {
    final prefs = await SharedPreferences.getInstance();
    final rated = prefs.getStringList(_ratedKey) ?? const [];
    return rated.contains(orderId.toString());
  }

  Future<void> markRated(int orderId, {int? storeId}) async {
    final prefs = await SharedPreferences.getInstance();
    final rated = List<String>.from(prefs.getStringList(_ratedKey) ?? const []);
    final id = orderId.toString();
    if (!rated.contains(id)) {
      rated.add(id);
      if (rated.length > 100) {
        rated.removeRange(0, rated.length - 100);
      }
      await prefs.setStringList(_ratedKey, rated);
    }
    await markStoreRated(storeId);
    final pending = await getPending();
    if (pending?.orderId == orderId) {
      await prefs.remove(_pendingKey);
    }
    if (_openedForOrderId == orderId) {
      _openedForOrderId = null;
    }
  }

  Future<void> ensureLoaded() async {
    if (_storesLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_ratedStoresKey) ?? const <String>[];
    ratedStores.value = stored.map(int.tryParse).whereType<int>().toSet();
    _storesLoaded = true;
  }

  Future<bool> isStoreRated(int? storeId) async {
    if (storeId == null || storeId <= 0) return false;
    await ensureLoaded();
    return ratedStores.value.contains(storeId);
  }

  Future<void> markStoreRated(int? storeId) async {
    if (storeId == null || storeId <= 0) return;
    await ensureLoaded();
    if (ratedStores.value.contains(storeId)) return;
    final next = {...ratedStores.value, storeId};
    ratedStores.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _ratedStoresKey,
      next.map((id) => id.toString()).toList(),
    );
  }
}
