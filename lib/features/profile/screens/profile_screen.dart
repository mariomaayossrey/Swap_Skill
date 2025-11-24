import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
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

  // Enhanced responsive breakpoints for mobile devices
  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;

  bool _isSmallMobile(BuildContext context) => _getScreenWidth(context) < 360;
  bool _isMediumMobile(BuildContext context) => _getScreenWidth(context) >= 360 && _getScreenWidth(context) < 400;
  bool _isLargeMobile(BuildContext context) => _getScreenWidth(context) >= 400 && _getScreenWidth(context) < 600;
  bool _isTablet(BuildContext context) => _getScreenWidth(context) >= 600;

  // Smart responsive scaling based on screen size
  double _getScaleFactor(BuildContext context) {
    final width = _getScreenWidth(context);
    if (width < 360) return 0.85; // Small phones
    if (width < 400) return 0.9;  // Medium phones
    if (width < 600) return 1.0;  // Large phones
    return 1.2; // Tablets
  }

  // Responsive spacing that adapts to screen size
  double _getVerticalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 12.0 * scale;
    if (_isMediumMobile(context)) return 16.0 * scale;
    if (_isLargeMobile(context)) return 20.0 * scale;
    return 24.0 * scale;
  }

  double _getHorizontalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 10.0 * scale;
    if (_isMediumMobile(context)) return 12.0 * scale;
    if (_isLargeMobile(context)) return 16.0 * scale;
    return 20.0 * scale;
  }

  // Adaptive padding for different screen sizes
  EdgeInsets _getScreenPadding(BuildContext context) {
    final width = _getScreenWidth(context);
    final height = _getScreenHeight(context);
    final isPortrait = height > width;

    if (_isSmallMobile(context)) {
      return EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: isPortrait ? 12.0 : 8.0,
      );
    } else if (_isMediumMobile(context)) {
      return EdgeInsets.symmetric(
        horizontal: 20.0,
        vertical: isPortrait ? 16.0 : 12.0,
      );
    } else if (_isLargeMobile(context)) {
      return EdgeInsets.symmetric(
        horizontal: 24.0,
        vertical: isPortrait ? 20.0 : 16.0,
      );
    } else {
      return EdgeInsets.symmetric(
        horizontal: 32.0,
        vertical: isPortrait ? 24.0 : 20.0,
      );
    }
  }

  // Responsive font sizes that ensure readability
  double _getTitleFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 20.0 * scale;
    if (_isMediumMobile(context)) return 22.0 * scale;
    if (_isLargeMobile(context)) return 24.0 * scale;
    return 28.0 * scale;
  }

  double _getBodyFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 13.0 * scale;
    if (_isMediumMobile(context)) return 14.0 * scale;
    if (_isLargeMobile(context)) return 15.0 * scale;
    return 16.0 * scale;
  }

  double _getSmallFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 11.0 * scale;
    if (_isMediumMobile(context)) return 12.0 * scale;
    if (_isLargeMobile(context)) return 13.0 * scale;
    return 14.0 * scale;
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

  Widget _buildTextField({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String value,
    Color? borderColor,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final scale = _getScaleFactor(context);

    final fontSize = _getBodyFontSize(context);
    final verticalPadding = _isSmallMobile(context) ? 14.0 : (_isMediumMobile(context) ? 16.0 : 18.0);
    final horizontalPadding = _isSmallMobile(context) ? 12.0 : (_isMediumMobile(context) ? 14.0 : 16.0);
    final borderRadius = _isSmallMobile(context) ? 12.0 : (_isMediumMobile(context) ? 14.0 : 16.0);

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.3) : Colors.grey[300]!),
          width: borderColor != null ? 1.5 : 0.8,
        ),
      ),
      child: TextField(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context)!.translate(labelKey),
          labelStyle: TextStyle(
            color: borderColor ?? (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!),
            fontWeight: FontWeight.w500,
            fontSize: fontSize * 0.9,
            fontFamily: 'Tajawal',
          ),
          prefixIcon: Icon(icon,
            color: borderColor ?? AppColors.primaryColor,
            size: 20 * scale,
          ),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
        ),
        controller: TextEditingController(text: value),
        readOnly: true,
        style: TextStyle(
          fontFamily: 'Tajawal',
          color: isDarkMode ? AppColors.darkText : Colors.black87,
          fontSize: fontSize,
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
    final scale = _getScaleFactor(context);

    final width = _isSmallMobile(context) ? 140.0 :
    (_isMediumMobile(context) ? 150.0 :
    (_isLargeMobile(context) ? 160.0 : 180.0));
    final height = _isSmallMobile(context) ? 100.0 :
    (_isMediumMobile(context) ? 110.0 :
    (_isLargeMobile(context) ? 120.0 : 140.0));
    final iconSize = _isSmallMobile(context) ? 20.0 :
    (_isMediumMobile(context) ? 22.0 :
    (_isLargeMobile(context) ? 24.0 : 28.0));
    final labelFontSize = _getSmallFontSize(context);
    final countFontSize = _isSmallMobile(context) ? 16.0 :
    (_isMediumMobile(context) ? 18.0 :
    (_isLargeMobile(context) ? 20.0 : 22.0));
    final borderRadius = _isSmallMobile(context) ? 16.0 :
    (_isMediumMobile(context) ? 18.0 :
    (_isLargeMobile(context) ? 20.0 : 24.0));

    return Container(
      width: width,
      height: height,
      margin: EdgeInsets.all(_getHorizontalSpacing(context) * 0.5),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: iconSize * 2,
            height: iconSize * 2,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: iconSize),
          ),
          SizedBox(height: _isSmallMobile(context) ? 6.0 : 8.0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              AppLocalizations.of(context)!.translate(labelKey),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: isDarkMode ? AppColors.darkText : Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: labelFontSize,
                fontFamily: 'Tajawal',
                height: 1.2,
              ),
            ),
          ),
          SizedBox(height: _isSmallMobile(context) ? 2.0 : 4.0),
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
    final scale = _getScaleFactor(context);

    final padding = _isSmallMobile(context) ? 12.0 :
    (_isMediumMobile(context) ? 14.0 : 16.0);
    final borderRadius = _isSmallMobile(context) ? 12.0 :
    (_isMediumMobile(context) ? 14.0 : 16.0);
    final titleFontSize = _getBodyFontSize(context);

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(_isSmallMobile(context) ? 6.0 : 8.0),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    color: color,
                    size: _isSmallMobile(context) ? 16.0 : 18.0
                ),
              ),
              SizedBox(width: _isSmallMobile(context) ? 8.0 : 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate(titleKey),
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    SizedBox(height: 2.0),
                    Text(
                      '${skills.length} ${AppLocalizations.of(context)!.translate('skills')}',
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!,
                        fontSize: _getSmallFontSize(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: _isSmallMobile(context) ? 12.0 : 16.0),

          // Skills chips with responsive layout
          if (skills.isNotEmpty)
            Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              children: skills.map((skill) => _buildSkillChip(skill, color, context)).toList(),
            )
          else
            Container(
              padding: EdgeInsets.all(_isSmallMobile(context) ? 12.0 : 16.0),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline,
                      color: color.withOpacity(0.7),
                      size: _isSmallMobile(context) ? 14.0 : 16.0
                  ),
                  SizedBox(width: _isSmallMobile(context) ? 6.0 : 8.0),
                  Text(
                    AppLocalizations.of(context)!.translate('no_skills_added'),
                    style: TextStyle(
                      color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[600]!,
                      fontSize: _getSmallFontSize(context),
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
    return Chip(
      labelPadding: EdgeInsets.symmetric(
        horizontal: _isSmallMobile(context) ? 6.0 : 8.0,
        vertical: 0.0,
      ),
      label: Text(
        skill,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: _getSmallFontSize(context) - 1.0,
          fontFamily: 'Tajawal',
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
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

    if (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) {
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
    return null;
  }

  Widget _buildProfileImage(UserModel user, BuildContext context) {
    final scale = _getScaleFactor(context);
    final radius = _isSmallMobile(context) ? 50.0 :
    (_isMediumMobile(context) ? 55.0 :
    (_isLargeMobile(context) ? 60.0 : 70.0));
    final imageProvider = _getProfileImage(user);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10.0,
            spreadRadius: 1.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: radius - 2.0,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(Icons.person,
              size: _isSmallMobile(context) ? 30.0 : 36.0,
              color: Colors.grey.shade400
          )
              : null,
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final size = _isSmallMobile(context) ? 40.0 :
    (_isMediumMobile(context) ? 44.0 : 48.0);
    final iconSize = _isSmallMobile(context) ? 20.0 :
    (_isMediumMobile(context) ? 22.0 : 24.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: iconSize),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildStatsSection(UserModel user, BuildContext context) {
    final skillsHave = user.skillsList ?? [];
    final skillsWant = user.skillsWantToLearn ?? [];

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
    final isSmallScreen = _isSmallMobile(context) || _isMediumMobile(context);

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
          SizedBox(height: _getVerticalSpacing(context)),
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
          SizedBox(width: _getHorizontalSpacing(context)),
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
                  padding: _getScreenPadding(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Top navigation icons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildIconButton(
                            context: context,
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.pop(context),
                          ).animate().fadeIn(duration: 300.ms),
                          _buildIconButton(
                            context: context,
                            icon: Icons.settings,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ).animate().fadeIn(duration: 300.ms),
                        ],
                      ),
                      SizedBox(height: _getVerticalSpacing(context)),

                      // Profile image
                      _buildProfileImage(user, context)
                          .animate()
                          .scale(duration: 500.ms)
                          .fadeIn(),

                      SizedBox(height: _getVerticalSpacing(context)),

                      // User name
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          user.username ?? 'User',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: _getTitleFontSize(context),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Tajawal',
                            height: 1.2,
                          ),
                        ),
                      ),

                      SizedBox(height: _getVerticalSpacing(context) + 8.0),

                      // Stats cards
                      _buildStatsSection(user, context),

                      SizedBox(height: _getVerticalSpacing(context) + 12.0),

                      // Profile details container
                      Container(
                        padding: EdgeInsets.all(_isSmallMobile(context) ? 16.0 :
                        (_isMediumMobile(context) ? 20.0 : 24.0)),
                        decoration: BoxDecoration(
                          color: isDarkMode ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(_isSmallMobile(context) ? 20.0 : 24.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15.0,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Email field
                            _buildTextField(
                              context: context,
                              icon: Icons.email_outlined,
                              labelKey: 'email',
                              value: user.email ?? '—',
                            ),
                            SizedBox(height: _getVerticalSpacing(context)),

                            // Bio field
                            _buildTextField(
                              context: context,
                              icon: Icons.info_outline,
                              labelKey: 'bio',
                              value: user.bio ?? '—',
                            ),
                            SizedBox(height: _getVerticalSpacing(context) + 4.0),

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
                                SizedBox(height: _getVerticalSpacing(context)),
                                _buildSkillsChipsSection(
                                  context: context,
                                  titleKey: 'skills_i_want_to_learn',
                                  skills: skillsWant,
                                  color: Colors.blue,
                                  icon: Icons.school_outlined,
                                ),
                              ],
                            ),

                            SizedBox(height: _getVerticalSpacing(context) + 8.0),

                            // Action buttons
                            _buildActionButtons(context, user, cubit),
                          ],
                        ),
                      ),

                      // Add bottom padding for better scrolling
                      SizedBox(height: _getVerticalSpacing(context)),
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