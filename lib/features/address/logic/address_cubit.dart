import 'package:flutter_bloc/flutter_bloc.dart';
import 'address_state.dart';

class AddressModel {
  final String title, description;
  AddressModel({required this.title, required this.description});
}

class AddressCubit extends Cubit<AddressState> {
  AddressCubit() : super(AddressInitial());

  final List<AddressModel> savedAddresses = [
    AddressModel(title: "مشتول", description: "مشتول السوق - منشية الحرية - بجوار مسجد التوحيد"),
  ];

  bool isFormVisible = false;

  void toggleForm() {
    isFormVisible = !isFormVisible;
    emit(AddressInitial());
  }

  void saveAddress({required String title, required String details}) async {
    if (title.trim().isEmpty || details.trim().isEmpty) return;
    emit(AddressLoading());

    //  Static address
    savedAddresses.add(AddressModel(title: title, description: details));
    isFormVisible = false;
    emit(AddressAddSuccess());
  }
}
