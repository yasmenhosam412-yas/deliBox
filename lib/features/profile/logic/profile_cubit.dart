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
    emit(ProfileLoading());
    try {
      final response = await _repository.getProfile();
      final data = response is Map ? (response['data'] ?? response) : response;
      emit(ProfileLoaded(Map<String, dynamic>.from(data)));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  void updateProfileData(Map<String, dynamic> body) async {
    emit(ProfileLoading());
    try {
      await _repository.updateProfile(body);
      emit(ProfileUpdateSuccess());
      getProfileData();
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}