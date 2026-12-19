import '../models/best_seller_model.dart';
import '../models/store_response_model.dart';

abstract class StoreScreenState {}

class StoreScreenInitial extends StoreScreenState {}

class StoreScreenLoading extends StoreScreenState {}

class StoreScreenSuccess extends StoreScreenState {
  final List<StoreCategoryModel> categories;
  final List<BestSellerModel> bestSellers;
  final String? storeImageUrl;

  StoreScreenSuccess({
    required this.categories,
    this.bestSellers = const [],
    this.storeImageUrl,
  });
}

class StoreScreenError extends StoreScreenState {
  final String message;
  StoreScreenError(this.message);
}
