import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../LoadingIndicator.dart';
import 'RegisterButtonContent.dart';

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
                    ? LoadingIndicator()
                    : RegisterButtonContent(canSubmit: canSubmit),
              ),
            ),
          ),
        );
      },
    );
  }
}
