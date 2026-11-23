import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/profile_repository.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Map<String, dynamic> userData;

  ProfileLoaded(this.userData);
}

class ProfileUpdateSuccess extends ProfileState {}

class ProfileError extends ProfileState {
  final String message;

  ProfileError(this.message);
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repository;

  ProfileCubit(this._repository) : super(ProfileInitial());

  void getProfileData() async {
    // 1. محاولة جلب البيانات من الكاش المحلي فوراً
    final cachedData = await _repository.getProfileLocally();
    if (cachedData != null) {
      emit(ProfileLoaded(cachedData));
    } else {
      emit(ProfileLoading());
    }

    try {
      // 2. طلب البيانات الحديثة من السيرفر
      final response = await _repository.getProfile();
      final data = response is Map ? (response['data'] ?? response) : response;
      final Map<String, dynamic> freshData = Map<String, dynamic>.from(data);

      // 3. تحديث الواجهة بأحدث بيانات
      emit(ProfileLoaded(freshData));
    } catch (e) {
      // إذا فشل السيرفر وكان الكاش فارغاً، نظهر خطأ
      if (state is! ProfileLoaded) {
        emit(ProfileError("فشل تحميل البيانات من السيرفر"));
      }
    }
  }

  void updateProfileData(Map<String, dynamic> body) async {
    emit(ProfileLoading());
    try {
      // إرسال التحديث للسيرفر (المستودع سيقوم بتحديث الكاش داخلياً)
      await _repository.updateProfile(body);

      emit(ProfileUpdateSuccess());

      // إعادة جلب البيانات لضمان مزامنة الكاش والواجهة
      getProfileData();
    } catch (e) {
      emit(ProfileError("حدث خطأ أثناء تحديث البيانات"));
    }
  }
}