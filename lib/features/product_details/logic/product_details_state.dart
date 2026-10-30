abstract class ProductDetailsState {}

class ProductDetailsInitial extends ProductDetailsState {}

class ProductDetailsUpdatedState extends ProductDetailsState {
  final int quantity;
  final double totalPrice;
  final Map<String, List<String>> selectedOptions;
  final String notes;

  ProductDetailsUpdatedState({
    required this.quantity,
    required this.totalPrice,
    required this.selectedOptions,
    required this.notes,
  });
}