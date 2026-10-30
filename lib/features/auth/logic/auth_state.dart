abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {}
class OtpVerified extends AuthState {}
class AuthError extends AuthState {
  final String error;
  AuthError( {required this.error});
}

