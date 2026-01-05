import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:provider/provider.dart';

class ChatListHeader extends StatelessWidget {
  final double scrollOffset;
  final VoidCallback onShowConnectedPeople;

  const ChatListHeader({
    super.key,
    required this.scrollOffset,
    required this.onShowConnectedPeople,
  });

  String _getLocalizedString(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final parallaxOffset = scrollOffset * 0.5;

    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [
              AppColors.darkSurface.withOpacity(0.9),
              AppColors.darkBackground.withOpacity(0.7),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.9),
              AppColors.secondaryColor.withOpacity(0.7),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: (themeProvider.isDarkMode
                  ? AppColors.darkSurface.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.3)),
              blurRadius: 20.r,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getLocalizedString(context, 'messages'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms),
                Container(
                  decoration: BoxDecoration(
                    color: (themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(
                      color: (themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3)),
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.people_alt_rounded,
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText
                          : Colors.white,
                      size: 20.sp,
                    ),
                    tooltip: _getLocalizedString(context, 'all_connected_people'),
                    onPressed: onShowConnectedPeople,
                  ),
                ).animate().scale(duration: 600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}