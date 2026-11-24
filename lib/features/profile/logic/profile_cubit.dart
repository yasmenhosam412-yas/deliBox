import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_handler.dart';
import '../repositories/profile_repository.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Map<String, dynamic> userData;
  ProfileLoaded(this.userData);
}

class ProfileUpdateSuccess extends ProfileState {
  final Map<String, dynamic> userData;
  ProfileUpdateSuccess(this.userData);
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repository;

  ProfileCubit(this._repository) : super(ProfileInitial());

  Map<String, dynamic> _userData = {};

  Map<String, dynamic> get userData => Map<String, dynamic>.from(_userData);

  Future<void> getProfileData() async {
    emit(ProfileLoading());
    try {
      final response = await _repository.getProfile();
      final data = response is Map ? (response['data'] ?? response) : response;
      _userData = Map<String, dynamic>.from(data as Map);
      if (!isClosed) emit(ProfileLoaded(_userData));
    } catch (e) {
      if (!isClosed) {
        emit(ProfileError(ApiExceptionHandler.getErrorMessage(e)));
      }
    }
  }

  Future<void> updateProfileData(Map<String, dynamic> body) async {
    emit(ProfileLoading());
    try {
      await _repository.updateProfile(body);

      final response = await _repository.getProfile();
      final data = response is Map ? (response['data'] ?? response) : response;
      _userData = Map<String, dynamic>.from(data as Map);

      if (!isClosed) {
        emit(ProfileUpdateSuccess(_userData));
        emit(ProfileLoaded(_userData));
      }
    } catch (e) {
      if (!isClosed) {
        emit(ProfileError(ApiExceptionHandler.getErrorMessage(e)));
        if (_userData.isNotEmpty) emit(ProfileLoaded(_userData));
      }
    }
  }
}
