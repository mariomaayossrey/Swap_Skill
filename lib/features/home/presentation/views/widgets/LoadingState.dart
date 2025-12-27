import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';

class HomeLoadingWidget extends StatelessWidget {
  final bool isDarkMode;
  const HomeLoadingWidget({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Container(
                width: 0.3.sw,
                height: 0.3.sw,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      isDarkMode ? AppColors.darkCard : Colors.white,
                      isDarkMode ? AppColors.darkSurface : const Color(0xFFE3F2FD),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: (isDarkMode ? Colors.white : Colors.black)
                          .withOpacity(0.1),
                      blurRadius: 15.r,
                      spreadRadius: 2.w,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.rocket_launch_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: 0.15.sw,
                ),
              )
                  .animate(
                  onPlay: (controller) => controller.repeat(reverse: true))
                  .scale(duration: 1500.ms, curve: Curves.elasticOut),

              SizedBox(height: 32.h),


              Text(
                AppLocalizations.of(context)!.translate('preparing_experience'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 24.h),


              SizedBox(
                width: 0.6.sw,
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode ? Colors.white30 : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode ? Colors.white : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}