import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/providers/theme_provider.dart';
import 'ForgotPasswordWidgets.dart';

class OrDividerWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FadeInWidget(
      delay: 400,
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          return Row(
            children: [
              Expanded(
                child: Divider(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.25)
                      : AppColors.darkBlue.withOpacity(0.25),
                  thickness: 1.5,
                  endIndent: 10.w,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  AppLocalizations.of(context)!.translate('or_continue_with') ??
                      'Or continue with',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.6)
                        : AppColors.darkBlue.withOpacity(0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.25)
                      : AppColors.darkBlue.withOpacity(0.25),
                  thickness: 1.5,
                  indent: 10.w,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
