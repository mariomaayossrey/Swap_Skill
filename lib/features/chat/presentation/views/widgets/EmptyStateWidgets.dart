import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:provider/provider.dart';

class ChatListEmptyState extends StatelessWidget {
  final VoidCallback onExplorePeople;

  const ChatListEmptyState({
    super.key,
    required this.onExplorePeople,
  });

  String _getLocalizedString(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? '**$key**';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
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
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150.r,
                height: 150.r,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(themeProvider.isDarkMode ? 0.1 : 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(themeProvider.isDarkMode ? 0.2 : 0.2),
                    width: 2.w,
                  ),
                ),
                child: Icon(
                  Icons.forum_outlined,
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  size: 60.sp,
                ),
              ).animate().scale(duration: 800.ms),
              SizedBox(height: 30.h),
              Text(
                _getLocalizedString(context, 'no_messages_yet'),
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15.h),
              Text(
                _getLocalizedString(context, 'start_conversations'),
                style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.7)
                      : Colors.white70,
                  fontSize: 16.sp,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30.h),
              ElevatedButton(
                onPressed: onExplorePeople,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.isDarkMode
                      ? AppColors.darkCard
                      : Colors.white,
                  foregroundColor: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : AppColors.primaryColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: 30.w,
                    vertical: 15.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  _getLocalizedString(context, 'explore_people'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}