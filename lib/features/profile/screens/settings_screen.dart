import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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

  void _showSuccessDialog(String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('success'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('okay'),
      btnOkColor: Colors.green,
      btnOkOnPress: () {},
    ).show();
  }

  void _showLanguageDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('select_language'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildLanguageOption(
                AppLocalizations.of(context)!.translate('english'),
                'en'
            ),
            const SizedBox(height: 15),
            _buildLanguageOption(
                AppLocalizations.of(context)!.translate('arabic'),
                'ar'
            ),
          ],
        ),
      ),
    ).show();
  }

  Widget _buildLanguageOption(String language, String languageCode) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final appThemeProvider = Provider.of<AppThemeProvider>(context, listen: false); // Updated
    final isSelected = localeProvider.locale.languageCode == languageCode;

    return Container(
      decoration: BoxDecoration(
        color: appThemeProvider.isDarkMode ? AppColors.darkCard : Colors.white, // Updated
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: RadioListTile(
        title: Text(
          language,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
            color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.black87, // Updated
          ),
        ),
        value: languageCode,
        groupValue: localeProvider.locale.languageCode,
        onChanged: (value) {
          localeProvider.setLocale(Locale(value.toString()));
          Navigator.of(context, rootNavigator: true).pop();
        },
        activeColor: AppColors.primaryColor,
      ),
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    final appThemeProvider = Provider.of<AppThemeProvider>(context, listen: false); // Updated

    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('about_swapskill'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.translate('app_title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.black87, // Updated
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 15),
              _buildAboutItem('🎯', 'Purpose', 'Connect people who want to learn new skills with those who can teach them.'),
              const SizedBox(height: 12),
              _buildAboutItem('💡', 'How it Works', 'Offer skills you have and find people who can teach you skills you want to learn.'),
              const SizedBox(height: 12),
              _buildAboutItem('🌟', 'Features',
                  '• Create your skill profile\n'
                      '• Find skill exchange partners\n'
                      '• Track your learning progress\n'
                      '• Build your skill network'
              ),
              const SizedBox(height: 12),
              _buildAboutItem('📱', 'Version', '1.0.0'),
              const SizedBox(height: 12),
              _buildAboutItem('🏢', 'Developed By', 'SwapSkill Team'),
              const SizedBox(height: 15),
              Text(
                '${AppLocalizations.of(context)!.translate('thank_you')} ${AppLocalizations.of(context)!.translate('app_title')}! 🌟',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                  fontFamily: 'Tajawal',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      btnOkText: AppLocalizations.of(context)!.translate('close'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {},
    ).show();
  }

  Widget _buildAboutItem(String emoji, String title, String content) {
    final appThemeProvider = Provider.of<AppThemeProvider>(context, listen: false); // Updated

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.black87, // Updated
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: TextStyle(
                  fontSize: 14,
                  color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey, // Updated
                  height: 1.4,
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String titleKey,
    required String subtitleKey,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final appThemeProvider = Provider.of<AppThemeProvider>(context); // Updated

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: appThemeProvider.isDarkMode ? AppColors.darkCard : Colors.white, // Updated
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primaryColor),
        ),
        title: Text(
          AppLocalizations.of(context)!.translate(titleKey),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.black87, // Updated
            fontFamily: 'Tajawal',
          ),
        ),
        subtitle: Text(
          AppLocalizations.of(context)!.translate(subtitleKey),
          style: TextStyle(
            fontSize: 14,
            color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey, // Updated
            fontFamily: 'Tajawal',
          ),
        ),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ).animate().slideX(begin: 0.3, duration: 400.ms).fadeIn();
  }

  Widget _buildSectionTitle(String titleKey) {
    final appThemeProvider = Provider.of<AppThemeProvider>(context); // Updated

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16, left: 8),
      child: Text(
        AppLocalizations.of(context)!.translate(titleKey),
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.white, // Updated
          fontFamily: 'Tajawal',
        ),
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
    final appThemeProvider = Provider.of<AppThemeProvider>(context); // Updated

    return Scaffold(
      backgroundColor: appThemeProvider.isDarkMode ? AppColors.darkBackground : AppColors.primaryColor, // Updated
      appBar: AppBar(
        backgroundColor: appThemeProvider.isDarkMode ? AppColors.darkSurface : Colors.transparent, // Updated
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.white), // Updated
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          AppLocalizations.of(context)!.translate('settings'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.white, // Updated
            fontFamily: 'Tajawal',
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: appThemeProvider.isDarkMode  // Updated
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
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
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Settings Section
                _buildSectionTitle('app_settings'),

                // Dark Mode
                _buildSettingItem(
                  icon: Icons.dark_mode,
                  titleKey: 'dark_mode',
                  subtitleKey: 'switch_dark_theme',
                  trailing: Switch(
                    value: appThemeProvider.isDarkMode, // Updated
                    onChanged: (value) {
                      appThemeProvider.toggleTheme(); // Updated
                    },
                    activeColor: AppColors.primaryColor,
                  ),
                ),

                // Language
                _buildSettingItem(
                  icon: Icons.language,
                  titleKey: 'language',
                  subtitleKey: 'change_app_language',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getCurrentLanguageName(),
                        style: TextStyle(
                          fontSize: 14,
                          color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey, // Updated
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right,
                          color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey), // Updated
                    ],
                  ),
                  onTap: () {
                    _showLanguageDialog(context);
                  },
                ),

                // Help & Support Section
                _buildSectionTitle('information'),

                // About App
                _buildSettingItem(
                  icon: Icons.info,
                  titleKey: 'about_swapskill',
                  subtitleKey: 'learn_more_app',
                  trailing: Icon(Icons.chevron_right,
                      color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey), // Updated
                  onTap: () {
                    _showAboutAppDialog(context);
                  },
                ),

                // Account Section
                _buildSectionTitle('account'),

                _buildSettingItem(
                  icon: Icons.delete,
                  titleKey: 'delete_account',
                  subtitleKey: 'delete_account_desc',
                  trailing: const Icon(Icons.chevron_right, color: Colors.red),
                  onTap: () {
                    _showDeleteAccountDialog(context);
                  },
                ),

                const SizedBox(height: 30),

                // Action Buttons
                Row(
                  children: [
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

                const SizedBox(height: 20),

                // App Info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: (appThemeProvider.isDarkMode ? AppColors.darkCard : Colors.white).withOpacity(0.1), // Updated
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.translate('app_title'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: appThemeProvider.isDarkMode ? AppColors.darkText : Colors.white, // Updated
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70, // Updated
                          fontSize: 14,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Build 2025.11.01',
                        style: TextStyle(
                          color: appThemeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.5) : Colors.white.withOpacity(0.6), // Updated
                          fontSize: 12,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('delete_account'),
      desc: AppLocalizations.of(context)!.translate('delete_account_warning'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('delete_account_confirm'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        _showSuccessDialog(AppLocalizations.of(context)!.translate('account_deletion_requested'));
      },
    ).show();
  }
}