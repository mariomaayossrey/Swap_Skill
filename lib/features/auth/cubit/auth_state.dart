import '../models/user_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {
  final String type;

  AuthLoading(this.type);
}

class AuthAuthenticated extends AuthState {
  final UserModel user;

  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthEmailVerificationSent extends AuthState {
  final String email;

  AuthEmailVerificationSent({required this.email});
}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}
class AuthBiometricToggled extends AuthState {
  final bool isEnabled;

  AuthBiometricToggled(this.isEnabled);
}
class AuthSuccess extends AuthState {
  final String message;
  AuthSuccess(this.message);
}
