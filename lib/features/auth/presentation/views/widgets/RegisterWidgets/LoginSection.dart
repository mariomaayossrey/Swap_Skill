import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import 'LoginButton.dart';

class LoginSection extends StatelessWidget {
  const LoginSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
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
    );
  }
}