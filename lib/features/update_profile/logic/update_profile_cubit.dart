import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/update_profile_repository.dart';

abstract class UpdateProfileState {}

class UpdateProfileInitial extends UpdateProfileState {}

class UpdateProfileLoading extends UpdateProfileState {}

class UpdateProfileLoaded extends UpdateProfileState {
  final Map<String, dynamic> user;

  UpdateProfileLoaded(this.user);
}

class UpdateProfileSuccess extends UpdateProfileState {}

class UpdateProfileError extends UpdateProfileState {
  final String message;

  UpdateProfileError(this.message);
}

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  final UpdateProfileRepository _repository;

  UpdateProfileCubit(this._repository) : super(UpdateProfileInitial());

  Future<void> getProfileData() async {
    // محاولة جلب البيانات من الكاش لسرعة الاستجابة
    final cached = await _repository.getCachedProfile();
    if (cached != null) {
      emit(UpdateProfileLoaded(cached));
    } else {
      emit(UpdateProfileLoading());
    }

    try {
      // جلب البيانات الحديثة من السيرفر وتحديث الكاش
      final user = await _repository.fetchUserProfile();
      emit(UpdateProfileLoaded(user));
    } catch (e) {
      if (cached == null) {
        emit(
          UpdateProfileError("فشل تحميل البيانات من السيرفر"));
      }
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? email,
    String? age,
    String? gender,
  }) async {
    emit(UpdateProfileLoading());
    try {
      final body = {
        "name": name,
        "phone": phone,
        if (email != null && email.isNotEmpty) "email": email,
        if (age != null && age.isNotEmpty) "age": age,
        if (gender != null) "gender": gender,
      };
      await _repository.updateUserProfile(body);
      emit(UpdateProfileSuccess());
    } catch (e) {
      emit(UpdateProfileError("فشل تحديث البيانات على السيرفر"));
    }
  }
}