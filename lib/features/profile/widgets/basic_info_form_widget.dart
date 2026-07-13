import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import '../Utils/profile_validators.dart';
import '../managers/edit_profile_controller.dart';

class BasicInfoFormWidget extends StatelessWidget {
  final TextEditingController usernameController;
  final TextEditingController bioController;
  final AccountType accountType;
  final Function(AccountType) onAccountTypeChanged;

  const BasicInfoFormWidget({
    super.key,
    required this.usernameController,
    required this.bioController,
    required this.accountType,
    required this.onAccountTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20.r,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildUsernameField(isDarkMode, isArabic, context),
          SizedBox(height: 20.h),
          _buildBioField(isDarkMode, isArabic, context),
          SizedBox(height: 20.h),
          _buildAccountTypeDropdown(isDarkMode, isArabic, context),
        ],
      ),
    );
  }

  Widget _buildUsernameField(bool isDarkMode, bool isArabic, BuildContext context) {
    return TextFormField(
      controller: usernameController,
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.translate('username') ?? 'Username',
        labelStyle: TextStyle(
          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        prefixIcon: isArabic ? null : _buildPrefixIcon(Icons.person),
        suffixIcon: isArabic ? _buildSuffixIcon(Icons.person) : null,
        filled: true,
        fillColor: isDarkMode ? AppColors.darkBackground.withOpacity(0.5) : AppColors.lightGrey,
        border: _buildInputBorder(),
        enabledBorder: _buildInputBorder(),
        focusedBorder: _buildFocusedBorder(),
        errorBorder: _buildErrorBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
      style: _buildTextStyle(isDarkMode),
      validator: ProfileValidators.validateUsername,
    );
  }

  Widget _buildBioField(bool isDarkMode, bool isArabic, BuildContext context) {
    return TextFormField(
      controller: bioController,
      maxLines: 1,
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.translate('bio') ?? 'Bio',
        hintText: AppLocalizations.of(context)!.translate('bio_hint') ?? 'Tell us about yourself...',
        labelStyle: TextStyle(
          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        hintStyle: TextStyle(
          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        prefixIcon: isArabic ? null : _buildPrefixIcon(Icons.description),
        suffixIcon: isArabic ? _buildSuffixIcon(Icons.description) : null,
        filled: true,
        fillColor: isDarkMode ? AppColors.darkBackground.withOpacity(0.5) : AppColors.lightGrey,
        border: _buildInputBorder(),
        enabledBorder: _buildInputBorder(),
        focusedBorder: _buildFocusedBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
      style: _buildTextStyle(isDarkMode),
      validator: ProfileValidators.validateBio,
    );
  }

  Widget _buildAccountTypeDropdown(bool isDarkMode, bool isArabic, BuildContext context) {
    return DropdownButtonFormField<AccountType>(
      value: accountType,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.translate('account_type'),
        labelStyle: TextStyle(
          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        prefixIcon: isArabic ? null : _buildPrefixIcon(Icons.school),
        suffixIcon: isArabic ? _buildSuffixIcon(Icons.school) : null,
        filled: true,
        fillColor: isDarkMode ? AppColors.darkBackground.withOpacity(0.5) : AppColors.lightGrey,
        border: _buildInputBorder(),
        enabledBorder: _buildInputBorder(),
        focusedBorder: _buildFocusedBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      ),
      icon: Icon(Icons.arrow_drop_down, color: AppColors.primaryColor),
      dropdownColor: isDarkMode ? AppColors.darkCard : Colors.white,
      style: _buildTextStyle(isDarkMode),
      items: const [
        DropdownMenuItem(value: AccountType.teacher, child: Text('Teacher')),
        DropdownMenuItem(value: AccountType.learner, child: Text('Learner')),
        DropdownMenuItem(value: AccountType.both, child: Text('Both')),
      ],
      onChanged: (value) {
        if (value != null) onAccountTypeChanged(value);
      },
    );
  }

  Widget _buildPrefixIcon(IconData icon) {
    return Container(
      margin: EdgeInsets.only(left: 4.w, right: 12.w),
      child: Icon(icon, color: AppColors.primaryColor, size: 24.sp),
    );
  }

  Widget _buildSuffixIcon(IconData icon) {
    return Container(
      margin: EdgeInsets.only(left: 12.w, right: 4.w),
      child: Icon(icon, color: AppColors.primaryColor, size: 24.sp),
    );
  }

  OutlineInputBorder _buildInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide.none,
    );
  }

  OutlineInputBorder _buildFocusedBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: AppColors.primaryColor, width: 2.w),
    );
  }

  OutlineInputBorder _buildErrorBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.red, width: 1.w),
    );
  }

  TextStyle _buildTextStyle(bool isDarkMode) {
    return TextStyle(
      fontFamily: 'Tajawal',
      fontSize: 15.sp,
      color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
      fontWeight: FontWeight.w500,
    );
  }
}