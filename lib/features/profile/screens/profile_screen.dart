import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/screens/edit_profile_screen.dart';
import 'package:swapskill/features/profile/screens/settings_screen.dart';

import '../../../../core/services/firebase_user_service.dart';
import '../../../../widgets/custom_button.dart';

import '../../auth/cubit/auth_state.dart';
import '../../auth/models/user_model.dart';
import '../cubit/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (context) => ProfileCubit(
              userService: FirebaseUserService(),
              userId: authState.user.id,
            )..loadProfile(),
            child: const _ProfileScreenContent(),
          );
        } else if (authState is AuthUnauthenticated) {
          // Redirect to login if not authenticated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/login');
          });
        }
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  void _showErrorDialog(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('profile_error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('try_again'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        context.read<ProfileCubit>().loadProfile();
      },
    ).show();
  }

  void _showLogoutDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('log_out'),
      desc: AppLocalizations.of(context)!.translate('log_out_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('yes_log_out'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        context.read<AuthCubit>().signOut();
      },
    ).show();
  }

  void _showProfileUpdatedDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('profile_updated'),
      desc: AppLocalizations.of(context)!.translate('profile_updated_success'),
      btnOkText: AppLocalizations.of(context)!.translate('continue'),
      btnOkColor: Colors.green,
      btnOkOnPress: () {},
    ).show();
  }

  Widget _buildTextField({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String value,
    Color? borderColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor ?? Colors.grey[300]!,
          width: borderColor != null ? 2 : 1,
        ),
      ),
      child: TextField(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.translate(labelKey),
          labelStyle: TextStyle(
            color: borderColor ?? Colors.grey,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
          ),
          prefixIcon: Icon(icon, color: borderColor ?? AppColors.primaryColor),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
        controller: TextEditingController(text: value),
        readOnly: true,
        style: const TextStyle(fontFamily: 'Tajawal'),
      ),
    );
  }

  Widget _buildMiniCard({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String count,
    required Color color,
  }) {
    return Container(
      width: 160,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.translate(labelKey),
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              fontFamily: 'Tajawal',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  int _countSkills(List<String>? skills) {
    if (skills == null || skills.isEmpty) return 0;
    return skills.length;
  }

  String _formatSkills(BuildContext context, List<String>? skills) {
    if (skills == null || skills.isEmpty) {
      return AppLocalizations.of(context)!.translate('no_skills_added');
    }
    return skills.join(', ');
  }

  // Helper method to get profile image
  ImageProvider? _getProfileImage(UserModel user) {
    if (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) {
      // Check if it's a local file path (contains /) or a network URL
      if (user.profileImageUrl!.contains('/') && !user.profileImageUrl!.startsWith('http')) {
        // It's a local file path
        try {
          final file = File(user.profileImageUrl!);
          if (file.existsSync()) {
            return FileImage(file);
          } else {
            print('Local profile image file not found: ${user.profileImageUrl}');
            return const AssetImage('assets/images/profile.png');
          }
        } catch (e) {
          print('Error loading local profile image: $e');
          return const AssetImage('assets/images/profile.png');
        }
      } else {
        // It's a network URL
        return NetworkImage(user.profileImageUrl!);
      }
    }
    return const AssetImage('assets/images/profile.png');
  }

  // Build profile image widget
  Widget _buildProfileImage(UserModel user) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 65,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: _getProfileImage(user),
          child: _getProfileImage(user) == null
              ? const Icon(
            Icons.person,
            size: 50,
            color: Colors.grey,
          )
              : null,
        ),
      ),
    );
  }

  // Build settings icon widget
  Widget _buildSettingsIcon(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: const Icon(
          Icons.settings,
          color: Colors.white,
          size: 24,
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        print('🔍 ProfileScreen Listener - State: $state');

        if (state is ProfileError) {
          _showErrorDialog(context, state.message);
        } else if (state is ProfileUpdated) {
          print('✅ Profile update completed, showing success dialog');
          _showProfileUpdatedDialog(context);
        }
      },
      builder: (context, state) {
        print('🔍 ProfileScreen Builder - State: $state');

        // Build loading state
        Widget _buildLoadingState(String messageKey) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.translate(messageKey),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Build error state
        Widget _buildErrorState(String message) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.translate('unable_load_profile'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontFamily: 'Tajawal',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    CustomButton(
                      text: AppLocalizations.of(context)!.translate('retry'),
                      onPressed: () {
                        context.read<ProfileCubit>().loadProfile();
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Build profile content
        Widget _buildProfileContent(UserModel user) {
          final skillsHave = user.skillsList ?? [];
          final skillsWant = user.skillsWantToLearn ?? [];
          final formattedSkillsHave = _formatSkills(context, skillsHave);
          final formattedSkillsWant = _formatSkills(context, skillsWant);

          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Settings Icon at the top
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildSettingsIcon(context).animate().scale(duration: 400.ms).fadeIn(),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Profile Image
                      _buildProfileImage(user).animate().scale(duration: 600.ms).fadeIn(),

                      const SizedBox(height: 20),

                      // User Info
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFamily: 'Tajawal',
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Tajawal',
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      const SizedBox(height: 25),

                      // Stats Cards - UPDATED FOR BOTH SKILL TYPES
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildMiniCard(
                            context: context,
                            icon: Icons.check_circle_outline,
                            labelKey: 'skills_i_have',
                            count: _countSkills(skillsHave).toString(),
                            color: Colors.green,
                          ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),

                          _buildMiniCard(
                            context: context,
                            icon: Icons.school_outlined,
                            labelKey: 'skills_i_want_to_learn',
                            count: _countSkills(skillsWant).toString(),
                            color: Colors.blue,
                          ).animate().slideX(begin: 0.5, duration: 400.ms).fadeIn(),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // Profile Details Card - UPDATED FOR BOTH SKILL TYPES
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              spreadRadius: 2,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildTextField(
                              context: context,
                              icon: Icons.person_outline,
                              labelKey: 'username',
                              value: user.username ?? AppLocalizations.of(context)!.translate('not_set'),
                            ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

                            const SizedBox(height: 20),

                            _buildTextField(
                              context: context,
                              icon: Icons.info_outline,
                              labelKey: 'bio',
                              value: user.bio ?? AppLocalizations.of(context)!.translate('no_bio_yet'),
                            ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),

                            const SizedBox(height: 20),

                            // Skills I Have Section
                            _buildTextField(
                              context: context,
                              icon: Icons.check_circle_outline,
                              labelKey: 'skills_i_have',
                              value: formattedSkillsHave,
                              borderColor: Colors.green,
                            ).animate().slideX(begin: -0.3, duration: 700.ms).fadeIn(),

                            const SizedBox(height: 20),

                            // Skills I Want to Learn Section
                            _buildTextField(
                              context: context,
                              icon: Icons.school_outlined,
                              labelKey: 'skills_i_want_to_learn',
                              value: formattedSkillsWant,
                              borderColor: Colors.blue,
                            ).animate().slideX(begin: -0.3, duration: 800.ms).fadeIn(),

                            const SizedBox(height: 30),

                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: AppLocalizations.of(context)!.translate('edit_profile'),
                                    onPressed: () {
                                      // Navigate to EditProfileScreen and reload when returning
                                      final profileCubit = context.read<ProfileCubit>();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => BlocProvider.value(
                                            value: profileCubit,
                                            child: EditProfileScreen(user: user),
                                          ),
                                        ),
                                      ).then((_) {
                                        // Reload profile data when returning from edit screen
                                        context.read<ProfileCubit>().loadProfile();
                                      });
                                    },
                                    backgroundColor: AppColors.primaryColor,
                                  ).animate().scale(duration: 400.ms).fadeIn(),
                                ),

                                const SizedBox(width: 15),

                                Expanded(
                                  child: CustomButton(
                                    text: AppLocalizations.of(context)!.translate('log_out'),
                                    onPressed: () {
                                      _showLogoutDialog(context);
                                    },
                                    backgroundColor: Colors.red,
                                  ).animate().scale(duration: 400.ms).fadeIn(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Main state handling
        if (state is ProfileLoaded) {
          final user = state.user;
          print('✅ Building ProfileLoaded with user: ${user.name}');
          print('🖼️ Profile image URL: ${user.profileImageUrl}');
          return _buildProfileContent(user);

        } else if (state is ProfileError) {
          print('❌ Building ProfileError: ${state.message}');
          return _buildErrorState(state.message);

        } else if (state is ProfileUpdating) {
          print('🔄 Building ProfileUpdating');
          return _buildLoadingState('updating_profile_loading');

        } else if (state is ProfileUpdated) {
          // This state should be very brief - reload the profile to get latest data
          print('🔄 Building ProfileUpdated - reloading profile');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<ProfileCubit>().loadProfile();
          });
          return _buildLoadingState('finalizing_update');
        }

        // Default loading state (ProfileInitial, ProfileLoading, etc.)
        print('🔄 Building default loading state');
        return _buildLoadingState('loading_profile');
      },
    );
  }
}