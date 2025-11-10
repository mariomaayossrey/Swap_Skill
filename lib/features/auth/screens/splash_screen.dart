import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Animation
                Image.asset(
                  'assets/images/Logo_removeback.png',
                  width: 150,
                  height: 150,
                )
                    .animate()
                    .scale(duration: 800.ms, curve: Curves.easeOutBack)
                    .fadeIn(duration: 800.ms),

                const SizedBox(height: 20),

                // Text Animation - Using localized text
                Text(
                  AppLocalizations.of(context)!.translate('slogan'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontFamily: 'Cursive',
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3, duration: 600.ms),

                const SizedBox(height: 10),

                // Tagline Animation - Using localized text
                Text(
                  AppLocalizations.of(context)!.translate('tagline'),
                  style: TextStyle(
                    fontSize: 14,
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.8) : AppColors.white,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Cursive',
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(duration: 800.ms)
                    .slideY(begin: 0.2, duration: 800.ms),

                const SizedBox(height: 40),

                // Loading Indicator with localized text
                Column(
                  children: [
                    CircularProgressIndicator(
                      color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.white,
                    )
                        .animate()
                        .fadeIn(duration: 400.ms),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.translate('loading'),
                      style: TextStyle(
                          fontSize: 14,
                          color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.white,
                          fontFamily: 'Cursive',
                          fontWeight: FontWeight.bold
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
    );
  }
}