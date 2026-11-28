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
      _userData = _extractProfile(response);
      if (!isClosed) emit(ProfileLoaded(Map<String, dynamic>.from(_userData)));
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
      _userData = _extractProfile(response);

      if (!isClosed) {
        final snapshot = Map<String, dynamic>.from(_userData);
        emit(ProfileUpdateSuccess(snapshot));
        emit(ProfileLoaded(snapshot));
      }
    } catch (e) {
      if (!isClosed) {
        emit(ProfileError(ApiExceptionHandler.getErrorMessage(e)));
        if (_userData.isNotEmpty) {
          emit(ProfileLoaded(Map<String, dynamic>.from(_userData)));
        }
      }
    }
  }

  /// Supports:
  /// `{ success, message, data: { id, phone, name, ... } }`
  /// or a flat profile map.
  Map<String, dynamic> _extractProfile(dynamic response) {
    if (response is! Map) return {};
    final root = Map<String, dynamic>.from(response);
    final nested = root['data'];
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return root;
  }
}
