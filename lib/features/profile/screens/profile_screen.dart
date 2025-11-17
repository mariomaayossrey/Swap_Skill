import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/app/app.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/screens/edit_profile_screen.dart';
import 'package:swapskill/features/profile/screens/settings_screen.dart';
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
            Navigator.pushReplacementNamed(context, '/login');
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

  bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1000;
  bool _isLargeTablet(BuildContext context) => MediaQuery.of(context).size.width >= 1000;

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

  Widget _buildTextField({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String value,
    Color? borderColor,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isTablet = _isTablet(context);
    final fontSize = isTablet ? 17.0 : 14.0;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(isTablet ? 22 : 18),
        border: Border.all(
          color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.3) : Colors.grey[300]!),
          width: borderColor != null ? 2 : 1,
        ),
      ),
      child: TextField(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.translate(labelKey),
          labelStyle: TextStyle(
            color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey),
            fontWeight: FontWeight.w500,
            fontSize: fontSize,
            fontFamily: 'Tajawal',
          ),
          prefixIcon: Icon(icon, color: borderColor ?? AppColors.primaryColor),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20 : 16,
            vertical: isTablet ? 22 : 18,
          ),
        ),
        controller: TextEditingController(text: value),
        readOnly: true,
        style: TextStyle(
          fontFamily: 'Tajawal',
          color: isDarkMode ? AppColors.darkText : Colors.black87,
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
    final isTablet = _isTablet(context);
    final width = isTablet ? 200.0 : 160.0;
    final height = isTablet ? 140.0 : 120.0;
    final iconSize = isTablet ? 30.0 : 26.0;
    final labelFontSize = isTablet ? 16.0 : 14.0;
    final countFontSize = isTablet ? 20.0 : 18.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(isTablet ? 26 : 22),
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
            width: isTablet ? 60 : 50,
            height: isTablet ? 60 : 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: iconSize),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.translate(labelKey),
            style: TextStyle(
              color: isDarkMode ? AppColors.darkText : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: labelFontSize,
              fontFamily: 'Tajawal',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: countFontSize,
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
    final isTablet = _isTablet(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate(titleKey),
                      style: TextStyle(
                        fontSize: isTablet ? 18 : 16,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    Text(
                      '${skills.length} ${AppLocalizations.of(context)!.translate('skills')}',
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
                        fontSize: isTablet ? 14 : 12,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Skills chips
          if (skills.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills.map((skill) => _buildSkillChip(skill, color)).toList(),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: color.withOpacity(0.7), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)!.translate('no_skills_added'),
                    style: TextStyle(
                      color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
                      fontSize: isTablet ? 14 : 12,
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

  Widget _buildSkillChip(String skill, Color color) {
    return Chip(
      label: Text(
        skill,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: 12,
          fontFamily: 'Tajawal',
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
    );
  }

  // UPDATED: Get profile image with base64 priority
  ImageProvider? _getProfileImage(UserModel user) {
    // Priority 1: Base64 image from database
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        print('🖼️ Loading profile image from base64 (length: ${user.profileImageBase64!.length})');
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
        // Fall back to URL if base64 fails
      }
    }

    // Priority 2: URL image (for backward compatibility)
    if (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) {
      print('🖼️ Loading profile image from URL: ${user.profileImageUrl}');
      if (user.profileImageUrl!.contains('/') && !user.profileImageUrl!.startsWith('http')) {
        try {
          final file = File(user.profileImageUrl!);
          if (file.existsSync()) return FileImage(file);
        } catch (_) {
          print('❌ Error loading local file image');
        }
      } else {
        return NetworkImage(user.profileImageUrl!);
      }
    }

    // Priority 3: Default asset image
    print('🖼️ Using default profile image');
    return const AssetImage('assets/images/profile.png');
  }

  // UPDATED: Profile image widget with base64 support
  Widget _buildProfileImage(UserModel user, BuildContext context) {
    final isTablet = _isTablet(context);
    final radius = isTablet ? 85.0 : 65.0;
    final imageProvider = _getProfileImage(user);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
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
        radius: radius,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: radius - 5,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: imageProvider,
          child: imageProvider == const AssetImage('assets/images/profile.png')
              ? Icon(Icons.person,
              size: isTablet ? 70 : 50, color: Colors.grey)
              : null,
        ),
      ),
    );
  }

  // UPDATED: Profile image with loading state for base64
  Widget _buildProfileImageWithLoading(UserModel user, BuildContext context) {
    final isTablet = _isTablet(context);
    final radius = isTablet ? 85.0 : 65.0;
    final imageProvider = _getProfileImage(user);

    // If it's a MemoryImage (base64), we can show a loading indicator
    if (imageProvider is MemoryImage) {
      return Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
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
              radius: radius,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: radius - 5,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: imageProvider,
              ),
            ),
          ),

        ]
      );
    }

    // For other image types, use the standard widget
    return _buildProfileImage(user, context);
  }

  Widget _buildIconCircle({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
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
        icon: Icon(icon, color: Colors.white, size: 24),
        onPressed: onTap,
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isTablet = _isTablet(context);
    final isLargeTablet = _isLargeTablet(context);
    final horizontalPadding = isLargeTablet ? 180 : (isTablet ? 80 : 25);

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileError) _showErrorDialog(context, state.message);
      },
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.user;
          final skillsHave = user.skillsList ?? [];
          final skillsWant = user.skillsWantToLearn ?? [];

          // Debug info
          print('👤 Profile Loaded - User: ${user.name}');
          print('🖼️ Image Source - Base64: ${user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty}');
          print('🖼️ Image Source - URL: ${user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty}');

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
                    horizontal: horizontalPadding.toDouble(),
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // top icons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildIconCircle(
                            context: context,
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.pop(context),
                          ).animate().fadeIn(),
                          _buildIconCircle(
                            context: context,
                            icon: Icons.settings,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ).animate().fadeIn(),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // UPDATED: profile image with base64 support
                      Column(
                        children: [
                          _buildProfileImageWithLoading(user, context)
                              .animate()
                              .scale(duration: 500.ms)
                              .fadeIn(),


                        ],
                      ),

                      const SizedBox(height: 20),

                      // name & email
                      Text(
                        user.name,
                        style: TextStyle(
                          fontSize: isTablet ? 30 : 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 25),

                      // stats cards
                      Wrap(
                        spacing: 20,
                        runSpacing: 15,
                        alignment: WrapAlignment.center,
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

                      const SizedBox(height: 35),

                      // profile details
                      Container(
                        padding: EdgeInsets.all(isTablet ? 35 : 25),
                        decoration: BoxDecoration(
                          color: isDarkMode ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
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
                              value: user.username ?? 'N/A',
                            ),
                            const SizedBox(height: 20),
                            _buildTextField(
                              context: context,
                              icon: Icons.info_outline,
                              labelKey: 'bio',
                              value: user.bio ?? '—',
                            ),
                            const SizedBox(height: 25),

                            // Skills I Have Section with Chips
                            _buildSkillsChipsSection(
                              context: context,
                              titleKey: 'skills_i_have',
                              skills: skillsHave,
                              color: Colors.green,
                              icon: Icons.check_circle_outline,
                            ),

                            const SizedBox(height: 20),

                            // Skills I Want to Learn Section with Chips
                            _buildSkillsChipsSection(
                              context: context,
                              titleKey: 'skills_i_want_to_learn',
                              skills: skillsWant,
                              color: Colors.blue,
                              icon: Icons.school_outlined,
                            ),

                            const SizedBox(height: 30),

                            // buttons
                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: AppLocalizations.of(context)!
                                        .translate('edit_profile'),
                                    onPressed: () {
                                      final cubit =
                                      context.read<ProfileCubit>();
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BlocProvider.value(
                                            value: cubit,
                                            child: EditProfileScreen(user: user),
                                          ),
                                        ),
                                      ).then((_) =>
                                          cubit.loadProfile());
                                    },
                                    backgroundColor: AppColors.primaryColor,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: CustomButton(
                                    text: AppLocalizations.of(context)!
                                        .translate('log_out'),
                                    onPressed: () => _showLogoutDialog(context),
                                    backgroundColor: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // default loading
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