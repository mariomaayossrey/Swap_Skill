import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';

import '../../../core/providers/theme_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Check for small screens
  bool get _isSmallScreen => 1.sw < 400;

  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  void _navigateToLogin() {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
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
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenSize ? 20.w : 40.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo Animation
                  Image.asset(
                    'assets/images/Logo_removeback.png',
                    width: screenSize ? 120.w : 150.w,
                    height: screenSize ? 120.w : 150.w,
                    color: themeProvider.isDarkMode ? Colors.white : null,
                  )
                      .animate()
                      .scale(duration: 800.ms, curve: Curves.easeOutBack)
                      .fadeIn(duration: 800.ms),

                  SizedBox(height: screenSize ? 16.h : 20.h),

                  // Slogan Animation - Using localized text
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenSize ? 20.w : 40.w),
                    child: Text(
                      AppLocalizations.of(context)!.translate('slogan'),
                      style: TextStyle(
                        fontSize: screenSize ? 16.sp : 18.sp,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                        fontFamily: 'Tajawal',
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, duration: 600.ms),
                  ),

                  SizedBox(height: screenSize ? 8.h : 10.h),

                  // Tagline Animation - Using localized text
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenSize ? 16.w : 32.w),
                    child: Text(
                      AppLocalizations.of(context)!.translate('tagline'),
                      style: TextStyle(
                        fontSize: screenSize ? 12.sp : 14.sp,
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.8)
                            : AppColors.white,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Tajawal',
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.2, duration: 800.ms),
                  ),

                  SizedBox(height: screenSize ? 32.h : 40.h),

                  // Loading Indicator with localized text
                  Column(
                    children: [
                      SizedBox(
                        width: screenSize ? 30.w : 40.w,
                        height: screenSize ? 30.w : 40.w,
                        child: CircularProgressIndicator(
                          color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.white,
                          strokeWidth: 3.w,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms),
                      ),
                      SizedBox(height: screenSize ? 16.h : 20.h),
                      Text(
                        AppLocalizations.of(context)!.translate('loading'),
                        style: TextStyle(
                          fontSize: screenSize ? 12.sp : 14.sp,
                          color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.white,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 600.ms),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}