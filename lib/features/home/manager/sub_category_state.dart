import '../data/models/sub_category_model.dart';

abstract class SubCategoryState {}

class SubCategoryInitial extends SubCategoryState {}

class SubCategoryLoading extends SubCategoryState {}

class SubCategorySuccess extends SubCategoryState {
  final List<StoreItemModel> stores;
  SubCategorySuccess(this.stores);
}

class SubCategoryError extends SubCategoryState {
  final String message;
  SubCategoryError(this.message);
}