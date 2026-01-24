import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';


class LoginFormContainer extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> formSlideAnimation;
  final Animation<double> formOpacityAnimation;
  final double screenHeight;
  final bool isKeyboardVisible;
  final Widget child;

  const LoginFormContainer({
    Key? key,
    required this.animationController,
    required this.formSlideAnimation,
    required this.formOpacityAnimation,
    required this.screenHeight,
    required this.isKeyboardVisible,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, childWidget) {
        final slideValue = formSlideAnimation.value;
        final opacityValue = formOpacityAnimation.value;

        final safeSlideValue = slideValue.clamp(0.0, 1.0);
        final safeOpacityValue = opacityValue.clamp(0.0, 1.0);

        final translateY = screenHeight * safeSlideValue;

        return Transform.translate(
          offset: Offset(0, translateY),
          child: Opacity(
            opacity: safeOpacityValue,
            child: childWidget,
          ),
        );
      },
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(40.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: themeProvider.isDarkMode
                      ? Colors.black.withOpacity(0.8)
                      : Colors.black.withOpacity(0.2),
                  blurRadius: 50.r,
                  offset: const Offset(0, -20),
                  spreadRadius: -15,
                ),
                BoxShadow(
                  color: (themeProvider.isDarkMode
                      ? AppColors.darkPrimaryColor
                      : AppColors.primaryColor)
                      .withOpacity(themeProvider.isDarkMode ? 0.1 : 0.08),
                  blurRadius: 30.r,
                  spreadRadius: 2.r,
                ),
              ],
            ),
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: 28.h,
              bottom: 28.h + (isKeyboardVisible ? 20.h : 0),
            ),
            child: child,
          );
        },
      ),
    );
  }
}
