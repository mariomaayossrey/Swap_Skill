import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';

class ImagePickerDialog {
  static void show({
    required BuildContext context,
    required VoidCallback onCameraTap,
    required VoidCallback onGalleryTap,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: 'Update Profile Picture',
      desc: 'Choose how you want to update your profile picture',
      btnOkText: 'Camera',
      btnOkOnPress: onCameraTap,
      btnCancelText: 'Gallery',
      btnCancelOnPress: onGalleryTap,
      btnOkColor: AppColors.primaryColor,
      btnCancelColor: AppColors.grey,
    ).show();
  }
}