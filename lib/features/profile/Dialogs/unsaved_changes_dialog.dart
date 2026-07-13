import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';

class UnsavedChangesDialog {
  static void show({
    required BuildContext context,
    required VoidCallback onSave,
    required VoidCallback onDiscard,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: 'Unsaved Changes',
      titleTextStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      desc: 'You\'ve made changes that haven\'t been saved yet.\n\n'
          'Would you like to save your progress or leave without saving?',
      descTextStyle: TextStyle(fontSize: 14.sp),
      btnCancelText: 'Keep Editing',
      btnCancelOnPress: () {},
      btnCancelColor: Colors.grey,
      btnOkText: 'Save & Exit',
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: onSave,
      buttonsTextStyle: TextStyle(fontSize: 13.sp),
      customHeader: Icon(Icons.warning_amber_rounded, size: 50.sp, color: Colors.amber),
      showCloseIcon: true,
      dialogBorderRadius: BorderRadius.circular(16.r),
      padding: EdgeInsets.all(16.w),
    ).show();
  }
}