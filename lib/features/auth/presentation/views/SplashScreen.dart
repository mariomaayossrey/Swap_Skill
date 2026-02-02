import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../BottomNavigation.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/theme_provider.dart';
import '../cubit/AuthCubit.dart';
import 'LoginScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _handleStartup();
  }

  Future<void> _handleStartup() async {
    try {
      // Keep the splash visible for the same duration as before while checking persisted login flag.
      final results = await Future.wait([
        Future.delayed(const Duration(seconds: 3)),
        _readLoggedInFlag(),
      ]);

      final bool isLoggedIn = results[1] as bool? ?? false;

      if (!mounted || _navigated) return;

      // If the stored flag says logged in, ask the AuthCubit to refresh current user state
      if (isLoggedIn) {
        try {
          // Call getCurrentUser but don't block indefinitely
          await context.read<AuthCubit>().getCurrentUser().timeout(
            const Duration(seconds: 5),
          );
        } catch (_) {
          // ignore timeout or errors — fallback handled below
        }
      }

      _navigated = true;

      if (isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const BottomNavigation(initialIndex: 0),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (e) {
      // On error, fallback to the Login screen.
      if (!mounted || _navigated) return;
      _navigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  Future<bool?> _readLoggedInFlag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // return null if key not present to allow fallback behavior
      if (!prefs.containsKey('isLoggedIn')) return false;
      return prefs.getBool('isLoggedIn');
    } catch (e) {
      print('Failed to read isLoggedIn from prefs: $e');
      return false;
    }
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
                      'assets/images/SwapSkill_Logo-removebg-preview.png',
                      width: 200,
                      height: 200,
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
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText
                            : AppColors.darkBlue,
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
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withAlpha((0.8 * 255).round())
                            : AppColors.white,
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
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText
                          : AppColors.white,
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.translate('loading'),
                      style: TextStyle(
                        fontSize: 14,
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText
                            : AppColors.white,
                        fontFamily: 'Cursive',
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(duration: 600.ms),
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
