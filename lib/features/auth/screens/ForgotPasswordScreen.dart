import 'package:awesome_dialog/awesome_dialog.dart';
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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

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
        await FirebaseAuth.instance.sendPasswordResetEmail(
          email: _emailController.text.trim(),
        );

        setState(() {
          _isLoading = false;
        });

        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.scale,
          title: AppLocalizations.of(context)!.translate('success'),
          desc: AppLocalizations.of(context)!.translate('reset_link_sent'),
          btnOkOnPress: () {},
          btnOkColor: Colors.green,
          dismissOnTouchOutside: true,
        ).show();

        // Navigate back after success
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context);
        });

      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false;
        });

        String title = '';
        String message = '';
        DialogType dialogType = DialogType.error;

        if (e.code == 'user-not-found') {
          title = AppLocalizations.of(context)!.translate('email_not_found');
          message = AppLocalizations.of(context)!.translate('email_not_found');
        } else if (e.code == 'invalid-email') {
          title = AppLocalizations.of(context)!.translate('email_invalid');
          message = AppLocalizations.of(context)!.translate('email_invalid');
        } else if (e.code == 'network-request-failed') {
          title = AppLocalizations.of(context)!.translate('network_error');
          message = AppLocalizations.of(context)!.translate('network_error');
        } else if (e.code == 'too-many-requests') {
          title = AppLocalizations.of(context)!.translate('too_many_attempts');
          message = AppLocalizations.of(context)!.translate('too_many_attempts');
        } else {
          title = AppLocalizations.of(context)!.translate('error');
          message = e.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
        }

        // Show AwesomeDialog for error
        AwesomeDialog(
          context: context,
          dialogType: dialogType,
          animType: AnimType.scale,
          title: title,
          desc: message,
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
          dismissOnTouchOutside: true,
        ).show();
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        // Show generic error dialog
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.scale,
          title: AppLocalizations.of(context)!.translate('error'),
          desc: AppLocalizations.of(context)!.translate('something_went_wrong'),
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
          dismissOnTouchOutside: true,
        ).show();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Auto-focus email field after a short delay
    Future.delayed(300.ms, () {
      if (mounted) {
        // Focus will be handled automatically by the text field
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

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
            stops: const [0.0, 0.6],
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.6],
          ),
        ),
        child: SafeArea(
          minimum: EdgeInsets.all(10.w),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Back Button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _getCardColor(context).withOpacity(0.3),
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
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: _getTextColor(context),
                                size: 24.sp,
                              ),
                              onPressed: () => Navigator.pop(context),
                              splashRadius: 24,
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.2, end: 0, duration: 400.ms),

                        SizedBox(height: 20.h),

                        // Hero Icon Section
                        Column(
                          children: [
                            // Animated icon container
                            Container(
                              width: 100.w,
                              height: 100.h,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _getCardColor(context).withOpacity(0.3),
                                    _getCardColor(context).withOpacity(0.1),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _getTextColor(context).withOpacity(0.15),
                                  width: 2.w,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _getTextColor(context).withOpacity(0.1),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.lock_reset_rounded,
                                color: _getTextColor(context),
                                size: 45.sp,
                              ),
                            )
                                .animate()
                                .scale(
                              duration: 600.ms,
                              curve: Curves.elasticOut,
                            )
                                .shake(
                              hz: 2,
                              curve: Curves.easeInOut,
                              delay: 300.ms,
                            ),

                            SizedBox(height: 30.h),

                            // Title
                            Text(
                              AppLocalizations.of(context)!.translate('forget_password'),
                              style: TextStyle(
                                color: _getTextColor(context),
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Tajawal',
                                letterSpacing: -0.5,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fadeIn(duration: 500.ms)
                                .slideY(begin: -0.1, end: 0, duration: 500.ms),

                            SizedBox(height: 12.h),

                            // Description
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              child: Text(
                                AppLocalizations.of(context)!.translate('reset_password_description'),
                                style: AppStyles.bodySmall.copyWith(
                                  color: _getTextColor(context).withOpacity(0.75),
                                  fontSize: 14.sp,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 200.ms),
                          ],
                        ),

                        SizedBox(height: 40.h),

                        // Card
                        Container(
                          padding: EdgeInsets.all(24.sp),
                          decoration: BoxDecoration(
                            color: _getCardColor(context),
                            borderRadius: BorderRadius.circular(24.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(themeProvider.isDarkMode ? 0.3 : 0.15),
                                blurRadius: 25,
                                spreadRadius: -5,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(themeProvider.isDarkMode ? 0.05 : 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Email Field
                              CustomTextField(
                                label: AppLocalizations.of(context)!.translate('email'),
                                prefixIcon: Icons.email_outlined,
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return AppLocalizations.of(context)!.translate('email_required');
                                  }
                                  if (!value.contains('@')) {
                                    return AppLocalizations.of(context)!.translate('email_invalid');
                                  }
                                  return null;
                                },
                              )
                                  .animate()
                                  .fadeIn(duration: 400.ms)
                                  .slideY(begin: 0.1, end: 0, duration: 400.ms),

                              SizedBox(height: 40.h),

                              // Reset Password Button
                              AnimatedContainer(
                                duration: 300.ms,
                                child: CustomButton(
                                  text: AppLocalizations.of(context)!.translate('reset_password'),
                                  onPressed: _isLoading ? () {} : _resetPassword,
                                  isLoading: _isLoading,
                                  borderRadius: 14.r,
                                ),
                              )
                                  .animate()
                                  .scale(
                                duration: 500.ms,
                                delay: 100.ms,
                              )
                                  .fadeIn(duration: 500.ms),

                              SizedBox(height: 30.h),

                              // Improved Back to Login Section
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      color: Colors.transparent,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Remember Password Text
                                        Text(
                                          AppLocalizations.of(context)!.translate('remember_password'),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: _getTextColor(context).withOpacity(0.7),
                                            fontFamily: 'Tajawal',
                                            fontWeight: FontWeight.w400,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: 4.h),
                                        // Back to Login with Arrow
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.arrow_back_rounded,
                                              color: AppColors.primaryColor.withOpacity(0.9),
                                              size: 14.sp,
                                            ),
                                            SizedBox(width: 4.w),
                                            Text(
                                              AppLocalizations.of(context)!.translate('back_to_login'),
                                              style: TextStyle(
                                                color: AppColors.primaryColor,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14.sp,
                                                fontFamily: 'Tajawal',
                                                decoration: TextDecoration.underline,
                                                decorationThickness: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                                  .animate()
                                  .fadeIn(duration: 600.ms, delay: 300.ms)
                                  .scale(duration: 400.ms),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms)
                            .slideY(
                          begin: 0.2,
                          end: 0,
                          duration: 600.ms,
                          curve: Curves.easeOutCubic,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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