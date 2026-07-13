import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/entities/Skill.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/home/data/mappers/TechGroup.dart';
import 'skill_chip_widget.dart';
import 'grouped_skills_suggestions.dart';

class SkillsInputWidget extends StatelessWidget {
  final String title;
  final String hint;
  final List<String> selectedSkills;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color color;
  final String type;
  final bool showSuggestions;
  final List<String> filteredSkills;
  final List<String> availableSkills;
  final List<TechGroup> techGroups;
  final Map<String, double> quizResults;
  final List<Skill> allSkills;
  final List<String> selectedSkillsIds;
  final Function(String, String) onAddSkill;
  final Function(String, String) onRemoveSkill;
  final Function(String, String) onTakeQuiz;
  final VoidCallback onStateChanged;

  const SkillsInputWidget({
    super.key,
    required this.title,
    required this.hint,
    required this.selectedSkills,
    required this.controller,
    required this.focusNode,
    required this.color,
    required this.type,
    required this.showSuggestions,
    required this.filteredSkills,
    required this.availableSkills,
    required this.techGroups,
    required this.quizResults,
    required this.allSkills,
    required this.selectedSkillsIds,
    required this.onAddSkill,
    required this.onRemoveSkill,
    required this.onTakeQuiz,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        SizedBox(height: 12.h),
        if (selectedSkills.isNotEmpty)
          _buildSkillsList(context)
        else
          _buildEmptyState(isDarkMode),
        SizedBox(height: 16.h),
        _buildSearchField(context, isDarkMode, isArabic),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.r),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            color == AppColors.primaryColor ? Icons.check_circle_outline : Icons.school_outlined,
            color: color,
            size: 20.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: color,
              fontFamily: 'Tajawal',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsList(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: selectedSkills.asMap().entries.map((entry) {
        final index = entry.key;
        final skill = entry.value;

        String? skillId;
        if (index < selectedSkillsIds.length) {
          skillId = selectedSkillsIds[index];
        } else {
          final skillObj = allSkills.firstWhere(
                (s) => s.name == skill,
            orElse: () => Skill(id: '', name: skill),
          );
          skillId = skillObj.id;
        }

        final quizScore = quizResults[skillId];
        final showQuizButton = type == 'have' && quizScore == null && skillId != null && skillId.isNotEmpty;

        return SkillChipWidget(
          skill: skill,
          color: color,
          type: type,
          onRemove: () => onRemoveSkill(skill, type),
          onTap: showQuizButton ? () => onTakeQuiz(skillId!, skill) : null,
          quizScore: quizScore,
          showQuizButton: showQuizButton,
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.05), color.withOpacity(0.02)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.1), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20.sp, color: color.withOpacity(0.7)),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Add your first skill to get started',
              style: TextStyle(color: color.withOpacity(0.7), fontSize: 14.sp, fontFamily: 'Tajawal'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, bool isDarkMode, bool isArabic) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: LinearGradient(
              colors: [
                isDarkMode ? AppColors.darkCard : Colors.white,
                isDarkMode ? AppColors.darkCard.withOpacity(0.9) : Colors.white.withOpacity(0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                fontFamily: 'Tajawal',
                fontSize: 14.sp,
              ),
              prefixIcon: controller.text.isNotEmpty && isArabic
                  ? IconButton(
                icon: Icon(Icons.clear, color: color, size: 20.sp),
                onPressed: () {
                  controller.clear();
                  onStateChanged();
                },
              )
                  : Container(
                margin: EdgeInsets.only(left: isArabic ? 0 : 16.w, right: isArabic ? 16.w : 12.w),
                child: Icon(Icons.search, color: color, size: 22.sp),
              ),
              suffixIcon: controller.text.isNotEmpty && !isArabic
                  ? IconButton(
                icon: Icon(Icons.clear, color: color, size: 20.sp),
                onPressed: () {
                  controller.clear();
                  onStateChanged();
                },
              )
                  : null,
              filled: true,
              fillColor: Colors.transparent,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: color.withOpacity(0.3), width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: color, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: color.withOpacity(0.2), width: 1.5),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            ),
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: 'Tajawal',
              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
              fontWeight: FontWeight.w500,
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                onAddSkill(value.trim(), type);
              }
            },
          ),
        ),
        if (showSuggestions && filteredSkills.isNotEmpty)
          GroupedSkillsSuggestions(
            type: type,
            filteredSkills: filteredSkills,
            color: color,
            techGroups: techGroups,
            selectedSkills: selectedSkills,
            onAddSkill: (skill) => onAddSkill(skill, type),
          ),
      ],
    );
  }
}