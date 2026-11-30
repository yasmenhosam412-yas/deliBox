import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../../../service/api/api_service.dart';
import '../../product/data/models/option_value_item_model.dart';
import '../../product/data/models/product_item_model.dart';
import '../../product/data/models/product_option_group_model.dart';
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
  bool _showOptionErrors = false;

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
      _selectedOptions.clear();
      _showOptionErrors = false;
      for (final group in product.options) {
        _selectedOptions[group.id] = _defaultSelection(group);
      }
      _emitUpdatedState();
    } catch (e) {
      emit(
        ProductDetailsErrorState(message: ApiExceptionHandler.getErrorMessage(e)),
      );
    }
  }

  /// First available values, up to the required minimum. Optional groups stay empty.
  List<String> _defaultSelection(ProductOptionGroup group) {
    final needed = group.effectiveMin;
    if (needed <= 0) return [];
    final chosen = <String>[];
    for (final value in group.values) {
      if (!value.isAvailable) continue;
      chosen.add(value.id);
      if (chosen.length >= needed) break;
    }
    return chosen;
  }

  /// يبحث عن قيمة خيار داخل مجموعة معينة بالـ id
  OptionValueItem? _findValue(ProductOptionGroup group, String valueId) {
    for (final value in group.values) {
      if (value.id == valueId) return value;
    }
    return null;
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
  }) {
    final group = _groupById(groupId);
    final value = group == null ? null : _findValue(group, optionId);
    // لا نسمح باختيار قيمة غير متاحة أو غير موجودة في المنتج
    if (group == null || value == null || !value.isAvailable) return;

    final current = List<String>.from(_selectedOptions[groupId] ?? const []);
    final alreadySelected = current.contains(optionId);

    if (group.effectiveMax <= 1) {
      if (alreadySelected) {
        // Optional single choice can be cleared. A required one stays selected.
        if (group.effectiveMin == 0) {
          _selectedOptions[groupId] = [];
        }
      } else {
        _selectedOptions[groupId] = [optionId];
      }
    } else if (alreadySelected) {
      current.remove(optionId);
      _selectedOptions[groupId] = current;
    } else if (current.length < group.effectiveMax) {
      current.add(optionId);
      _selectedOptions[groupId] = current;
    }

    _emitUpdatedState();
  }

  /// Required groups that still need a selection. Empty when the cart can accept the product.
  List<ProductOptionGroup> missingRequiredGroups() {
    final product = _product;
    if (product == null) return const [];
    return product.options.where((group) {
      return _selectedCount(group) < group.effectiveMin;
    }).toList();
  }

  void revealOptionErrors() {
    _showOptionErrors = true;
    _emitUpdatedState();
  }

  ProductOptionGroup? _groupById(String groupId) {
    for (final group in _product?.options ?? const <ProductOptionGroup>[]) {
      if (group.id == groupId) return group;
    }
    return null;
  }

  int _selectedCount(ProductOptionGroup group) {
    final selectedIds = _selectedOptions[group.id] ?? const <String>[];
    var count = 0;
    for (final id in selectedIds) {
      final value = _findValue(group, id);
      if (value != null && value.isAvailable) count++;
    }
    return count;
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
    final optionsJson = <Map<String, dynamic>>[];

    // نرسل فقط القيم الموجودة في المنتج والمتاحة حالياً
    for (final group in _product?.options ?? const <ProductOptionGroup>[]) {
      final selectedIds = (_selectedOptions[group.id] ?? const <String>[])
          .where((id) {
            final value = _findValue(group, id);
            return value != null && value.isAvailable;
          })
          .toList();
      if (selectedIds.isEmpty) continue;

      final selectedValues = selectedIds
          .map((id) => _findValue(group, id))
          .whereType<OptionValueItem>()
          .toList();
      final valueIds = selectedValues
          .map((value) => int.tryParse(value.id) ?? value.id)
          .toList();
      optionsJson.add({
        'option_id': int.tryParse(group.id) ?? group.id,
        'name': group.title,
        'values': valueIds,
        'price_modifier': selectedValues.fold<double>(
          0,
          (sum, value) => sum + value.price,
        ),
        'selected': [
          for (final value in selectedValues)
            {
              'id': int.tryParse(value.id) ?? value.id,
              'name': value.name,
              'price_modifier': value.price,
            },
        ],
      });
    }

    return {
      'product_id': int.tryParse(productId) ?? productId,
      'quantity': _quantity,
      'notes': _notes,
      'options_json': optionsJson,
    };
  }
  void _emitUpdatedState() {
    if (_product == null) return;
    emit(ProductDetailsUpdatedState(
      product: _product!,
      quantity: _quantity,
      totalPrice: calculateTotalPrice(),
      selectedOptions: _selectedOptions.map(
        (key, value) => MapEntry(key, List<String>.from(value)),
      ),
      notes: _notes,
      showOptionErrors: _showOptionErrors,
    ));
  }
}