import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import 'package:provider/provider.dart';


class ForgotPasswordButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ForgotPasswordButton({
    Key? key,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onPressed,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: [
                    (themeProvider.isDarkMode
                        ? AppColors.darkPrimaryColor
                        : AppColors.primaryColor)
                        .withOpacity(0.1),
                    (themeProvider.isDarkMode
                        ? AppColors.darkSecondaryColor
                        : AppColors.secondaryColor)
                        .withOpacity(0.1),
                  ],
                ),
                border: Border.all(
                  color: (themeProvider.isDarkMode
                      ? AppColors.darkPrimaryColor
                      : AppColors.primaryColor)
                      .withOpacity(0.2),
                  width: 1.r,
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.translate('forget_password') ??
                    'Forgot Password?',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkPrimaryColor
                      : AppColors.primaryColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
