import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../RegisterWidgets/LoginButton.dart';

class LoginSection extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> signUpButtonAnimation;

  const LoginSection({
    Key? key,
    required this.animationController,
    required this.signUpButtonAnimation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final signUpValue = signUpButtonAnimation.value;
        final safeSignUpValue = signUpValue.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 40.h * (1 - safeSignUpValue)),
          child: Opacity(
            opacity: safeSignUpValue,
            child: child,
          ),
        );
      },
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          return Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8.w,
              children: [
                Text(
                  AppLocalizations.of(context)!.translate('already_have_account') ?? "Already have an account?",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.8)
                        : AppColors.darkBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                LoginButton(themeProvider: themeProvider),
              ],
            ),
          );
        },
      ),
    );
  }
}