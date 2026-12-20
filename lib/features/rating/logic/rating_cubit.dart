import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../../../core/network/dio_client.dart';
import '../../../features/home/data/repositories/home_repository.dart';
import '../../../features/home/data/repositories/sub_category_repository.dart';
import '../../../features/orders/models/order_model.dart';
import '../../../features/orders/repositories/orders_repository.dart';
import '../../../service/api/api_service.dart';
import '../../../service/pending_rating_service.dart';
import 'rating_state.dart';

class RatingCubit extends Cubit<RatingState> {
  RatingCubit({
    required this.orderId,
    this.storeName,
    this.storeId,
    this.order,
    ApiService? apiService,
  })  : _api = apiService ?? ApiService(DioClient().dio),
        super(RatingInitial()) {
    resolvedPlaceName = _namedPlace();
    _preparePlace();
  }

  final int orderId;
  final String? storeName;
  final int? storeId;
  final ApiService _api;

  final OrderModel? order;
  String? resolvedPlaceName;
  bool orderLoading = false;

  int selectedStars = 0;
  final commentController = TextEditingController();

  String? _namedPlace() {
    final store = order?.storeName?.trim();
    if (store != null && store.isNotEmpty) return store;
    final passed = storeName?.trim();
    if (passed != null && passed.isNotEmpty) return passed;
    return null;
  }

  String get placeName => resolvedPlaceName ?? 'المكان';

  int? get placeId => order?.storeId ?? storeId;

  Future<void> _preparePlace() async {
    if (order?.isCustomOrder == true) {
      if (!isClosed) emit(RatingAlreadyDone());
      return;
    }
    if (order == null && orderId > 0) {
      try {
        final loaded = await OrdersRepository(_api).getOrder(orderId);
        if (loaded?.isCustomOrder == true) {
          if (!isClosed) emit(RatingAlreadyDone());
          return;
        }
      } catch (_) {
        // Rating stays available if the order lookup fails.
      }
    }
    if (await PendingRatingService.instance.isStoreRated(placeId)) {
      if (!isClosed) emit(RatingAlreadyDone());
      return;
    }
    if (resolvedPlaceName == null) await loadPlace();
  }

  /// The place is the store the order was placed at (`store_id`), not the address.
  Future<void> loadPlace() async {
    final storeId = order?.storeId ?? this.storeId;
    if (storeId == null || storeId <= 0) return;
    if (await PendingRatingService.instance.isStoreRated(storeId)) {
      if (!isClosed) emit(RatingAlreadyDone());
      return;
    }
    orderLoading = true;
    if (!isClosed) emit(RatingOrderLoaded());
    try {
      final services = await HomeRepository(_api).getServices();
      for (final service in services) {
        if (resolvedPlaceName != null) break;
        final page = await SubCategoryRepository(_api)
            .getStoresByService(service.id);
        for (final store in page.stores) {
          final name = store.name.trim();
          if (store.id == storeId && name.isNotEmpty) {
            resolvedPlaceName = name;
            break;
          }
        }
      }
    } catch (_) {
      // Keep the fallback label if the store list cannot be loaded.
    } finally {
      orderLoading = false;
      if (!isClosed && state is! RatingAlreadyDone) emit(RatingOrderLoaded());
    }
  }

  void updateStars(int stars) {
    selectedStars = stars;
    emit(RatingStarsChanged());
  }

  Future<void> submitRating() async {
    if (selectedStars == 0) {
      emit(RatingError('برجاء اختيار عدد النجوم لتقييم المكان أولاً'));
      return;
    }
    if (orderId <= 0) {
      emit(RatingError('رقم الطلب غير صالح للتقييم'));
      return;
    }
    if (order?.isCustomOrder == true) {
      emit(RatingAlreadyDone());
      return;
    }

    emit(RatingLoading());
    try {
      final body = <String, dynamic>{
        'rating_stars': selectedStars,
        if (commentController.text.trim().isNotEmpty)
          'comment': commentController.text.trim(),
      };

      await _api.rateStore(orderId, body);
      await PendingRatingService.instance.markRated(
        orderId,
        storeId: placeId,
      );
      if (!isClosed) emit(RatingSuccess());
    } catch (e) {
      if (isClosed) return;
      if (_alreadyRated(e)) {
        await PendingRatingService.instance.markRated(
          orderId,
          storeId: placeId,
        );
        if (!isClosed) emit(RatingAlreadyDone());
        return;
      }
      emit(RatingError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// 409: المتجر اتقيّم لهذا الطلب من قبل.
  bool _alreadyRated(Object error) {
    return error is DioException && error.response?.statusCode == 409;
  }

  @override
  Future<void> close() {
    commentController.dispose();
    return super.close();
  }
}
