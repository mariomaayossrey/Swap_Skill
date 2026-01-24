// lib/features/auth/presentation/views/widgets/ForgotPasswordWidgets.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter/animation.dart';

import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/providers/theme_provider.dart';

// Helper Animation Widgets
class SlideInWidget extends StatelessWidget {
  final Widget child;
  final int delay;

  const SlideInWidget({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, 20.h * (1 - value)),
          child: Opacity(
            opacity: safeValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class FadeInWidget extends StatelessWidget {
  final Widget child;
  final int delay;

  const FadeInWidget({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeIn,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: safeValue,
          child: child,
        );
      },
      child: child,
    );
  }
}

// Header Widget
class ForgotPasswordHeader extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> headerAnimation;
  final Animation<double> backgroundFadeAnimation;

  const ForgotPasswordHeader({
    Key? key,
    required this.animationController,
    required this.headerAnimation,
    required this.backgroundFadeAnimation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final headerValue = headerAnimation.value;
        final fadeValue = backgroundFadeAnimation.value;

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 30.h * (1 - headerValue)),
          child: Opacity(
            opacity: safeFadeOpacity,
            child: Transform.scale(
              scale: 0.95 + (headerValue * 0.05),
              child: Opacity(
                opacity: safeHeaderOpacity,
                child: Column(
                  children: [
                    SizedBox(height: 70.h),

                    // Icon with premium styling
                    Transform.translate(
                      offset: Offset(0, -10.h * (1 - headerValue)),
                      child: Consumer<AppThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return Container(
                            width: 120.w,
                            height: 120.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  themeProvider.isDarkMode
                                      ? AppColors.darkPrimaryColor
                                      : AppColors.primaryColor,
                                  themeProvider.isDarkMode
                                      ? AppColors.darkSecondaryColor
                                      : AppColors.secondaryColor,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (themeProvider.isDarkMode
                                      ? AppColors.darkPrimaryColor
                                      : AppColors.primaryColor)
                                      .withOpacity(0.4),
                                  blurRadius: 30.r,
                                  spreadRadius: 3.r,
                                ),
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 15.r,
                                  spreadRadius: -8.r,
                                  offset: const Offset(3, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Container(
                                width: 100.w,
                                height: 100.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: themeProvider.isDarkMode
                                      ? AppColors.darkCard
                                      : Colors.white,
                                  gradient: themeProvider.isDarkMode
                                      ? LinearGradient(
                                    colors: [
                                      AppColors.darkCard,
                                      AppColors.darkSurface,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                      : LinearGradient(
                                    colors: [
                                      Colors.white,
                                      Colors.grey.shade50,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 20.r,
                                      offset: const Offset(0, 5),
                                    ),
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.15),
                                      blurRadius: 10.r,
                                      spreadRadius: -3.r,
                                      offset: const Offset(-3, -3),
                                    ),
                                  ],
                                  border: Border.all(
                                    color: (themeProvider.isDarkMode
                                        ? AppColors.darkPrimaryColor
                                        : AppColors.primaryColor)
                                        .withOpacity(0.2),
                                    width: 2.r,
                                  ),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.lock_reset_rounded,
                                    size: 45.sp,
                                    color: themeProvider.isDarkMode
                                        ? AppColors.darkPrimaryColor
                                        : AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Title
                    FadeInWidget(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
                        child: Consumer<AppThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Column(
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.translate('forget_password'),
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 15.r,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppLocalizations.of(context)!.translate('reset_password_description'),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.3,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Reset Password Button
class ResetPasswordButton extends StatelessWidget {
  final bool isLoading;
  final AppThemeProvider themeProvider;
  final VoidCallback onPressed;

  const ResetPasswordButton({
    Key? key,
    required this.isLoading,
    required this.themeProvider,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: isLoading ? SystemMouseCursors.wait : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: isLoading ? null : onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          height: 56.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            gradient: LinearGradient(
              colors: isLoading
                  ? [
                Colors.grey.shade400,
                Colors.grey.shade500,
              ]
                  : [
                themeProvider.isDarkMode ? Color(0xFF0A1929) : AppColors.primaryColor,
                themeProvider.isDarkMode ? Color(0xFF1E2F3C) : Color(0xFF5A9BC6),
                themeProvider.isDarkMode ? Color(0xFF2A3F54) : AppColors.secondaryColor,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              if (!isLoading)
                BoxShadow(
                  color: (themeProvider.isDarkMode
                      ? AppColors.darkPrimaryColor.withOpacity(0.5)
                      : AppColors.primaryColor.withOpacity(0.5)),
                  blurRadius: 15.r,
                  offset: const Offset(0, 8),
                  spreadRadius: 1.r,
                ),
            ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
              width: 26.w,
              height: 26.h,
              child: CircularProgressIndicator(
                strokeWidth: 3.0,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context)!.translate('reset_password'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.8,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4.r,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 20.sp,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Back to Login Button
class BackToLoginButton extends StatelessWidget {
  final VoidCallback onTap;
  final AppThemeProvider themeProvider;

  const BackToLoginButton({
    Key? key,
    required this.onTap,
    required this.themeProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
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
              Text(
                AppLocalizations.of(context)!.translate('remember_password'),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: textColor.withOpacity(0.7),
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6.h),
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
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}