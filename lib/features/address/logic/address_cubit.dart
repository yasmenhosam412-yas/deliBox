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

      if (selectedAddress == null && savedAddresses.isNotEmpty) {
        selectedAddress = savedAddresses.firstWhere(
              (addr) => addr.isDefault,
          orElse: () => savedAddresses.first,
        );
      }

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
      emit(AddressSuccessState());
    } catch (e) {
      emit(AddressErrorState(_errorMessage(e)));
    }
  }

  void deleteAddress(int addressId) async {
    emit(AddressLoadingState());
    try {
      await dataSource.deleteAddress(addressId);
      savedAddresses.removeWhere((address) => address.id == addressId);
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