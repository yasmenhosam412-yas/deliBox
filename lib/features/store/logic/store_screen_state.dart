import '../../product/data/models/product_item_model.dart';

abstract class StoreScreenState {}

class StoreScreenInitial extends StoreScreenState {}

class StoreScreenLoading extends StoreScreenState {}

class StoreScreenSuccess extends StoreScreenState {
  final List<String> categories;
  final List<ProductItemModel> products;

  StoreScreenSuccess({
    required this.categories,
    required this.products,
  });
}

class StoreScreenError extends StoreScreenState {
  final String message;
  StoreScreenError(this.message);
}