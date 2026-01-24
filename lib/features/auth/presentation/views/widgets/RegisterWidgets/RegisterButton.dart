import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';

class RegisterButton extends StatelessWidget {
  final bool loading;
  final bool isFormValid;
  final VoidCallback onPressed;

  const RegisterButton({
    Key? key,
    required this.loading,
    required this.isFormValid,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        final bool canSubmit = isFormValid && !loading;

        return MouseRegion(
          cursor: canSubmit ? SystemMouseCursors.click : SystemMouseCursors.basic,
          child: GestureDetector(
            onTap: canSubmit ? onPressed : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 56.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18.r),
                gradient: LinearGradient(
                  colors: loading
                      ? [Colors.grey.shade400, Colors.grey.shade500]
                      : canSubmit
                      ? [
                    themeProvider.isDarkMode
                        ? Color(0xFF0A1929)
                        : AppColors.primaryColor,
                    themeProvider.isDarkMode
                        ? Color(0xFF1E2F3C)
                        : Color(0xFF5A9BC6),
                    themeProvider.isDarkMode
                        ? Color(0xFF2A3F54)
                        : AppColors.secondaryColor,
                  ]
                      : [Colors.grey.shade300, Colors.grey.shade400],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  if (canSubmit && !loading)
                    BoxShadow(
                      color: (themeProvider.isDarkMode
                          ? AppColors.darkPrimaryColor
                          : AppColors.primaryColor)
                          .withOpacity(0.5),
                      blurRadius: 15.r,
                      offset: const Offset(0, 8),
                      spreadRadius: 1.r,
                    ),
                ],
              ),
              child: Center(
                child: loading
                    ? SizedBox(
                  width: 26.w,
                  height: 26.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.0,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate('sign_up') ?? 'Sign Up',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: canSubmit ? Colors.white : Colors.grey.shade700,
                        letterSpacing: 0.8,
                        shadows: canSubmit
                            ? [
                          Shadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4.r,
                            offset: const Offset(0, 1),
                          ),
                        ]
                            : [],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20.sp,
                      color: canSubmit ? Colors.white : Colors.grey.shade700,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}