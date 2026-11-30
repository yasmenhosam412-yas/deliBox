import '../data/models/sub_category_model.dart';

abstract class SubCategoryState {}

class SubCategoryInitial extends SubCategoryState {}

class SubCategoryLoading extends SubCategoryState {}

class SubCategorySuccess extends SubCategoryState {
  final List<StoreItemModel> stores;
  final bool hasMore;
  final bool isLoadingMore;

  SubCategorySuccess(
    this.stores, {
    this.hasMore = false,
    this.isLoadingMore = false,
  });
}

class SubCategoryError extends SubCategoryState {
  final String message;
  SubCategoryError(this.message);
}