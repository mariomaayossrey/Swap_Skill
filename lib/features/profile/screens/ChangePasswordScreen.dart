import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import 'package:swapskill/widgets/custom_button.dart';
import 'package:swapskill/widgets/custom_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _showNewPassword = false;
  bool _showOldPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _email.text = FirebaseAuth.instance.currentUser?.email ?? '';
  }

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
  }

  Color _getCardColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkCard : Colors.white;
  }

  // Custom border for text fields without underline
  InputDecoration _getTextFieldDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: !isArabic ? Icon(
        prefixIcon,
        color: _getTextColor(context).withOpacity(0.6),
        size: 20.sp,
      ) : null,
      suffixIcon: isArabic ? Icon(
        prefixIcon,
        color: _getTextColor(context).withOpacity(0.6),
        size: 20.sp,
      ) : suffixIcon,
      labelStyle: TextStyle(
        color: _getTextColor(context).withOpacity(0.7),
        fontFamily: 'Tajawal',
        fontSize: 14.sp,
      ),
      hintStyle: TextStyle(
        color: _getTextColor(context).withOpacity(0.5),
        fontFamily: 'Tajawal',
        fontSize: 14.sp,
      ),
      filled: true,
      fillColor: _getCardColor(context).withOpacity(0.05),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: _getTextColor(context).withOpacity(0.1),
          width: 1.w,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: _getTextColor(context).withOpacity(0.1),
          width: 1.w,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: AppColors.primaryColor,
          width: 2.w,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: Colors.red,
          width: 1.w,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: Colors.red,
          width: 2.w,
        ),
      ),
    );
  }

  // Main reset password function
  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if new password is same as old password
    if (_newPasswordController.text == _oldPasswordController.text) {
      _showSnackbar(
        AppLocalizations.of(context)!.translate('same_as_old_password'),
        Colors.orange,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = EmailAuthProvider.credential(
        email: _email.text,
        password: _oldPasswordController.text,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePassword(_newPasswordController.text);
        await FirebaseAuth.instance.signOut();
        _showSuccessDialog();
      }
    } on FirebaseAuthException catch (authError) {
      setState(() => _isLoading = false);

      String message = '';
      if (authError.code == 'wrong-password' ||
          authError.code == 'user-not-found' ||
          authError.code == 'invalid-credential') {
        message = AppLocalizations.of(context)!.translate('wrong_old_password');
      } else if (authError.code == 'weak-password') {
        message = AppLocalizations.of(context)!.translate('weak_password');
      } else if (authError.code == 'requires-recent-login') {
        message = AppLocalizations.of(context)!.translate('recent_login_required');
      } else {
        message = authError.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
      }

      _showSnackbar(message, Colors.red);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar(
        AppLocalizations.of(context)!.translate('something_went_wrong'),
        Colors.red,
      );
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontFamily: 'Tajawal', fontSize: 14.sp),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessDialog() {
    setState(() => _isLoading = false);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          backgroundColor: _getCardColor(context),
          contentPadding: EdgeInsets.all(24.w),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 40.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  AppLocalizations.of(context)!.translate('success'),
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: _getTextColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  AppLocalizations.of(context)!.translate('password_reset_success'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: _getTextColor(context).withOpacity(0.7),
                    fontFamily: 'Tajawal',
                  ),
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                            (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.translate('continue'),
                      style: TextStyle(
                        fontSize: isArabic ? 15.sp : 16.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordVisibilityButton(bool showPassword, Function() onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        showPassword ? Icons.visibility_off : Icons.visibility,
        color: _getTextColor(context).withOpacity(0.5),
        size: 20.sp,
      ),
    );
  }

  Widget _buildCustomButton() {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Container(
      width: double.infinity,
      height: 54.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: _isLoading ? null : _resetPassword,
          child: Center(
            child: _isLoading
                ? SizedBox(
              width: 24.r,
              height: 24.r,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Padding(
              padding: EdgeInsets.symmetric(horizontal: isArabic ? 16.w : 24.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_reset_rounded,
                    color: Colors.white,
                    size: isArabic ? 20.sp : 22.sp,
                  ),
                  SizedBox(width: isArabic ? 8.w : 12.w),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context)!.translate('update_password'),
                      style: TextStyle(
                        fontSize: isArabic ? 15.sp : 16.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Scaffold(
      body: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: themeProvider.isDarkMode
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
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back Button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44.w,
                        height: 44.w,
                        decoration: BoxDecoration(
                          color: _getCardColor(context).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isArabic ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                          color: _getTextColor(context),
                          size: 22.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Key Icon
                    Center(
                      child: Container(
                        width: 100.w,
                        height: 100.w,
                        decoration: BoxDecoration(
                          color: _getCardColor(context).withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _getTextColor(context).withOpacity(0.2),
                            width: 2.w,
                          ),
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          color: _getTextColor(context),
                          size: 42.sp,
                        ),
                      ),
                    )
                        .animate()
                        .scale(duration: 500.ms, curve: Curves.easeOutBack)
                        .fadeIn(),
                    SizedBox(height: 24.h),

                    // Title
                    Center(
                      child: Text(
                        AppLocalizations.of(context)!.translate('reset_password'),
                        style: TextStyle(
                          color: _getTextColor(context),
                          fontSize: isArabic ? 24.sp : 26.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ).animate().fadeIn(duration: 400.ms),
                    SizedBox(height: 8.h),

                    // Subtitle
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.w),
                        child: Text(
                          AppLocalizations.of(context)!.translate('enter_current_password'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _getTextColor(context).withOpacity(0.7),
                            fontSize: isArabic ? 13.sp : 14.sp,
                            fontFamily: 'Tajawal',
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: _getCardColor(context),
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20.r,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Email Display
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                            decoration: BoxDecoration(
                              color: _getCardColor(context).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: _getTextColor(context).withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (!isArabic)
                                  Icon(
                                    Icons.email_outlined,
                                    color: _getTextColor(context).withOpacity(0.6),
                                    size: 20.sp,
                                  ),
                                if (!isArabic) SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    _email.text,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      color: _getTextColor(context).withOpacity(0.8),
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                                if (isArabic) SizedBox(width: 12.w),
                                if (isArabic)
                                  Icon(
                                    Icons.email_outlined,
                                    color: _getTextColor(context).withOpacity(0.6),
                                    size: 20.sp,
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Old Password
                          SizedBox(
                            width: double.infinity,
                            child: TextFormField(
                              controller: _oldPasswordController,
                              obscureText: !_showOldPassword,
                              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                              style: TextStyle(
                                color: _getTextColor(context),
                                fontSize: 14.sp,
                                fontFamily: 'Tajawal',
                              ),
                              decoration: _getTextFieldDecoration(
                                label: AppLocalizations.of(context)!.translate('old_password'),
                                hint: AppLocalizations.of(context)!.translate('enter_old_password'),
                                prefixIcon: Icons.lock_clock,
                                suffixIcon: _buildPasswordVisibilityButton(
                                  _showOldPassword,
                                      () => setState(() => _showOldPassword = !_showOldPassword),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return AppLocalizations.of(context)!.translate('old_password_required');
                                }
                                if (value.length < 6) {
                                  return AppLocalizations.of(context)!.translate('password_min_length');
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // New Password
                          SizedBox(
                            width: double.infinity,
                            child: TextFormField(
                              controller: _newPasswordController,
                              obscureText: !_showNewPassword,
                              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                              style: TextStyle(
                                color: _getTextColor(context),
                                fontSize: 14.sp,
                                fontFamily: 'Tajawal',
                              ),
                              decoration: _getTextFieldDecoration(
                                label: AppLocalizations.of(context)!.translate('new_password'),
                                hint: AppLocalizations.of(context)!.translate('enter_new_password'),
                                prefixIcon: Icons.lock_outline,
                                suffixIcon: _buildPasswordVisibilityButton(
                                  _showNewPassword,
                                      () => setState(() => _showNewPassword = !_showNewPassword),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return AppLocalizations.of(context)!.translate('new_password_required');
                                }
                                if (value.length < 6) {
                                  return AppLocalizations.of(context)!.translate('password_min_length');
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Confirm Password
                          SizedBox(
                            width: double.infinity,
                            child: TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: !_showConfirmPassword,
                              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                              style: TextStyle(
                                color: _getTextColor(context),
                                fontSize: 14.sp,
                                fontFamily: 'Tajawal',
                              ),
                              decoration: _getTextFieldDecoration(
                                label: AppLocalizations.of(context)!.translate('confirm_password'),
                                hint: AppLocalizations.of(context)!.translate('re_enter_new_password'),
                                prefixIcon: Icons.lock_reset,
                                suffixIcon: _buildPasswordVisibilityButton(
                                  _showConfirmPassword,
                                      () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return AppLocalizations.of(context)!.translate('confirm_password_required');
                                }
                                if (value != _newPasswordController.text) {
                                  return AppLocalizations.of(context)!.translate('passwords_not_match');
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Password Requirements
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.2),
                                width: 1.w,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (!isArabic)
                                      Icon(
                                        Icons.info_outline_rounded,
                                        color: AppColors.primaryColor,
                                        size: 18.sp,
                                      ),
                                    if (!isArabic) SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        AppLocalizations.of(context)!.translate('password_requirements'),
                                        style: TextStyle(
                                          fontSize: isArabic ? 13.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: _getTextColor(context),
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                                    ),
                                    if (isArabic) SizedBox(width: 8.w),
                                    if (isArabic)
                                      Icon(
                                        Icons.info_outline_rounded,
                                        color: AppColors.primaryColor,
                                        size: 18.sp,
                                      ),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  '• ${AppLocalizations.of(context)!.translate('minimum_6_characters')}\n• ${AppLocalizations.of(context)!.translate('different_from_old')}',
                                  style: TextStyle(
                                    fontSize: isArabic ? 11.sp : 12.sp,
                                    color: _getTextColor(context).withOpacity(0.7),
                                    fontFamily: 'Tajawal',
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 32.h),

                          // Update Button
                          SizedBox(
                            width: double.infinity,
                            child: _buildCustomButton(),
                          ).animate().scale(duration: 400.ms).fadeIn(),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Help Text
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          AppLocalizations.of(context)!.translate('password_change_warning'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _getTextColor(context).withOpacity(0.6),
                            fontSize: isArabic ? 11.sp : 12.sp,
                            fontFamily: 'Tajawal',
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}