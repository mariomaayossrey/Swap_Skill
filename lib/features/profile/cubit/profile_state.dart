// In profile_state.dart
import '../../auth/models/user_model.dart';

abstract class ProfileState {
  const ProfileState();
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  const ProfileLoaded(this.user);
}

class ProfileUpdating extends ProfileState {}

class ProfileUpdated extends ProfileState {
  final UserModel user;
  const ProfileUpdated(this.user);
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
}