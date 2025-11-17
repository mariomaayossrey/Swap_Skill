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
        print('📊 User data - Skills Want to Learn: ${user.skillsWantToLearn}');
        print('🖼️ User data - Profile Image URL: ${user.profileImageUrl}');
        print('🖼️ User data - Has Base64 Image: ${user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty}');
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

  // Update profile with base64 image support
  Future<void> updateProfile({
    required String username,
    required String bio,
    required List<String> skills,
    required List<String> skillsWantToLearn,
    String? profileImageUrl,
    String? profileImageBase64, // NEW: Base64 image support
  }) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile for user: $userId');
      print('📝 Update data - Username: $username, Bio: $bio');
      print('📝 Update data - Skills I Have: $skills');
      print('📝 Update data - Skills I Want to Learn: $skillsWantToLearn');
      print('🖼️ Update data - Profile Image URL: $profileImageUrl');
      print('🖼️ Update data - Profile Image Base64: ${profileImageBase64 != null ? "${profileImageBase64.substring(0, 50)}..." : "null"}');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      // Create updated user with base64 support
      final updatedUser = _currentUser!.copyWith(
        username: username,
        bio: bio,
        skillsList: skills,
        skillsWantToLearn: skillsWantToLearn,
        profileImageUrl: profileImageUrl,
        profileImageBase64: profileImageBase64, // NEW: Include base64 image
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving updated profile to Firestore...');
      // Update in Firestore
      await userService.updateUser(updatedUser);

      // Update local state
      _currentUser = updatedUser;
      print('✅ Profile updated successfully in Firestore');
      print('📊 Updated user data:');
      print('   - Username: ${updatedUser.username}');
      print('   - Bio: ${updatedUser.bio}');
      print('   - Skills I Have: ${updatedUser.skillsList}');
      print('   - Skills I Want to Learn: ${updatedUser.skillsWantToLearn}');
      print('   - Has Profile Image URL: ${updatedUser.profileImageUrl != null}');
      print('   - Has Profile Image Base64: ${updatedUser.profileImageBase64 != null && updatedUser.profileImageBase64!.isNotEmpty}');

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

  // Update profile image only with URL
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
        profileImageBase64: null, // Clear base64 when using URL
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

  // NEW: Update profile image with base64
  Future<void> updateProfileImageWithBase64(String base64Image) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile image with base64 for user: $userId');
      print('🖼️ Base64 image length: ${base64Image.length} characters');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      final updatedUser = _currentUser!.copyWith(
        profileImageBase64: base64Image,
        profileImageUrl: null, // Clear URL when using base64
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving base64 profile image to Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;
      print('✅ Base64 profile image updated successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to update profile image with base64: $e');
      emit(ProfileError('Failed to update profile image: ${e.toString()}'));
    }
  }

  // NEW: Remove profile image (both URL and base64)
  Future<void> removeProfileImage() async {
    try {
      emit(ProfileUpdating());
      print('🔄 Removing profile image for user: $userId');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      final updatedUser = _currentUser!.copyWith(
        profileImageUrl: null,
        profileImageBase64: null,
        updatedAt: DateTime.now(),
      );

      print('🔄 Removing profile image from Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;
      print('✅ Profile image removed successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to remove profile image: $e');
      emit(ProfileError('Failed to remove profile image: ${e.toString()}'));
    }
  }

  // NEW: Update specific fields only (optimized for partial updates)
  Future<void> updateProfileFields(Map<String, dynamic> fields) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating specific profile fields for user: $userId');
      print('📝 Fields to update: $fields');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      // Create updated user with only the specified fields
      final updatedUser = _currentUser!.copyWith(
        username: fields['username'] ?? _currentUser!.username,
        bio: fields['bio'] ?? _currentUser!.bio,
        skillsList: fields['skills'] ?? _currentUser!.skillsList,
        skillsWantToLearn: fields['skillsWantToLearn'] ?? _currentUser!.skillsWantToLearn,
        profileImageUrl: fields['profileImageUrl'] ?? _currentUser!.profileImageUrl,
        profileImageBase64: fields['profileImageBase64'] ?? _currentUser!.profileImageBase64,
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving partial profile update to Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;
      print('✅ Profile fields updated successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to update profile fields: $e');
      emit(ProfileError('Failed to update profile: ${e.toString()}'));
    }
  }

  // NEW: Update skills only
  Future<void> updateSkills({
    required List<String> skillsHave,
    required List<String> skillsWantToLearn,
  }) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating skills for user: $userId');
      print('📝 Skills I Have: $skillsHave');
      print('📝 Skills I Want to Learn: $skillsWantToLearn');

      if (_currentUser == null) {
        print('❌ No current user data available, loading profile first...');
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      final updatedUser = _currentUser!.copyWith(
        skillsList: skillsHave,
        skillsWantToLearn: skillsWantToLearn,
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving skills update to Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;
      print('✅ Skills updated successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(updatedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(updatedUser));

    } catch (e) {
      print('❌ Failed to update skills: $e');
      emit(ProfileError('Failed to update skills: ${e.toString()}'));
    }
  }

  // NEW: Clear all profile data (for testing/reset)
  Future<void> clearProfile() async {
    try {
      emit(ProfileUpdating());
      print('🔄 Clearing profile data for user: $userId');

      final clearedUser = UserModel(
        id: userId,
        email: _currentUser?.email ?? 'Unknown',
        name: _currentUser?.name ?? 'User',
        username: null,
        bio: null,
        skillsList: null,
        skillsWantToLearn: null,
        profileImageUrl: null,
        profileImageBase64: null,
        createdAt: _currentUser?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving cleared profile to Firestore...');
      await userService.updateUser(clearedUser);

      _currentUser = clearedUser;
      print('✅ Profile cleared successfully');

      // Emit ProfileUpdated for the listener
      emit(ProfileUpdated(clearedUser));

      // IMPORTANT: Also emit ProfileLoaded to return to normal state
      emit(ProfileLoaded(clearedUser));

    } catch (e) {
      print('❌ Failed to clear profile: $e');
      emit(ProfileError('Failed to clear profile: ${e.toString()}'));
    }
  }

  // Get current user
  UserModel? get currentUser => _currentUser;

  // NEW: Check if user has profile image
  bool get hasProfileImage {
    return _currentUser?.hasProfileImage ?? false;
  }

  // NEW: Get profile image provider type (for debugging)
  String get profileImageType {
    if (_currentUser == null) return 'none';
    if (_currentUser!.profileImageBase64 != null && _currentUser!.profileImageBase64!.isNotEmpty) {
      return 'base64';
    }
    if (_currentUser!.profileImageUrl != null && _currentUser!.profileImageUrl!.isNotEmpty) {
      return 'url';
    }
    return 'none';
  }

  // NEW: Refresh profile data from Firestore
  Future<void> refreshProfile() async {
    print('🔄 Refreshing profile data from Firestore...');
    await loadProfile();
  }
}