import 'package:deli_box/core/network/dio_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../service/api/api_service.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ApiService _apiService = ApiService(DioClient().dio);

  ProfileCubit() : super(ProfileInitial());

  void getProfileData() async {
    emit(ProfileLoading());
    try {

      await Future.delayed(const Duration(milliseconds: 800));

      // ✨ بيانات وهمية لعرضها في الـ UI
      final mockUserData = {
        'name': 'مريم محمد',
        'email': 'mariam.dev@example.com',
        'phone': '01012345678',
        'gender': 'female',
      };

      emit(ProfileLoaded(mockUserData));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  void updateProfileData({
    required String name,
    required String email,
    required String phone,
    String? gender,
  }) async {
    emit(ProfileUpdateLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      emit(ProfileUpdateSuccess('تم تحديث البيانات بنجاح (وضع التجربة الوهمية)'));

      emit(ProfileLoaded({
        'name': name,
        'email': email,
        'phone': phone,
        'gender': gender ?? 'female',
      }));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}