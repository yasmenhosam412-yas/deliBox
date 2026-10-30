import 'package:flutter_bloc/flutter_bloc.dart';
import '../../product/data/models/product_item_model.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ProductItemModel product;

  int _quantity = 1;
  final Map<String, List<String>> _selectedOptions = {};
  String _notes = '';

  ProductDetailsCubit({required this.product}) : super(ProductDetailsInitial()) {
    _initDefaultOptions();
    _emitUpdatedState();
  }

  void _initDefaultOptions() {
    for (var group in product.options) {
      if (group.values.isNotEmpty) {

        if (group.isRequired && group.values.isNotEmpty) {
          _selectedOptions[group.id] = [group.values.first.id];
        } else {
          _selectedOptions[group.id] = [];
        }
      }
    }
  }

  void incrementQuantity() {
    _quantity++;
    _emitUpdatedState();
  }

  void decrementQuantity() {
    if (_quantity > 1) {
      _quantity--;
      _emitUpdatedState();
    }
  }

  void toggleOption({required String groupId, required String optionId, required bool isMultiple, required double optionPrice}) {
    if (!_selectedOptions.containsKey(groupId)) {
      _selectedOptions[groupId] = [];
    }

    if (isMultiple) {
      if (_selectedOptions[groupId]!.contains(optionId)) {
        _selectedOptions[groupId]!.remove(optionId);
      } else {
        _selectedOptions[groupId]!.add(optionId);
      }
    } else {
      _selectedOptions[groupId] = [optionId];
    }

    _emitUpdatedState();
  }

  void updateNotes(String notes) {
    _notes = notes;
  }

  double calculateTotalPrice() {
    double base = product.discountPrice ?? product.basePrice;
    double optionsTotal = 0.0;

    for (var group in product.options) {
      final selectedIds = _selectedOptions[group.id] ?? [];
      for (var val in group.values) {
        if (selectedIds.contains(val.id)) {
          optionsTotal += val.price;
        }
      }
    }

    return (base + optionsTotal) * _quantity;
  }

  void _emitUpdatedState() {
    emit(ProductDetailsUpdatedState(
      quantity: _quantity,
      totalPrice: calculateTotalPrice(),
      selectedOptions: Map.from(_selectedOptions),
      notes: _notes,
    ));
  }
}