import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/web_services/home_api_service.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeApiService _homeApiService = HomeApiService();

  HomeCubit() : super(HomeInitial());

  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    emit(HomeTabChanged(index));
  }

  void getServices() async {
    emit(HomeServicesLoading());
    try {
      final services = await _homeApiService.getHomeServices();
      emit(HomeServicesSuccess(services));
    } catch (e) {
      emit(HomeServicesError(e.toString()));
    }
  }
}
