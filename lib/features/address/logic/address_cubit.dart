import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_handler.dart';
import '../data/models/address_model.dart';
import '../data/models/city_model.dart';
import '../data/models/region_model.dart';
import '../service/address_remote_data_source.dart';
import 'address_state.dart';

class AddressCubit extends Cubit<AddressState> {
  final AddressRemoteDataSource dataSource;

  AddressCubit([AddressRemoteDataSource? dataSource])
      : dataSource = dataSource ?? AddressRemoteDataSource(),
        super(AddressInitialState());

  List<CityModel> cities = [];
  List<RegionModel> regions = [];
  List<AddressModel> savedAddresses = [];

  AddressModel? selectedAddress;

  /// Async requests can finish after the screen (and this cubit) was closed.
  /// Ignore those late results instead of throwing "Cannot emit new states
  /// after calling close".
  @override
  void emit(AddressState state) {
    if (isClosed) return;
    super.emit(state);
  }

  /// Prefer the primary address, then keep a still-valid selection, else the first.
  void _selectPrimaryAddress() {
    if (savedAddresses.isEmpty) {
      selectedAddress = null;
      return;
    }

    final primary = savedAddresses.where((addr) => addr.isDefault).firstOrNull;
    if (primary != null) {
      selectedAddress = primary;
      return;
    }

    final currentId = selectedAddress?.id;
    final stillThere = savedAddresses
        .where((addr) => addr.id != null && addr.id == currentId)
        .firstOrNull;
    selectedAddress = stillThere ?? savedAddresses.first;
  }

  void selectActiveAddress(AddressModel address) {
    selectedAddress = address;
    emit(AddressActiveSelectedState(address));
  }

  void fetchCities() async {
    emit(AddressLoadingState());
    try {
      cities = await dataSource.getCities();
      emit(CitiesLoadedState(cities));
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void fetchRegions(int cityId) async {
    emit(AddressLoadingState());
    try {
      regions = await dataSource.getRegions(cityId);
      emit(RegionsLoadedState(regions));
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void fetchAddresses() async {
    emit(AddressLoadingState());
    try {
      savedAddresses = await dataSource.getAddresses();
      _selectPrimaryAddress();

      emit(AddressesLoadedState(List<AddressModel>.from(savedAddresses)));
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void saveNewAddress(AddressModel model) async {
    emit(AddressLoadingState());
    try {
      await dataSource.addAddress(model);
      savedAddresses.add(model);
      selectedAddress = model;
      emit(AddressSuccessState());
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void updateExistingAddress(AddressModel model) async {
    final addressId = model.id;
    if (addressId == null) {
      emit(AddressErrorState('تعذر تعديل هذا العنوان'));
      return;
    }

    emit(AddressLoadingState());
    try {
      await dataSource.updateAddress(addressId, model);
      final index = savedAddresses.indexWhere((address) => address.id == addressId);
      if (index >= 0) {
        savedAddresses[index] = model;
      }
      if (selectedAddress?.id == addressId) {
        selectedAddress = model;
      }
      emit(AddressSuccessState());
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  /// Marks one saved address as the primary address and clears the previous one.
  Future<void> setPrimaryAddress(AddressModel address) async {
    final addressId = address.id;
    if (addressId == null || address.isDefault) return;

    emit(AddressLoadingState());
    try {
      await dataSource.updateAddress(
        addressId,
        address.copyWith(isDefault: true),
      );

      for (final current in savedAddresses) {
        final currentId = current.id;
        if (currentId == null || currentId == addressId || !current.isDefault) {
          continue;
        }
        await dataSource.updateAddress(
          currentId,
          current.copyWith(isDefault: false),
        );
      }

      savedAddresses = await dataSource.getAddresses();
      selectedAddress = savedAddresses
          .where((item) => item.id == addressId)
          .firstOrNull ??
          address.copyWith(isDefault: true);
      emit(AddressesLoadedState(List<AddressModel>.from(savedAddresses)));
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void deleteAddress(int addressId) async {
    emit(AddressLoadingState());
    try {
      await dataSource.deleteAddress(addressId);
      savedAddresses.removeWhere((address) => address.id == addressId);
      if (selectedAddress?.id == addressId) {
        selectedAddress = null;
      }
      _selectPrimaryAddress();
      emit(AddressesLoadedState(List<AddressModel>.from(savedAddresses)));
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return ApiExceptionHandler.getErrorMessage(error);
    }
    return 'حدث خطأ غير متوقع، حاول مرة أخرى';
  }
}