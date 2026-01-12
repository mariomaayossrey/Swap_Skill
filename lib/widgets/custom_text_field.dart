import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final int maxLines;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool readOnly;
  final bool enabled;
  final bool showBorder;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final Color? prefixIconColor; // Add this
  final TextInputAction? textInputAction; // Add this

  const CustomTextField({
    super.key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.controller,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.showBorder = true,
    this.borderRadius = 12.0,
    this.contentPadding, this.prefixIconColor, this.textInputAction,
  });

  Color _getBackgroundColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkCard.withOpacity(0.05)
        : Colors.white.withOpacity(0.05);
  }

  Color _getBorderColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.1)
        : Colors.grey.withOpacity(0.3);
  }

  Color _getLabelColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.7)
        : AppColors.darkBlue.withOpacity(0.7);
  }

  Color _getHintColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.5)
        : AppColors.darkBlue.withOpacity(0.5);
  }

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText
        : AppColors.darkBlue;
  }

  Color _getIconColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.6)
        : AppColors.darkBlue.withOpacity(0.6);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      readOnly: readOnly,
      enabled: enabled,
      style: TextStyle(
        color: _getTextColor(context),
        fontSize: 14.sp,
        fontFamily: 'Tajawal',
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: _getLabelColor(context),
          fontWeight: FontWeight.w500,
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          color: _getHintColor(context),
          fontFamily: 'Tajawal',
          fontSize: 14.sp,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(
          prefixIcon,
          color: _getIconColor(context),
          size: 20.sp,
        )
            : null,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: _getBackgroundColor(context),
        contentPadding: contentPadding ?? EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 16.h,
        ),
        border: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: _getBorderColor(context),
            width: 1.w,
          ),
        ) : InputBorder.none,
        enabledBorder: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: _getBorderColor(context),
            width: 1.w,
          ),
        ) : InputBorder.none,
        focusedBorder: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: AppColors.primaryColor,
            width: 2.w,
          ),
        ) : InputBorder.none,
        errorBorder: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: Colors.red,
            width: 1.w,
          ),
        ) : InputBorder.none,
        focusedErrorBorder: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: Colors.red,
            width: 2.w,
          ),
        ) : InputBorder.none,
        disabledBorder: showBorder ? OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
          borderSide: BorderSide(
            color: _getBorderColor(context),
            width: 1.w,
          ),
        ) : InputBorder.none,
        errorStyle: TextStyle(
          color: Colors.red.shade400,
          fontSize: 12.sp,
          fontFamily: 'Tajawal',
        ),
        errorMaxLines: 2,
      ),
      cursorColor: AppColors.primaryColor,
    );
  }
}