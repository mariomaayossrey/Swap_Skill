import 'package:bloc/bloc.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseUserService _userService;
  final String userId;

  ProfileCubit({
    required FirebaseUserService userService,
    required this.userId,
  })  : _userService = userService,
        super(ProfileInitial()) {
    loadProfile();
  }

  void loadProfile() async {
    emit(ProfileLoading());
    try {
      final user = await _userService.getUser(userId);
      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(const ProfileError('User not found'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  void updateProfile({
    String? username,
    String? bio,
    String? skills,
  }) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      emit(ProfileUpdating(currentState.user));
      try {
        final updatedUser = currentState.user.copyWith(
          username: username,
          bio: bio,
          skills: skills,
        );
        await _userService.updateUser(updatedUser);
        emit(ProfileUpdated(updatedUser));
      } catch (e) {
        emit(ProfileError(e.toString()));
        emit(currentState); // Revert to previous state on error
      }
    }
  }

  Stream<UserModel?> get userStream => _userService.getUserStream(userId);
}