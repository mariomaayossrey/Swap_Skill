import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';

class FeaturedSkills extends StatelessWidget {
  final bool isDarkMode;
  const FeaturedSkills({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final featuredSkills = [
      {'name': 'Flutter Development', 'progress': 0.75, 'users': 234},
      {'name': 'UI/UX Design', 'progress': 0.60, 'users': 189},
      {'name': 'Digital Marketing', 'progress': 0.45, 'users': 156},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('featured_skills'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 15.h),
        ...featuredSkills.asMap().entries.map((entry) {
          final index = entry.key;
          final skill = entry.value;
          return _buildFeaturedSkillCard(
            skill,
            index,
            context,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildFeaturedSkillCard(
      Map<String, dynamic> skill,
      int index,
      BuildContext context,
      ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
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
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? const LinearGradient(
                colors: [AppColors.darkSurface, AppColors.darkCard],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : const LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.psychology_rounded,
              color: Colors.white,
              size: 24.w,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill['name'],
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                LinearProgressIndicator(
                  value: skill['progress'],
                  backgroundColor: isDarkMode
                      ? AppColors.darkSurface
                      : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                  minHeight: 6.h,
                ),
                SizedBox(height: 6.h),
                Text(
                  '${(skill['progress'] * 100).toInt()}% ${AppLocalizations.of(context)!.translate('complete')} • ${skill['users']} ${AppLocalizations.of(context)!.translate('learners')}',
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.grey.shade600,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: 0.5, delay: (index * 200).ms).fadeIn();
  }
}