import '../../product/data/models/product_item_model.dart';

abstract class ProductDetailsState {}

class ProductDetailsInitial extends ProductDetailsState {}

class ProductDetailsLoadingState extends ProductDetailsState {}

class ProductDetailsErrorState extends ProductDetailsState {
  final String message;
  ProductDetailsErrorState({required this.message});
}

class ProductDetailsUpdatedState extends ProductDetailsState {
  final ProductItemModel product;
  final int quantity;
  final double totalPrice;
  final Map<String, List<String>> selectedOptions;
  final String notes;
  final bool showOptionErrors;

  ProductDetailsUpdatedState({
    required this.product,
    required this.quantity,
    required this.totalPrice,
    required this.selectedOptions,
    required this.notes,
    this.showOptionErrors = false,
  });
}