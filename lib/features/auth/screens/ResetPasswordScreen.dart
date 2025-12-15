import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/widgets/custom_button.dart';
import 'package:swapskill/widgets/custom_text_field.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _showPassword = false;
  bool _showOldPassword = false;

  // Check for small screens
  bool get _isSmallScreen => 1.sw < 400;

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
  }

  Color _getCardColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkCard : Colors.white;
  }

  // Main reset password function
  void _resetPassword() async {
    if (_formKey.currentState!.validate()) {
      // Check if new password is same as old password
      if (_newPasswordController.text == _oldPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.translate('same_as_old_password'),
              style: TextStyle(fontFamily: 'Tajawal'),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        // First, try to authenticate user with old password
        final email = widget.email;

        // Create a credential with email and old password
        final credential = EmailAuthProvider.credential(
          email: email,
          password: _oldPasswordController.text,
        );

        // Try to sign in to verify old password is correct
        await FirebaseAuth.instance.signInWithCredential(credential);

        // If successful, get current user
        final user = FirebaseAuth.instance.currentUser;

        if (user != null) {
          // Update password
          await user.updatePassword(_newPasswordController.text);

          // Sign out after password change for security
          await FirebaseAuth.instance.signOut();

          // Success message
          _showSuccessMessage();
        }
      } on FirebaseAuthException catch (authError) {
        setState(() {
          _isLoading = false;
        });

        String message = '';
        if (authError.code == 'wrong-password' || authError.code == 'user-not-found' || authError.code == 'invalid-credential') {
          // Old password is wrong or user not found
          message = AppLocalizations.of(context)!.translate('wrong_old_password');
        } else if (authError.code == 'weak-password') {
          message = AppLocalizations.of(context)!.translate('weak_password');
        } else if (authError.code == 'requires-recent-login') {
          message = AppLocalizations.of(context)!.translate('recent_login_required');
        } else {
          message = authError.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: TextStyle(fontFamily: 'Tajawal'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
          ),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.translate('something_went_wrong'),
              style: TextStyle(fontFamily: 'Tajawal'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
          ),
        );
      }
    }
  }

  void _showSuccessMessage() {
    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.translate('password_reset_success'),
          style: TextStyle(fontFamily: 'Tajawal'),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
      ),
    );

    // Navigate back to login after success
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.popUntil(context, (route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Scaffold(
      body: Container(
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
            padding: EdgeInsets.symmetric(
              horizontal: screenSize ? 24.w : 32.w,
              vertical: 20.h,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Back Button
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: _getCardColor(context).withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: _getTextColor(context),
                            size: screenSize ? 20.w : 24.w,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenSize ? 16.h : 20.h),

                  // Key Icon
                  Container(
                    width: screenSize ? 80.w : 100.w,
                    height: screenSize ? 80.w : 100.w,
                    decoration: BoxDecoration(
                      color: _getCardColor(context).withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _getTextColor(context).withOpacity(0.3),
                        width: 2.w,
                      ),
                    ),
                    child: Icon(
                      Icons.vpn_key_rounded,
                      color: _getTextColor(context),
                      size: screenSize ? 30.w : 40.w,
                    ),
                  ).animate().scale(duration: 500.ms).fadeIn(),
                  SizedBox(height: screenSize ? 24.h : 32.h),

                  // Title
                  Text(
                    AppLocalizations.of(context)!.translate('reset_password'),
                    style: TextStyle(
                      color: _getTextColor(context),
                      fontSize: screenSize ? 22.sp : 28.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal',
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                  SizedBox(height: screenSize ? 8.h : 12.h),

                  // Email display
                  Text(
                    widget.email,
                    style: AppStyles.bodySmall.copyWith(
                      color: _getTextColor(context).withOpacity(0.7),
                      fontSize: screenSize ? 12.sp : 14.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  SizedBox(height: screenSize ? 32.h : 40.h),

                  // Card
                  Container(
                    padding: EdgeInsets.all(screenSize ? 20.w : 24.w),
                    decoration: BoxDecoration(
                      color: _getCardColor(context),
                      borderRadius: BorderRadius.circular(screenSize ? 18.r : 24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    constraints: BoxConstraints(
                      maxWidth: screenSize ? 400.w : 500.w,
                    ),
                    child: Column(
                      children: [
                        // Old Password (required for verification)
                        CustomTextField(
                          label: AppLocalizations.of(context)!.translate('old_password'),
                          prefixIcon: Icons.lock_clock,
                          controller: _oldPasswordController,
                          obscureText: !_showOldPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showOldPassword ? Icons.visibility_off : Icons.visibility,
                              color: _getTextColor(context).withOpacity(0.5),
                            ),
                            onPressed: () {
                              setState(() {
                                _showOldPassword = !_showOldPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .translate('old_password_required');
                            }
                            if (value.length < 6) {
                              return AppLocalizations.of(context)!
                                  .translate('password_min_length');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: screenSize ? 16.h : 20.h),

                        // New Password
                        CustomTextField(
                          label: AppLocalizations.of(context)!.translate('new_password'),
                          prefixIcon: Icons.lock_outline,
                          controller: _newPasswordController,
                          obscureText: !_showPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility_off : Icons.visibility,
                              color: _getTextColor(context).withOpacity(0.5),
                            ),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .translate('new_password_required');
                            }
                            if (value.length < 6) {
                              return AppLocalizations.of(context)!
                                  .translate('password_min_length');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: screenSize ? 16.h : 20.h),

                        // Confirm Password
                        CustomTextField(
                          label: AppLocalizations.of(context)!.translate('confirm_password'),
                          prefixIcon: Icons.lock_reset,
                          controller: _confirmPasswordController,
                          obscureText: !_showPassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .translate('confirm_password_required');
                            }
                            if (value != _newPasswordController.text) {
                              return AppLocalizations.of(context)!
                                  .translate('passwords_not_match');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: screenSize ? 24.h : 32.h),

                        // Information message
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: AppColors.primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.primaryColor,
                                size: 18.w,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!.translate('password_change_warning'),
                                  style: AppStyles.bodySmall.copyWith(
                                    color: _getTextColor(context).withOpacity(0.8),
                                    fontSize: 12.sp,
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: screenSize ? 24.h : 32.h),

                        // Reset Password Button
                        CustomButton(
                          text: AppLocalizations.of(context)!.translate('update_password'),
                          onPressed: _isLoading ? null : _resetPassword,
                          isLoading: _isLoading,
                        ).animate().scale(duration: 400.ms).fadeIn(),
                      ],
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
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}