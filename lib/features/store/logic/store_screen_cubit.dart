import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../models/best_seller_model.dart';
import '../models/store_response_model.dart';
import '../repositories/store_screen_repository.dart';
import 'store_screen_state.dart';

class StoreScreenCubit extends Cubit<StoreScreenState> {
  final StoreScreenRepository _repository;

  StoreScreenCubit(this._repository) : super(StoreScreenInitial());

  @override
  void emit(StoreScreenState state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> fetchStoreData(String serviceId, String storeId) async {
    emit(StoreScreenLoading());
    try {
      final bestSellersFuture = _repository
          .getBestSalesProducts(serviceId, storeId)
          .catchError((Object e) {
        if (kDebugMode) debugPrint('⚠️ best-sales failed: $e');
        return <BestSellerModel>[];
      });

      final storeResponse =
          await _repository.getStoreDetails(serviceId, storeId);
      final bestSellers = await bestSellersFuture;

      final categories = List<StoreCategoryModel>.from(storeResponse.categories)
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      emit(
        StoreScreenSuccess(
          categories: categories,
          bestSellers: bestSellers,
          storeImageUrl: storeResponse.imageUrl,
        ),
      );
    } catch (e) {
      emit(StoreScreenError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }
}
