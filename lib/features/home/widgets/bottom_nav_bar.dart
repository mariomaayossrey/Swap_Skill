import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
  double _getMobileWidth(BuildContext context, {double percentage = 1.0}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  double _getMobileHeight(BuildContext context, {double percentage = 0.1}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  double _getMobileFontSize(BuildContext context, {double baseSize = 14}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobileIconSize(BuildContext context, {double baseSize = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobilePadding(BuildContext context, {double basePadding = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return basePadding * 0.8;
    if (screenWidth < 400) return basePadding * 0.9;
    return basePadding;
  }

  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) =>
      MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return AnimatedOpacity(
      opacity: widget.opacity,
      duration: 300.ms,
      child: Container(
        margin: EdgeInsets.fromLTRB(
          _getMobilePadding(context, basePadding: 16),
          8,
          _getMobilePadding(context, basePadding: 16),
          16 + MediaQuery.of(context).padding.bottom,
        ),
        height: isSmallMobile ? 65 : 70,
        decoration: BoxDecoration(
          color: isDarkMode
              ? AppColors.darkCard.withOpacity(0.95)
              : Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? AppColors.darkSurface.withOpacity(0.5)
                : Colors.white.withOpacity(0.5),
            width: 1,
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
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isSmallMobile = _isSmallMobile(context);
    final label = AppLocalizations.of(context)!.translate(labelKey);

    return GestureDetector(
      onTap: () => widget.onItemTapped(index),
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSmallMobile ? 14 : 16,
          vertical: isSmallMobile ? 10 : 12,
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
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ))
              : null,
          borderRadius: BorderRadius.circular(15),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.4)
                  : AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: _getMobileIconSize(context, baseSize: 22),
              color: isActive
                  ? Colors.white
                  : (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey.shade600),
            ),
            if (isActive) ...[
              SizedBox(width: isSmallMobile ? 4 : 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _getMobileFontSize(context, baseSize: 12),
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