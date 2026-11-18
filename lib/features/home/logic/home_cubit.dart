import 'package:delibox/core/network/api_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/home_repository.dart';
import '../data/models/service_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _repository;

  HomeCubit(this._repository) : super(HomeInitial());

  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    emit(HomeTabChanged(index));
  }

  Future<void> getServices() async {
    emit(HomeServicesLoading());

    try {
      final List<ServiceModel> services = await _repository.getServices();

      if (isClosed) return;

      emit(HomeServicesSuccess(services));
    } catch (e) {
      if (isClosed) return;

      emit(HomeServicesError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }
}
