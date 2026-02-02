// lib/features/auth/presentation/views/widgets/LoginWidgets.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';

class LoginFormContainer extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> formSlideAnimation;
  final Animation<double> formOpacityAnimation;
  final bool isKeyboardVisible;
  final Widget child;

  const LoginFormContainer({
    Key? key,
    required this.animationController,
    required this.formSlideAnimation,
    required this.formOpacityAnimation,
    required this.isKeyboardVisible,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1.0), // يبدأ من أسفل الشاشة بالكامل
        end: const Offset(0, 0), // ينتهي في مكانه الطبيعي
      ).animate(
        CurvedAnimation(
          parent: animationController,
          curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
        ),
      ),
      child: FadeTransition(
        opacity: formOpacityAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Provider.of<AppThemeProvider>(context).isDarkMode
                ? AppColors.darkSurface
                : Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(40.r),
            ),
            boxShadow: [
              BoxShadow(
                color: Provider.of<AppThemeProvider>(context).isDarkMode
                    ? Colors.black.withOpacity(0.8)
                    : Colors.black.withOpacity(0.2),
                blurRadius: 50.r,
                offset: const Offset(0, -20),
                spreadRadius: -15,
              ),
              BoxShadow(
                color: (Provider.of<AppThemeProvider>(context).isDarkMode
                    ? AppColors.darkPrimaryColor
                    : AppColors.primaryColor)
                    .withOpacity(
                    Provider.of<AppThemeProvider>(context).isDarkMode
                        ? 0.1
                        : 0.08),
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
          child: SingleChildScrollView(child: child),
        ),
      ),
    );
  }
}