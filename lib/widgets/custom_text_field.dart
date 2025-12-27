import 'package:flutter/material.dart';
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
  });

  Color _getBackgroundColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.lightGrey;
  }

  Color _getBorderColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.3)
        : Colors.grey[300]!;
  }

  Color _getLabelColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.7)
        : Colors.grey;
  }

  Color _getHintColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.5)
        : Colors.grey;
  }

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode ? AppColors.darkText : Colors.black;
  }

  Color _getIconColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _getBorderColor(context)),
      ),
      child: TextFormField(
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
          fontSize: 16,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: _getLabelColor(context),
            fontWeight: FontWeight.w500,
          ),
          hintText: hint,
          hintStyle: TextStyle(color: _getHintColor(context)),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: _getIconColor(context))
              : null,
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          errorStyle: TextStyle(
            color: Colors.red.shade400,
            fontSize: 12,
          ),
        ),
        cursorColor: _getIconColor(context),
      ),
    );
  }
}