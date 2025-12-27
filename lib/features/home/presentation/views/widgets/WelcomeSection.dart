import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../domain/entities/UserEntity.dart';

class WelcomeSection extends StatelessWidget {
  final UserEntity user;
  final bool isDarkMode;

  const WelcomeSection({
    super.key,
    required this.user,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? const LinearGradient(
          colors: [Color(0xFF2D3748), Color(0xFF4A5568)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.purple.withOpacity(0.4),
            blurRadius: 20.r,
            spreadRadius: 1.w,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [

          Positioned(
            right: -15.w,
            top: -15.h,
            child: Container(
              width: 0.35.sw,
              height: 0.35.sw,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.05 : 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -20.w,
            bottom: -20.h,
            child: Container(
              width: 0.3.sw,
              height: 0.3.sw,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.03 : 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                AppLocalizations.of(context)!.translate('welcome_back'),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),

              SizedBox(height: 8.h),


              Text(
                '${user.username}! 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),

              SizedBox(height: 12.h),


              Text(
                AppLocalizations.of(context)!.translate('discover_message'),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14.sp,
                  height: 1.4,
                ),
              ).animate().slideX(begin: -0.5, duration: 600.ms).fadeIn(),

              SizedBox(height: 18.h),


              Container(
                width: 0.25.sw,
                height: 0.25.sw,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15.r,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: 40.w,
                ),
              ).animate().scale(duration: 800.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }
}