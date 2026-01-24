import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';


class RememberMeCheckbox extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool> onChanged;

  const RememberMeCheckbox({
    Key? key,
    required this.rememberMe,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return GestureDetector(
          onTap: () {
            onChanged(!rememberMe);
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              padding: EdgeInsets.all(8.r),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      color: rememberMe
                          ? (themeProvider.isDarkMode
                          ? AppColors.darkPrimaryColor
                          : AppColors.primaryColor)
                          : Colors.transparent,
                      border: Border.all(
                        color: rememberMe
                            ? (themeProvider.isDarkMode
                            ? AppColors.darkPrimaryColor
                            : AppColors.primaryColor)
                            : (themeProvider.isDarkMode
                            ? Colors.grey.shade500
                            : Colors.grey.shade400),
                        width: 2.r,
                      ),
                      boxShadow: rememberMe
                          ? [
                        BoxShadow(
                          color: (themeProvider.isDarkMode
                              ? AppColors.darkPrimaryColor
                              : AppColors.primaryColor)
                              .withOpacity(0.3),
                          blurRadius: 4.r,
                          offset: const Offset(0, 2),
                        ),
                      ]
                          : [],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: rememberMe
                            ? Icon(
                          Icons.check,
                          key: const ValueKey('checked'),
                          size: 14.sp,
                          color: Colors.white,
                        )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppLocalizations.of(context)!.translate('remember_me') ?? 'Remember me',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: themeProvider.isDarkMode
                          ? rememberMe
                          ? (themeProvider.isDarkMode
                          ? AppColors.darkPrimaryColor
                          : AppColors.primaryColor)
                          : AppColors.darkText.withOpacity(0.9)
                          : rememberMe
                          ? AppColors.primaryColor
                          : AppColors.darkBlue.withOpacity(0.9),
                      fontWeight: rememberMe ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}