import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemTapped;
  final double opacity;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemTapped,
    required this.opacity,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<AppThemeProvider>();
    final isDarkMode = themeProvider.isDarkMode;

    return AnimatedOpacity(
      opacity: widget.opacity,
      duration: 300.ms,
      child: Container(
        margin: EdgeInsets.fromLTRB(
          16.w,
          8.h,
          16.w,
          16.h + MediaQuery.of(context).padding.bottom,
        ),
        height: 70.h,
        decoration: BoxDecoration(
          color: isDarkMode
              ? AppColors.darkCard.withOpacity(0.95)
              : Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.2),
              blurRadius: 20.r,
              spreadRadius: 2.r,
              offset: Offset(0, 5.h),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? AppColors.darkSurface.withOpacity(0.5)
                : Colors.white.withOpacity(0.5),
            width: 1.w,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildEnhancedNavItem(
              index: 0,
              icon: Icons.settings,
              labelKey: 'setting',
              isActive: widget.currentIndex == 0,
            ),
            _buildEnhancedNavItem(
              index: 1,
              icon: Icons.home_rounded,
              labelKey: 'home',
              isActive: widget.currentIndex == 1,
            ),
            _buildEnhancedNavItem(
              index: 2,
              icon: Icons.explore_rounded,
              labelKey: 'explore',
              isActive: widget.currentIndex == 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedNavItem({
    required int index,
    required IconData icon,
    required String labelKey,
    required bool isActive,
  }) {
    final themeProvider = context.watch<AppThemeProvider>();
    final isDarkMode = themeProvider.isDarkMode;
    final label = AppLocalizations.of(context)!.translate(labelKey);

    return GestureDetector(
      onTap: () => widget.onItemTapped(index),
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          gradient: isActive
              ? (isDarkMode
              ? const LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkCard],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.secondaryColor
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ))
              : null,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.4)
                  : AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 12.r,
              offset: Offset(0, 4.h),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22.sp,
              color: isActive
                  ? Colors.white
                  : (isDarkMode
                  ? AppColors.darkText.withOpacity(0.7)
                  : Colors.grey.shade600),
            ),
            if (isActive) ...[
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ).animate().scale(
        duration: 300.ms,
        curve: Curves.elasticOut,
      ),
    );
  }
}
