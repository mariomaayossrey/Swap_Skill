import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:provider/provider.dart';

class ChatListLoadingState extends StatelessWidget {
  const ChatListLoadingState({super.key});

  String _getLocalizedString(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? '**$key**';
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(
                  gradient: themeProvider.isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: (themeProvider.isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.3)),
                      blurRadius: 15.r,
                      spreadRadius: 2.r,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chat_rounded,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : AppColors.primaryColor,
                  size: 40.sp,
                ),
              )
                  .animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              )
                  .scale(duration: 1500.ms, curve: Curves.elasticOut),
              SizedBox(height: 30.h),
              Text(
                _getLocalizedString(context, 'loading_conversations'),
                style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 15.h),
              SizedBox(
                width: 200.w,
                child: LinearProgressIndicator(
                  backgroundColor: (themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.2)
                      : Colors.white.withOpacity(0.2)),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.8)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatScreenLoadingState extends StatelessWidget {
  const ChatScreenLoadingState({super.key});

  String _getLocalizedString(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? '**$key**';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: themeProvider.isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(themeProvider.isDarkMode ? 0.1 : 0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chat_bubble_rounded,
                  color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                _getLocalizedString(context, 'loading_conversations'),
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withOpacity(themeProvider.isDarkMode ? 0.2 : 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(themeProvider.isDarkMode ? 0.8 : 0.8),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}