import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import '../../../core/entities/UserEntity.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseUserService userService;
  final String userId;
  UserEntity? _currentUser;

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
        print('📊 User data - Username: ${user.name}');
        print('📊 User data - Bio: ${user.bio}, Skills: ${user.skillsList}');
        print('📊 User data - Skills Want to Learn: ${user.skillsWantToLearn}');
        print('🖼️ User data - Has Base64 Image: ${user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty}');
        emit(ProfileLoaded(user));
      } else {
        print('⚠️ User not found in Firestore, creating local profile...');
        // Create a basic user profile from auth data
        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        if (currentUser != null && currentUser.uid == userId) {
          final localUser = UserEntity(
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
          final localUser = UserEntity(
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

  // أضف هذه الدالة الجديدة في ProfileCubit
  Future<void> updateProfileWithScores({
    required String username,
    required String bio,
    required List<String> skillsHave,
    required List<String> skillsWantToLearn,
    required Map<String, double> skillScores,
    String? profileImageBase64,
  }) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile with scores for user: $userId');
      print('📝 Username: $username, Bio: $bio');
      print('📝 Skills Have: $skillsHave');
      print('📝 Skills Want: $skillsWantToLearn');
      print('🎯 Skill Scores: $skillScores');

      if (_currentUser == null) {
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      // 1. التحقق من صحة الدرجات
      final validatedScores = <String, double>{};
      for (var entry in skillScores.entries) {
        if (entry.value >= 0 && entry.value <= 100) {
          validatedScores[entry.key] = entry.value;
          print('✅ Valid score: ${entry.key} - ${entry.value}%');
        } else {
          print('⚠️ Invalid score for ${entry.key}: ${entry.value}');
          validatedScores[entry.key] = 0.0; // تعيين 0% كقيمة افتراضية
        }
      }

      // 2. دمج الدرجات القديمة مع الجديدة
      final existingScores = _currentUser!.skillScores ?? {};
      final finalScores = {...existingScores, ...validatedScores};

      // 3. إزالة درجات المهارات المحذوفة
      finalScores.removeWhere((skill, score) => !skillsHave.contains(skill));

      // 4. تحديث المستخدم
      final updatedUser = _currentUser!.copyWith(
        name: username,
        bio: bio,
        skillsList: skillsHave,
        skillsWantToLearn: skillsWantToLearn,
        skillScores: finalScores,
        profileImageBase64: profileImageBase64,
        updatedAt: DateTime.now(),
      );

      print('🔄 Saving to Firestore...');
      await userService.updateUser(updatedUser);

      _currentUser = updatedUser;

      // طباعة النتائج
      print('✅ Profile with scores updated successfully');
      print('📊 Final Skill Scores:');
      finalScores.forEach((skill, score) {
        final status = score >= 50 ? '✅ PASSED' : '❌ FAILED';
        print('   • $skill: ${score.toStringAsFixed(1)}% - $status');
      });

      emit(ProfileUpdated(updatedUser));
      emit(ProfileLoaded(updatedUser));

    } catch (e, stackTrace) {
      print('❌ Failed to update profile with scores: $e');
      print('❌ Stack trace: $stackTrace');
      emit(ProfileError('Failed to update profile: ${e.toString()}'));
    }
  }

  Future<void> updateProfile({
    required String username,
    required String bio,
    required List<String> skills,
    required List<String> skillsWantToLearn,
    String? profileImageBase64,
  }) async {
    try {
      emit(ProfileUpdating());
      print('🔄 Updating profile for user: $userId');

      if (_currentUser == null) {
        await loadProfile();
        if (_currentUser == null) {
          emit(ProfileError('No user data available'));
          return;
        }
      }

      // الحفاظ على الدرجات الحالية
      final existingScores = _currentUser!.skillScores ?? {};
      final updatedScores = <String, double>{};

      // فقط نبقى على الدرجات للمهارات الموجودة حالياً
      for (var skill in skills) {
        if (existingScores.containsKey(skill)) {
          updatedScores[skill] = existingScores[skill]!;
          print('📊 Preserving score for $skill: ${existingScores[skill]}%');
        } else {
          print('⚠️ No existing score for new skill: $skill');
        }
      }

      final updatedUser = _currentUser!.copyWith(
        name: username,
        bio: bio,
        skillsList: skills,
        skillsWantToLearn: skillsWantToLearn,
        skillScores: updatedScores.isEmpty ? null : updatedScores,
        profileImageBase64: profileImageBase64,
        updatedAt: DateTime.now(),
      );

      await userService.updateUser(updatedUser);
      _currentUser = updatedUser;

      print('✅ Profile updated with preserved scores');
      if (updatedScores.isNotEmpty) {
        print('📊 Preserved scores: $updatedScores');
      }

      emit(ProfileUpdated(updatedUser));
      emit(ProfileLoaded(updatedUser));

    } catch (e, stackTrace) {
      print('❌ Failed to update profile: $e');
      print('❌ Stack trace: $stackTrace');
      emit(ProfileError('Failed to update profile: ${e.toString()}'));
    }
  }

// دالة مساعدة لجلب الدرجات
  Map<String, double>? getUserSkillScores() {
    return _currentUser?.skillScores;
  }

// دالة لجلب درجة مهارة محددة
  double? getSkillScore(String skillName) {
    return _currentUser?.skillScores?[skillName];
  }

// دالة لحساب متوسط الدرجات
  double calculateAverageScore() {
    final scores = _currentUser?.skillScores?.values.toList();
    if (scores == null || scores.isEmpty) return 0.0;

    final sum = scores.reduce((a, b) => a + b);
    return sum / scores.length;
  }

// دالة لتصنيف المهارات حسب الدرجات
  Map<String, List<String>> categorizeSkillsByLevel() {
    final categories = {
      'Beginner (0-50%)': <String>[],
      'Intermediate (50-80%)': <String>[],
      'Advanced (80-100%)': <String>[],
    };

    _currentUser?.skillScores?.forEach((skill, score) {
      if (score < 50) {
        categories['Beginner (0-50%)']!.add('$skill: ${score.toStringAsFixed(1)}%');
      } else if (score < 80) {
        categories['Intermediate (50-80%)']!.add('$skill: ${score.toStringAsFixed(1)}%');
      } else {
        categories['Advanced (80-100%)']!.add('$skill: ${score.toStringAsFixed(1)}%');
      }
    });

    return categories;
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
        name: fields['username'] ?? _currentUser!.name,
        bio: fields['bio'] ?? _currentUser!.bio,
        skillsList: fields['skills'] ?? _currentUser!.skillsList,
        skillsWantToLearn: fields['skillsWantToLearn'] ?? _currentUser!.skillsWantToLearn,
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

      final clearedUser = UserEntity(
        id: userId,
        email: _currentUser?.email ?? 'Unknown',
        name: _currentUser?.name ?? 'User',
        bio: null,
        skillsList: null,
        skillsWantToLearn: null,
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
  UserEntity? get currentUser => _currentUser;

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
    return 'none';
  }

  // NEW: Refresh profile data from Firestore
  Future<void> refreshProfile() async {
    print('🔄 Refreshing profile data from Firestore...');
    await loadProfile();
  }
}