import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:provider/provider.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final String otherUserName;
  final VoidCallback onDelete;

  const DeleteConfirmationDialog({
    super.key,
    required this.otherUserName,
    required this.onDelete,
  });

  String _getLocalizedString(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? '**$key**';
  }

  String _getLocalizedStringWithParams(BuildContext context, String key, Map<String, String> params) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translateWithParams(key, params) ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return AlertDialog(
      backgroundColor: themeProvider.isDarkMode
          ? AppColors.darkCard
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      title: Text(
        _getLocalizedString(context, 'delete_confirmation_title'),
        style: TextStyle(
          color: themeProvider.isDarkMode
              ? AppColors.darkText
              : AppColors.darkBlue,
          fontWeight: FontWeight.bold,
          fontSize: 18.sp,
        ),
      ),
      content: Text(
        _getLocalizedStringWithParams(context, 'delete_chat_confirmation', {'name': otherUserName}),
        style: TextStyle(
          color: themeProvider.isDarkMode
              ? AppColors.darkText.withOpacity(0.7)
              : Colors.grey.shade600,
          fontSize: 14.sp,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            _getLocalizedString(context, 'cancel'),
            style: TextStyle(
              color: themeProvider.isDarkMode
                  ? AppColors.darkText.withOpacity(0.6)
                  : Colors.grey.shade600,
              fontSize: 14.sp,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onDelete();
          },
          child: Text(
            _getLocalizedString(context, 'delete'),
            style: TextStyle(
              color: Colors.red.shade400,
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
        ),
      ],
    );
  }
}