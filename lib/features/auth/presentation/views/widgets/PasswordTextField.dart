import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/providers/theme_provider.dart';
import '../../../../../widgets/custom_text_field.dart';
import 'ForgotPasswordWidgets.dart';
import 'package:provider/provider.dart';

class PasswordTextField extends StatelessWidget {
  final FocusNode focusNode;
  final TextEditingController controller;
  final bool hasSubmitted;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final VoidCallback onToggleVisibility;

  const PasswordTextField({
    Key? key,
    required this.focusNode,
    required this.controller,
    required this.hasSubmitted,
    required this.obscureText,
    this.onChanged,
    required this.onToggleVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 200,
      child: Focus(
        focusNode: focusNode,
        child: CustomTextField(
          label: AppLocalizations.of(context)!.translate('password') ?? 'Password',
          prefixIcon: Icons.lock_outline,
          obscureText: obscureText,
          controller: controller,
          validator: (value) {
            if (!hasSubmitted) return null;
            if (value == null || value.isEmpty) {
              return AppLocalizations.of(context)!.translate('password_required') ?? 'Password is required';
            }
            if (value.length < 6) {
              return AppLocalizations.of(context)!.translate('password_min_length') ?? 'Password must be at least 6 characters';
            }
            return null;
          },
          onChanged: onChanged,
          suffixIcon: IconButton(
            icon: Consumer<AppThemeProvider>(
              builder: (context, themeProvider, child) {
                return Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.6)
                      : AppColors.darkBlue.withOpacity(0.6),
                  size: 22.sp,
                );
              },
            ),
            onPressed: onToggleVisibility,
          ),
        ),
      ),
    );
  }
}