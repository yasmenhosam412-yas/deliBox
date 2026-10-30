import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/adress_model.dart';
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

  void fetchCities() async {
    emit(AddressLoadingState());
    try {
      cities = await dataSource.getCities();
      emit(CitiesLoadedState(cities));
    } catch (e) {
      emit(AddressErrorState(e.toString()));
    }
  }

  void fetchRegions(int cityId) async {
    emit(AddressLoadingState());
    try {
      regions = await dataSource.getRegions(cityId);
      emit(RegionsLoadedState(regions));
    } catch (e) {
      emit(AddressErrorState(e.toString()));
    }
  }

  void saveNewAddress(AddressModel model) async {
    emit(AddressLoadingState());
    try {
      await dataSource.addAddress(model);
      savedAddresses.add(model);
      emit(AddressSuccessState());
    } catch (e) {
      emit(AddressErrorState(e.toString()));
    }
  }
}