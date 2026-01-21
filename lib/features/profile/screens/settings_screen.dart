import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import 'package:swapskill/features/profile/screens/ChangePasswordScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/storage/biometric_storage.dart';
import '../../auth/cubit/auth_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>  {


  bool isBiometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricStatus();
  }


  void _loadBiometricStatus() async {
    try {
      final cubit = context.read<AuthCubit>();
      final enabled = await cubit.getBiometricStatus();
      setState(() {
        isBiometricEnabled = enabled;
      });
    } catch (e) {
      print('Error loading biometric status: $e');
    }
  }

  void _showLanguageDialog(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;




    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Container(
        width: 1.sw * 0.85,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Language Dialog Header with Earth Image
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 15.r,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 60.r,
                    height: 60.r,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/earth.png',
                        width: 60.r,
                        height: 60.r,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    AppLocalizations.of(context)!.translate('select_language'),
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Language Options
            Column(
              children: [
                _buildLanguageOption(
                  AppLocalizations.of(context)!.translate('english'),
                  'en',
                  'assets/images/america.png',
                ),
                SizedBox(height: 12.h),
                _buildLanguageOption(
                  AppLocalizations.of(context)!.translate('arabic'),
                  'ar',
                  'assets/images/saudia.png',
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.grey,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  AppLocalizations.of(context)!.translate('cancel'),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).show();
  }

  Widget _buildLanguageOption(String language, String languageCode, String flag) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;
    final isSelected = localeProvider.locale.languageCode == languageCode;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
          width: 1.5.w,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.primaryColor : Colors.grey.withOpacity(0.3),
              width: isSelected ? 2.w : 1.w,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              flag,
              width: 28.r,
              height: 28.r,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          language,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            fontFamily: 'Tajawal',
            color: isDarkMode ? AppColors.darkText : Colors.black87,
          ),
        ),
        trailing: const SizedBox.shrink(),
        onTap: () {
          localeProvider.setLocale(Locale(languageCode));
          Navigator.of(context, rootNavigator: true).pop();
        },
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Container(
        width: 1.sw * 0.85,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Compact Header
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 15.r,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50.r,
                    height: 50.r,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lightbulb_rounded,
                      color: AppColors.primaryColor,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.translate('app_title'),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Text(
                          'By Youssef & Mariam',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withOpacity(0.8),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Compact Content
            Column(
              children: [
                _buildCompactSection(
                  Icons.rocket_launch_rounded,
                  AppLocalizations.of(context)!.translate('our_mission'),
                  AppLocalizations.of(context)!.translate('app_mission_desc'),
                ),
                SizedBox(height: 12.h),
                _buildCompactSection(
                  Icons.handshake_rounded,
                  AppLocalizations.of(context)!.translate('how_it_works'),
                  AppLocalizations.of(context)!.translate('how_it_works_desc'),
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isDarkMode ? AppColors.darkGrey.withOpacity(0.3) : Colors.grey[200]!,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: Colors.orange,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            AppLocalizations.of(context)!.translate('key_features'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Padding(
                        padding: EdgeInsets.only(left: 28.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFeatureItem('• ${AppLocalizations.of(context)!.translate('skill_exchange')}'),
                            SizedBox(height: 6.h),
                            _buildFeatureItem('• ${AppLocalizations.of(context)!.translate('community_learning')}'),
                            SizedBox(height: 6.h),
                            _buildFeatureItem('• ${AppLocalizations.of(context)!.translate('progress_tracking')}'),
                            SizedBox(height: 6.h),
                            _buildFeatureItem('• ${AppLocalizations.of(context)!.translate('secure_messaging')}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Compact Community Card
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.primaryColor.withOpacity(0.2),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.group_rounded,
                    color: AppColors.primaryColor,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.translate('join_community'),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Compact Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  AppLocalizations.of(context)!.translate('close'),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).show();
  }

  Widget _buildCompactSection(IconData icon, String title, String content) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDarkMode ? AppColors.darkGrey.withOpacity(0.3) : Colors.grey[200]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryColor,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontFamily: 'Tajawal',
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : AppColors.grey,
                    height: 1.4,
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

  Widget _buildFeatureItem(String text) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        color: isDarkMode ? AppColors.darkText.withOpacity(0.8) : AppColors.darkBlue.withOpacity(0.8),
        fontFamily: 'Tajawal',
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String titleKey,
    required String subtitleKey,
    required Widget trailing,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        (iconColor ?? AppColors.primaryColor).withOpacity(0.2),
                        (iconColor ?? AppColors.primaryColor).withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: iconColor ?? AppColors.primaryColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.translate(titleKey),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        AppLocalizations.of(context)!.translate(subtitleKey),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                          fontFamily: 'Tajawal',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                trailing,
              ],
            ),
          ),
        ),
      ),
    ).animate().slideX(begin: 0.3, duration: 400.ms).fadeIn();
  }

  Widget _buildSectionTitle(String titleKey) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Padding(
      padding: EdgeInsets.only(top: 24.h, bottom: 16.h, left: 8.w),
      child: Row(
        children: [
          Container(
            width: 4.r,
            height: 20.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            AppLocalizations.of(context)!.translate(titleKey),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: isDarkMode ? AppColors.darkText : Colors.white,
              fontFamily: 'Tajawal',
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  String _getCurrentLanguageName() {
    final currentLocale = Provider.of<LocaleProvider>(context).locale;
    return currentLocale.languageCode == 'en'
        ? AppLocalizations.of(context)!.translate('english')
        : AppLocalizations.of(context)!.translate('arabic');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          _loadBiometricStatus();
        }
        if (state is AuthError) {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.scale,
            title: AppLocalizations.of(context)!.translate('error') ?? 'Error',
            desc: state.message,
            btnOkOnPress: () {},
            btnOkColor: Colors.red,
          ).show();
        }
      },
      child: Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.translate('settings'),
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'Tajawal',
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [AppColors.primaryColor, AppColors.accentColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Settings Section
                _buildSectionTitle('app_settings'),

                // Dark Mode
                _buildSettingItem(
                  icon: isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  titleKey: 'dark_mode',
                  subtitleKey: 'switch_dark_theme',
                  trailing: Container(
                    width: 50.r,
                    height: 28.r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      gradient: LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.accentColor],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Switch(
                      value: isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme();
                      },
                      activeColor: Colors.transparent,
                      inactiveTrackColor: Colors.grey[300],
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  onTap: () {
                    themeProvider.toggleTheme();
                  },
                  iconColor: isDarkMode ? Colors.amber : Colors.deepPurple,
                ),



                // Language
                _buildSettingItem(
                  icon: Icons.language,
                  titleKey: 'language',
                  subtitleKey: 'change_app_language',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.primaryColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              _getCurrentLanguageName() == AppLocalizations.of(context)!.translate('english')
                                  ? 'assets/images/america.png'
                                  : 'assets/images/saudia.png',
                              width: 16.r,
                              height: 16.r,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              _getCurrentLanguageName(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70,
                        size: 16.sp,
                      ),
                    ],
                  ),
                  onTap: () => _showLanguageDialog(context),
                ),

                // Information Section
                SizedBox(height: 8.h),
                _buildSectionTitle('information'),

                // About App
                _buildSettingItem(
                  icon: Icons.info_outline,
                  titleKey: 'about_swapskill',
                  subtitleKey: 'learn_more_app',
                  trailing: Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.primaryColor,
                      size: 16.sp,
                    ),
                  ),
                  onTap: () => _showAboutAppDialog(context),
                ),

                // Account Section
                SizedBox(height: 8.h),
                _buildSectionTitle('account'),

                _buildSettingItem(
                  icon: Icons.fingerprint,
                  titleKey: 'fingerprint_login',
                  subtitleKey: isBiometricEnabled
                      ? 'fingerprint_enabled'
                      : 'enable_fingerprint_login',
                  trailing: Container(
                    width: 50.r,
                    height: 28.r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      gradient: LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.accentColor],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Switch(
                      value: isBiometricEnabled,
                      onChanged: (value) async {
                        final cubit = context.read<AuthCubit>();

                        setState(() => isBiometricEnabled = value);

                        if (value) {
                          await cubit.enableBiometric();
                          final enabled = await cubit.getBiometricStatus();
                          setState(() => isBiometricEnabled = enabled);
                        } else {
                          await cubit.disableBiometric();
                        }
                      },
                      activeColor: Colors.transparent,
                      inactiveTrackColor: Colors.grey[300],
                    ),
                  ),
                  onTap: () async {
                    if (!isBiometricEnabled) {
                      final cubit = context.read<AuthCubit>();

                      setState(() => isBiometricEnabled = true);
                      await cubit.enableBiometric();

                      final enabled = await cubit.getBiometricStatus();
                      setState(() => isBiometricEnabled = enabled);
                    }
                  },
                ),

                // Change Password
                _buildSettingItem(
                  icon: Icons.lock_reset_outlined,
                  titleKey: 'change_password',
                  subtitleKey: 'change_password_desc',
                  trailing: Container(width: 36.r, height: 36.r, decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.arrow_forward_ios_rounded, color: Colors.blue, size: 16.sp)),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
                  },
                  iconColor: Colors.blue,
                ),

                // Delete Account
                _buildSettingItem(
                  icon: Icons.delete_outline,
                  titleKey: 'delete_account',
                  subtitleKey: 'delete_account_desc',
                  trailing: Container(width: 36.r, height: 36.r, decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.arrow_forward_ios_rounded, color: Colors.red, size: 16.sp)),
                  onTap: () => _showDeleteAccountDialog(context),
                  iconColor: Colors.red,
                ),

                // Logout Button
                SizedBox(height: 32.h),
                Container(
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.red.withOpacity(0.8), Colors.red], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(15.r), boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.4), blurRadius: 15.r, offset: const Offset(0, 5))]),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15.r),
                      onTap: () => _showLogoutDialog(context),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 24.w),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.logout, color: Colors.white, size: 20.sp), SizedBox(width: 12.w), Text(AppLocalizations.of(context)!.translate('log_out'), style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: 'Tajawal'))]),
                      ),
                    ),
                  ),
                ).animate().scale(duration: 400.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('delete_account'),
      desc: AppLocalizations.of(context)!.translate('delete_account_warning'),
      body: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(color: isDarkMode ? AppColors.darkSurface : Colors.red[50], borderRadius: BorderRadius.circular(12.r), border: Border.all(color: Colors.red.withOpacity(0.3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(Icons.warning_amber, color: Colors.red, size: 20.sp), SizedBox(width: 8.w), Text(AppLocalizations.of(context)!.translate('warning'), style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.red, fontFamily: 'Tajawal'))]), SizedBox(height: 8.h), Text(AppLocalizations.of(context)!.translate('delete_account_irreversible'), style: TextStyle(fontSize: 12.sp, color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey[700], fontFamily: 'Tajawal'))]),
      ),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: AppColors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('delete_account_confirm'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        context.read<AuthCubit>().deleteAccount();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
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
      btnCancelColor: AppColors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('yes_log_out'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        context.read<AuthCubit>().signOut();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      },
    ).show();
  }

}



