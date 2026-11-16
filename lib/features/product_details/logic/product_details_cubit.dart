import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../service/api/api_service.dart';
import '../../product/data/models/product_item_model.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ApiService _apiService;
  final String serviceId;
  final String storeId;
  final String productId;

  ProductItemModel? _product;
  int _quantity = 1;
  final Map<String, List<String>> _selectedOptions = {};
  String _notes = '';

  ProductDetailsCubit({
    required ApiService apiService,
    required this.serviceId,
    required this.storeId,
    required this.productId,
  })  : _apiService = apiService,
        super(ProductDetailsInitial()) {
    fetchProductDetails();
  }

  Future<void> fetchProductDetails() async {
    emit(ProductDetailsLoadingState());
    try {
      // استدعاء الـ Endpoint التي أرسلتِها تماماً
      final product = await _apiService.getProductDetails(
        serviceId,
        storeId,
        productId,
      );

      _product = product;
      _initDefaultOptions();
      _emitUpdatedState();
    } catch (e) {
      emit(ProductDetailsErrorState(message: e.toString()));
    }
  }

  void _initDefaultOptions() {
    if (_product == null) return;
    for (var group in _product!.options) {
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

  void toggleOption({
    required String groupId,
    required String optionId,
    required bool isMultiple,
  }) {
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
    if (_product == null) return 0.0;
    double base = _product!.discountPrice ?? _product!.basePrice;
    double optionsTotal = 0.0;

    for (var group in _product!.options) {
      final selectedIds = _selectedOptions[group.id] ?? [];
      for (var val in group.values) {
        if (selectedIds.contains(val.id)) {
          optionsTotal += val.price;
        }
      }
    }

    return (base + optionsTotal) * _quantity;
  }

  Map<String, dynamic> getCartPayload() {
    return {
      'product_id': int.tryParse(productId) ?? productId,
      'quantity': _quantity,
      'notes': _notes,
      'options_json': _selectedOptions.entries
          .where((entry) => entry.value.isNotEmpty)
          .map((entry) => {
        'option_id': int.tryParse(entry.key) ?? entry.key,
        'values': entry.value.map((v) => int.tryParse(v) ?? v).toList(),
      })
          .toList(),
    };
  }
  void _emitUpdatedState() {
    if (_product == null) return;
    emit(ProductDetailsUpdatedState(
      product: _product!,
      quantity: _quantity,
      totalPrice: calculateTotalPrice(),
      selectedOptions: Map.from(_selectedOptions),
      notes: _notes,
    ));
  }
}