import '../data/models/address_model.dart';
import '../data/models/city_model.dart';
import '../data/models/region_model.dart';

abstract class AddressState {}

class AddressInitialState extends AddressState {}
class AddressLoadingState extends AddressState {}
class CitiesLoadedState extends AddressState {
  final List<CityModel> cities;
  CitiesLoadedState(this.cities);
}
class RegionsLoadedState extends AddressState {
  final List<RegionModel> regions;
  RegionsLoadedState(this.regions);
}
class AddressesLoadedState extends AddressState {
  final List<AddressModel> addresses;
  AddressesLoadedState(this.addresses);
}
class AddressSuccessState extends AddressState {}
class AddressActiveSelectedState extends AddressState {
  final AddressModel address;
  AddressActiveSelectedState(this.address);
}
class AddressErrorState extends AddressState {
  final String message;
  AddressErrorState(this.message);
}