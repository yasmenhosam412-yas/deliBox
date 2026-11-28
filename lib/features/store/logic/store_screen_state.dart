import '../models/store_response_model.dart';

abstract class StoreScreenState {}

class StoreScreenInitial extends StoreScreenState {}

class StoreScreenLoading extends StoreScreenState {}

class StoreScreenSuccess extends StoreScreenState {
  final List<StoreCategoryModel> categories;
  final String? storeImageUrl;

  StoreScreenSuccess({
    required this.categories,
    this.storeImageUrl,
  });
}

class StoreScreenError extends StoreScreenState {
  final String message;
  StoreScreenError(this.message);
}
