import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../domain/entities/UserEntity.dart';

class StatsOverview extends StatelessWidget {
  final UserEntity user;
  final bool isDarkMode;

  const StatsOverview({
    super.key,
    required this.user,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'value': user.skillsHaveCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_learned'),
        'icon': Icons.check_circle_outline,
        'color': Colors.green,
      },
      {
        'value': user.skillsWantCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_want_to_learn'),
        'icon': Icons.school_outlined,
        'color': Colors.orange,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          AppLocalizations.of(context)!.translate('your_progress'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 12.h),


        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.2,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            return _buildStatCard(
              stats[index],
              index,
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(Map<String, dynamic> stat, int index) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    stat['color'].withOpacity(0.2),
                    stat['color'].withOpacity(0.4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                stat['icon'],
                color: stat['color'],
                size: 18.w,
              ),
            ),

            SizedBox(height: 6.h),


            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat['value'],
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 3.h),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat['label'],
                style: TextStyle(
                  color: isDarkMode
                      ? AppColors.darkText.withOpacity(0.7)
                      : Colors.grey.shade600,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(delay: (index * 100).ms).fadeIn();
  }
}