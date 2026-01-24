import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../../../../../../widgets/custom_text_field.dart';
import '../ForgotPasswordWidgets.dart';
import 'package:provider/provider.dart';

class ConfirmPasswordTextField extends StatelessWidget {
  final FocusNode focusNode;
  final TextEditingController controller;
  final TextEditingController passwordController;
  final bool hasSubmitted;
  final bool obscureText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback onToggleVisibility;

  const ConfirmPasswordTextField({
    Key? key,
    required this.focusNode,
    required this.controller,
    required this.passwordController,
    required this.hasSubmitted,
    required this.obscureText,
    this.validator,
    this.onChanged,
    required this.onToggleVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 250,
      child: Focus(
        focusNode: focusNode,
        child: CustomTextField(
          label: AppLocalizations.of(context)!.translate('confirm_password') ?? 'Confirm Password',
          prefixIcon: Icons.lock_outline,
          obscureText: obscureText,
          controller: controller,
          validator: validator?? (value) => _defaultConfirmPasswordValidator(value, context),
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
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }

  String? _defaultConfirmPasswordValidator(String? value, BuildContext context) {
    if (!hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('confirm_password_required') ?? 'Confirm password is required';
    }
    if (value != passwordController.text) {
      return AppLocalizations.of(context)!.translate('passwords_not_match') ?? 'Passwords do not match';
    }
    return null;
  }
}