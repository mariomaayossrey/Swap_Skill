import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseUserService userService;
  final String userId;
  UserModel? _currentUser;

  ProfileCubit({
    required this.userService,
    required this.userId,
  }) : super(ProfileInitial());

  // Load user profile
  Future<void> loadProfile() async {
    try {
      emit(ProfileLoading());
      print('🔄 Loading profile for user: $userId');

      final user = await userService.getUser(userId);
      if (user != null) {
        _currentUser = user;
        print('✅ Profile loaded successfully from Firestore');
        print('📊 User data - Name: ${user.name}, Username: ${user.username}');
        print('📊 User data - Bio: ${user.bio}, Skills: ${user.skillsList}');
        print('🖼️ User data - Profile Image: ${user.profileImageUrl}');
        emit(ProfileLoaded(user));
      } else {
        print('⚠️ User not found in Firestore, creating local profile...');
        // Create a basic user profile from auth data
        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        if (currentUser != null && currentUser.uid == userId) {
          final localUser = UserModel(
            id: userId,
            email: currentUser.email ?? 'Unknown',
            name: currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'User',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          _currentUser = localUser;
          print('✅ Created local user profile');
          emit(ProfileLoaded(localUser));
        } else {
          print('❌ No auth user found for profile');
          emit(ProfileError('User profile not found'));
        }
      }
    } catch (e) {
      print('❌ Error loading profile: $e');

      // Try to create a basic profile from auth data as fallback
      try {
        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        if (currentUser != null && currentUser.uid == userId) {
          final localUser = UserModel(
            id: userId,
            email: currentUser.email ?? 'Unknown',
            name: currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'User',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          _currentUser = localUser;
          print('✅ Created fallback user profile from auth data');
          emit(ProfileLoaded(localUser));
        } else {
          emit(ProfileError('Failed to load profile: ${e.toString()}'));
        }
      } catch (fallbackError) {
        emit(ProfileError('Failed to load profile: ${e.toString()}'));
      }
    }
  }

  // Update profile
  Future<void> updateProfile({
    required String username,
    required String bio,
    required List<String> skills,
    required List<String> skillsWantToLearn, // ADD THIS NEW PARAMETER
    String? profileImageUrl,
  }) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile for user: $userId');
      print('📝 Update data - Username: $username, Bio: $bio');
      print('📝 Update data - Skills I Have: $skills');
      print('📝 Update data - Skills I Want to Learn: $skillsWantToLearn'); // ADD THIS
      print('🖼️ Update data - Profile Image: $profileImageUrl');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      // Create updated user
      final updatedUser = _currentUser!.copyWith(
        username: username,
        bio: bio,
        skillsList: skills,
        skillsWantToLearn: skillsWantToLearn, // ADD THIS
        profileImageUrl: profileImageUrl,
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving updated profile to Firestore...');
      // Update in Firestore
      await userService.updateUser(updatedUser);

      // Update local state
      _currentUser = updatedUser;
      print('✅ Profile updated successfully in Firestore');

      // Emit ProfileUpdated for the EditProfileScreen to show success dialog
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      // This ensures ProfileScreen gets the fresh data immediately
      print('🔄 Emitting ProfileLoaded with updated data');
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to update profile: $e');
      emit(ProfileError('Failed to update profile: ${e.toString()}'));
    }
  }

  // Update profile image only
  Future<void> updateProfileImage(String imageUrl) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile image for user: $userId');
      print('🖼️ New image URL: $imageUrl');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      final updatedUser = _currentUser!.copyWith(
        profileImageUrl: imageUrl,
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving profile image to Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;
      print('✅ Profile image updated successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to update profile image: $e');
      emit(ProfileError('Failed to update profile image: ${e.toString()}'));
    }
  }

  // Get current user
  UserModel? get currentUser => _currentUser;
}