import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../service/api/api_service.dart';
import '../data/models/service_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ApiService _apiService;

  HomeCubit(this._apiService) : super(HomeInitial());

  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    emit(HomeTabChanged(index));
  }

  void getServices() async {
    emit(HomeServicesLoading());
    try {
      final response = await _apiService.fetchServices();

      dynamic servicesData = response;

      // 👈 فك الـ Map واستخراج الـ data بأمان
      if (response is Map) {
        servicesData = response['data'] ?? response['services'];
      }

      // التأكد من أنها أصبحت List
      if (servicesData is! List) {
        throw FormatException('استجابة الخدمات غير متوقعة: ${servicesData.runtimeType}');
      }

      // تحويل العناصر إلى ServiceModel
      final List<ServiceModel> services = servicesData
          .map((item) => ServiceModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      emit(HomeServicesSuccess(services));
    } catch (e) {
      emit(HomeServicesError(e.toString()));
    }
  }
}