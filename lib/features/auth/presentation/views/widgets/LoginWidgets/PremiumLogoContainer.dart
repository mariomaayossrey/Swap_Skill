import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';


class PremiumLogoContainer extends StatelessWidget {
  final bool isKeyboardVisible;
  final double logoSize;
  final AppThemeProvider themeProvider;
  final double glowIntensity;

  const PremiumLogoContainer({
    Key? key,
    required this.isKeyboardVisible,
    required this.logoSize,
    required this.themeProvider,
    required this.glowIntensity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayLogoSize = isKeyboardVisible ? logoSize * 0.9 : logoSize;

    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: displayLogoSize * 1.1,
          height: displayLogoSize * 1.1,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                (themeProvider.isDarkMode
                    ? AppColors.darkPrimaryColor
                    : AppColors.primaryColor)
                    .withOpacity(0.2 * glowIntensity),
                Colors.transparent,
              ],
              stops: [0.1, 0.9],
            ),
          ),
        ),

        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: displayLogoSize,
          height: displayLogoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                (themeProvider.isDarkMode
                    ? AppColors.darkPrimaryColor
                    : AppColors.primaryColor)
                    .withOpacity(0.6),
                (themeProvider.isDarkMode
                    ? AppColors.darkSecondaryColor
                    : AppColors.secondaryColor)
                    .withOpacity(0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: (themeProvider.isDarkMode
                    ? AppColors.darkPrimaryColor
                    : AppColors.primaryColor)
                    .withOpacity(0.3),
                blurRadius: 30.r,
                spreadRadius: 3.r,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15.r,
                spreadRadius: -8.r,
                offset: const Offset(3, 3),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 10.r,
                spreadRadius: -3.r,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: displayLogoSize * 0.9,
              height: displayLogoSize * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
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
                child: Container(
                  width: displayLogoSize * 0.98,
                  height: displayLogoSize * 0.98,
                  padding: EdgeInsets.all(displayLogoSize * 0.15),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Image.asset(
                    'assets/images/SwapSkill_Logo-removebg-preview.png',
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
