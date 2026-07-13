import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/home/data/mappers/TechGroup.dart';

class GroupedSkillsSuggestions extends StatelessWidget {
  final String type;
  final List<String> filteredSkills;
  final Color color;
  final List<TechGroup> techGroups;
  final List<String> selectedSkills;
  final Function(String) onAddSkill;

  const GroupedSkillsSuggestions({
    super.key,
    required this.type,
    required this.filteredSkills,
    required this.color,
    required this.techGroups,
    required this.selectedSkills,
    required this.onAddSkill,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (techGroups.isEmpty) return const SizedBox.shrink();

    final relevantGroups = techGroups.where((group) {
      return group.skills.any(
            (skill) => filteredSkills.contains(skill) && !selectedSkills.contains(skill),
      );
    }).toList();

    if (relevantGroups.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(top: 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isDarkMode ? AppColors.darkCard : Colors.white,
            isDarkMode ? AppColors.darkCard.withOpacity(0.9) : Colors.white.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 300.h),
        child: ListView.builder(
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          itemCount: relevantGroups.length,
          itemBuilder: (context, groupIndex) {
            final group = relevantGroups[groupIndex];
            final groupSkills = group.skills
                .where((skill) => filteredSkills.contains(skill) && !selectedSkills.contains(skill))
                .toList();

            if (groupSkills.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGroupHeader(group, isDarkMode, isArabic),
                ...groupSkills.map((skill) => _buildSkillItem(skill, isDarkMode, context)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGroupHeader(TechGroup group, bool isDarkMode, bool isArabic) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Text(
        group.getHeader(isArabic ? 'ar' : 'en'),
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
          fontFamily: 'Tajawal',
          decoration: TextDecoration.underline,
          decorationColor: color.withOpacity(0.6),
          decorationThickness: 2.0,
        ),
      ),
    );
  }

  Widget _buildSkillItem(String skill, bool isDarkMode, BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onAddSkill(skill),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16.w + (isArabic ? 0 : 20.w),
            vertical: 10.h,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isDarkMode ? AppColors.darkGrey.withOpacity(0.2) : Colors.grey[200]!,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24.r,
                height: 24.r,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add, color: color, size: 16.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  skill,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Tajawal',
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontWeight: FontWeight.w500,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}