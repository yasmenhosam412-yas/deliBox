abstract class AddressState {}
class AddressInitial extends AddressState {}
class AddressLoading extends AddressState {}
class AddressFetchSuccess extends AddressState {}
class AddressAddSuccess extends AddressState {}
class AddressError extends AddressState {
  final String error;
  AddressError(this.error);
}
