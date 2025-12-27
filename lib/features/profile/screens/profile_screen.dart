import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/screens/edit_profile_screen.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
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
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
          });
        }

        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  void _removeProfilePicture(BuildContext context) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    debugPrint('AUTH UID = $userId');
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({
        'profileImageBase64': null,
      });
      // Reload profile after removing picture
      context.read<ProfileCubit>().loadProfile();
    } catch (e) {
      debugPrint('Error removing profile picture: $e');
      _showErrorDialog(context, e.toString());
    }
  }

  void _showRemovePhotoDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('remove_profile_picture'),
      desc: AppLocalizations.of(context)!.translate('remove_photo_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('remove'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => _removeProfilePicture(context),
    ).show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('profile_error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('try_again'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => context.read<ProfileCubit>().loadProfile(),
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
      btnOkText: AppLocalizations.of(context)!.translate('yes_log_out'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => context.read<AuthCubit>().signOut(),
    ).show();
  }

  Widget _buildProfileField({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String value,
    Color? borderColor,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isSmallScreen = 1.sw < 400;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.3) : Colors.grey[300]!),
          width: borderColor != null ? 1.5 : 0.8,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 14.w,
          top: 16.h,
          bottom: 16.h,
          right: 14.w,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: borderColor ?? AppColors.primaryColor,
                  size: isSmallScreen ? 18.sp : 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.translate(labelKey),
                  style: TextStyle(
                    color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!),
                    fontWeight: FontWeight.w500,
                    fontSize: isSmallScreen ? 12.sp : 14.sp,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              value.isNotEmpty ? value : '—',
              style: TextStyle(
                fontFamily: 'Tajawal',
                color: isDarkMode ? AppColors.darkText : Colors.black87,
                fontSize: isSmallScreen ? 14.sp : 16.sp,
                height: 1.4,
              ),
              maxLines: labelKey == 'bio' ? 3 : 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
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
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      width: 150.w,
      height: 120.h,
      margin: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12.w,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              AppLocalizations.of(context)!.translate(labelKey),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: isDarkMode ? AppColors.darkText : Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
                fontFamily: 'Tajawal',
                height: 1.2,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 20.sp,
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  int _countSkills(List<String>? skills) => (skills ?? []).length;

  Widget _buildSkillsChipsSection({
    required BuildContext context,
    required String titleKey,
    required List<String> skills,
    required Color color,
    required IconData icon,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isSmallScreen = 1.sw < 400;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                    icon,
                    color: color,
                    size: isSmallScreen ? 16.sp : 18.sp
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate(titleKey),
                      style: TextStyle(
                        fontSize: isSmallScreen ? 14.sp : 16.sp,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${skills.length} ${AppLocalizations.of(context)!.translate('skills')}',
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!,
                        fontSize: isSmallScreen ? 11.sp : 12.sp,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: isSmallScreen ? 12.h : 16.h),

          // Skills chips with responsive layout
          if (skills.isNotEmpty)
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: skills.map((skill) => _buildSkillChip(skill, color, context)).toList(),
            )
          else
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline,
                      color: color.withOpacity(0.7),
                      size: isSmallScreen ? 14.sp : 16.sp
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppLocalizations.of(context)!.translate('no_skills_added'),
                    style: TextStyle(
                      color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!,
                      fontSize: isSmallScreen ? 11.sp : 12.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String skill, Color color, BuildContext context) {
    final isSmallScreen = 1.sw < 400;

    return Chip(
      labelPadding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 0.0,
      ),
      label: Text(
        skill,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: isSmallScreen ? 10.sp : 11.sp,
          fontFamily: 'Tajawal',
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  ImageProvider? _getProfileImage(UserModel user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
      }
    }

    return null;
  }

  Widget _buildProfileImage(UserModel user, BuildContext context) {
    final imageProvider = _getProfileImage(user);
    final isSmallScreen = 1.sw < 400;

    return Stack(
        children:[
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10.r,
                  spreadRadius: 1.r,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: isSmallScreen ? 50.r : 60.r,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: isSmallScreen ? 48.r : 58.r,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Icon(Icons.person,
                    size: isSmallScreen ? 28.sp : 36.sp,
                    color: Colors.grey.shade400
                )
                    : null,
              ),
            ),
          ),
          if (imageProvider != null)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 28.w,
                height:28.h,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width:1.5.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4.r,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.close,
                    size: 10.sp,
                    color: Colors.white,
                  ),
                  onPressed: () => _showRemovePhotoDialog(context),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
        ]
    );
  }

  Widget _buildIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isSmallScreen = 1.sw < 400;

    return Container(
      width: isSmallScreen ? 40.r : 44.r,
      height: isSmallScreen ? 40.r : 44.r,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: isSmallScreen ? 20.sp : 24.sp),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildStatsSection(UserModel user, BuildContext context) {
    final skillsHave = user.skillsList ?? [];
    final skillsWant = user.skillsWantToLearn ?? [];
    final isSmallScreen = 1.sw < 400;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildMiniCard(
            context: context,
            icon: Icons.check_circle_outline,
            labelKey: 'skills_i_have',
            count: _countSkills(skillsHave).toString(),
            color: Colors.green,
          ),
          _buildMiniCard(
            context: context,
            icon: Icons.school_outlined,
            labelKey: 'skills_i_want_to_learn',
            count: _countSkills(skillsWant).toString(),
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserModel user, ProfileCubit cubit) {
    final isSmallScreen = 1.sw < 400;

    if (isSmallScreen) {
      // Stacked layout for small screens
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: AppLocalizations.of(context)!.translate('edit_profile'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: EditProfileScreen(user: user),
                    ),
                  ),
                ).then((_) => cubit.loadProfile());
              },
              backgroundColor: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: AppLocalizations.of(context)!.translate('log_out'),
              onPressed: () => _showLogoutDialog(context),
              backgroundColor: Colors.red,
            ),
          ),
        ],
      );
    } else {
      // Side by side for larger screens
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              text: AppLocalizations.of(context)!.translate('edit_profile'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: EditProfileScreen(user: user),
                    ),
                  ),
                ).then((_) => cubit.loadProfile());
              },
              backgroundColor: AppColors.primaryColor,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: CustomButton(
              text: AppLocalizations.of(context)!.translate('log_out'),
              onPressed: () => _showLogoutDialog(context),
              backgroundColor: Colors.red,
            ),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isSmallScreen = 1.sw < 400;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileError) _showErrorDialog(context, state.message);
      },
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.user;
          final cubit = context.read<ProfileCubit>();
          final skillsHave = user.skillsList ?? [];
          final skillsWant = user.skillsWantToLearn ?? [];

          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: isDarkMode
                    ? LinearGradient(
                  colors: [AppColors.darkBackground, AppColors.darkSurface],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
                    : const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 16.w : 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildIconButton(
                            context: context,
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.pop(context),
                          ).animate().fadeIn(duration: 300.ms),
                        ],
                      ),
                      SizedBox(height: isSmallScreen ? 12.h : 16.h),
                      // Profile image
                      _buildProfileImage(user, context)
                          .animate()
                          .scale(duration: 500.ms)
                          .fadeIn(),
                      SizedBox(height: isSmallScreen ? 12.h : 16.h),
                      // User name
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text(
                          user.username ?? 'User',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 20.sp : 24.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Tajawal',
                            height: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 20.h : 24.h),
                      _buildStatsSection(user, context),
                      SizedBox(height: isSmallScreen ? 24.h : 28.h),
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 16.w : 20.w),
                        decoration: BoxDecoration(
                          color: isDarkMode ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(isSmallScreen ? 20.r : 24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15.r,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildProfileField(
                              context: context,
                              icon: Icons.email_outlined,
                              labelKey: 'email',
                              value: user.email ?? '',
                            ),
                            SizedBox(height: isSmallScreen ? 12.h : 16.h),

                            // Bio field - Now looks exactly like username/email field
                            _buildProfileField(
                              context: context,
                              icon: Icons.info_outline,
                              labelKey: 'bio',
                              value: user.bio ?? '',
                            ),
                            SizedBox(height: isSmallScreen ? 20.h : 24.h),

                            // Skills sections
                            Column(
                              children: [
                                _buildSkillsChipsSection(
                                  context: context,
                                  titleKey: 'skills_i_have',
                                  skills: skillsHave,
                                  color: Colors.green,
                                  icon: Icons.check_circle_outline,
                                ),
                                SizedBox(height: isSmallScreen ? 12.h : 16.h),
                                _buildSkillsChipsSection(
                                  context: context,
                                  titleKey: 'skills_i_want_to_learn',
                                  skills: skillsWant,
                                  color: Colors.blue,
                                  icon: Icons.school_outlined,
                                ),
                              ],
                            ),

                            SizedBox(height: isSmallScreen ? 20.h : 24.h),

                            // Action buttons
                            _buildActionButtons(context, user, cubit),
                          ],
                        ),
                      ),

                      // Add bottom padding for better scrolling
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Loading state
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? LinearGradient(
                colors: [AppColors.darkBackground, AppColors.darkSurface],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
                  : const LinearGradient(
                colors: [AppColors.primaryColor, AppColors.secondaryColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}