import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final bool isOutlined;
  final bool isLoading;
  final IconData? icon;
  final double? borderRadius;
  final double? fontSize;
  final double? height;
  final double? width;
  final EdgeInsets? padding;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = AppColors.primaryColor,
    this.textColor = AppColors.white,
    this.isOutlined = false,
    this.isLoading = false,
    this.icon,
    this.borderRadius,
    this.fontSize,
    this.height,
    this.width,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 55.h,
      child: isOutlined
          ? OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: backgroundColor,
          side: BorderSide(
            color: backgroundColor,
            width: 2.w,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              borderRadius ?? 15.r,
            ),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: 24.w,
              ),
        ),
        child: isLoading
            ? SizedBox(
          width: 24.w,
          height: 24.w,
          child: CircularProgressIndicator(
            strokeWidth: 2.w,
            valueColor: AlwaysStoppedAnimation<Color>(backgroundColor),
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20.w,
                color: backgroundColor,
              ),
              SizedBox(width: 8.w),
            ],
            Text(
              text,
              style: AppStyles.bodyLarge.copyWith(
                color: backgroundColor,
                fontSize: fontSize ?? 16.sp,
              ),
            ),
          ],
        ),
      )
          : ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              borderRadius ?? 15.r,
            ),
          ),
          padding: padding ??
              EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: 24.w,
              ),
        ),
        child: isLoading
            ? SizedBox(
          width: 24.w,
          height: 24.w,
          child: CircularProgressIndicator(
            strokeWidth: 2.w,
            color: textColor,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20.w,
                color: textColor,
              ),
              SizedBox(width: 8.w),
            ],
            Text(
              text,
              style: AppStyles.bodyLarge.copyWith(
                color: textColor,
                fontSize: fontSize ?? 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}