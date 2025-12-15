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

// Import the ResetPasswordScreen
import 'ResetPasswordScreen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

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

  void _resetPassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final email = _emailController.text.trim();

        // Check if email exists by trying to send password reset email
        // If email doesn't exist, Firebase will throw an error
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

        // If email was sent successfully, navigate to reset screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(email: email),
          ),
        );

        setState(() {
          _isLoading = false;
        });

      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false;
        });

        String message = '';
        if (e.code == 'user-not-found') {
          message = AppLocalizations.of(context)!.translate('email_not_found');
        } else if (e.code == 'invalid-email') {
          message = AppLocalizations.of(context)!.translate('email_invalid');
        } else if (e.code == 'missing-android-pkg-name' ||
            e.code == 'missing-continue-uri' ||
            e.code == 'missing-ios-bundle-id' ||
            e.code == 'invalid-continue-uri' ||
            e.code == 'unauthorized-continue-uri') {
          // These are configuration errors, show generic message
          message = AppLocalizations.of(context)!.translate('reset_email_error');
        } else {
          message = e.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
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

                  // Lock Icon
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
                      Icons.lock_reset_rounded,
                      color: _getTextColor(context),
                      size: screenSize ? 30.w : 40.w,
                    ),
                  ).animate().scale(duration: 500.ms).fadeIn(),
                  SizedBox(height: screenSize ? 24.h : 32.h),

                  // Title
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenSize ? 20.w : 40.w),
                    child: Text(
                      AppLocalizations.of(context)!.translate('forgot_password'),
                      style: TextStyle(
                        color: _getTextColor(context),
                        fontSize: screenSize ? 22.sp : 28.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                  SizedBox(height: screenSize ? 12.h : 16.h),

                  // Description
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenSize ? 16.w : 32.w),
                    child: Text(
                      AppLocalizations.of(context)!.translate('reset_password_description'),
                      style: AppStyles.bodySmall.copyWith(
                        color: _getTextColor(context).withOpacity(0.8),
                        fontSize: screenSize ? 13.sp : 15.sp,
                        fontFamily: 'Tajawal',
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn(duration: 500.ms),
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
                        CustomTextField(
                          label: AppLocalizations.of(context)!.translate('email'),
                          prefixIcon: Icons.email_outlined,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .translate('email_required');
                            }
                            if (!value.contains('@')) {
                              return AppLocalizations.of(context)!
                                  .translate('email_invalid');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: screenSize ? 24.h : 32.h),

                        // Reset Password Button
                        CustomButton(
                          text: AppLocalizations.of(context)!.translate('reset_password'),
                          onPressed: _isLoading ? null : _resetPassword,
                          isLoading: _isLoading,
                        ).animate().scale(duration: 400.ms).fadeIn(),

                        SizedBox(height: screenSize ? 20.h : 24.h),

                        // Back to Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.translate('remember_password'),
                              style: TextStyle(
                                fontSize: screenSize ? 12.sp : 14.sp,
                                color: _getTextColor(context).withOpacity(0.7),
                                fontFamily: 'Tajawal',
                              ),
                            ),
                            SizedBox(width: screenSize ? 4.w : 6.w),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text(
                                AppLocalizations.of(context)!.translate('back_to_login'),
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: screenSize ? 12.sp : 14.sp,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Bottom padding for better scrolling
                  SizedBox(height: screenSize ? 20.h : 24.h),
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
    _emailController.dispose();
    super.dispose();
  }
}