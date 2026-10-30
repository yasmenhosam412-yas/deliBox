import '../data/models/product_item_model.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoadingState extends ProductState {}

class ProductsLoadedState extends ProductState {
  final List<ProductItemModel> products;
  ProductsLoadedState({required this.products});
}

class ProductDetailsLoadedState extends ProductState {
  final ProductItemModel product;
  ProductDetailsLoadedState({required this.product});
}

class ProductErrorState extends ProductState {
  final String message;
  ProductErrorState({required this.message});
}