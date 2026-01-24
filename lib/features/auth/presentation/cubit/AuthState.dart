// lib/features/auth/presentation/cubit/AuthState.dart


import '../../../../core/entities/UserEntity.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {
  final String type;

  const AuthLoading(this.type);
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthEmailVerificationSent extends AuthState {
  final String email;

  const AuthEmailVerificationSent({required this.email});
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}

class AuthBiometricToggled extends AuthState {
  final bool isEnabled;

  const AuthBiometricToggled(this.isEnabled);
}

class AuthSuccess extends AuthState {
  final String message;

  const AuthSuccess(this.message);
}