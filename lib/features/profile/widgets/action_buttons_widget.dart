import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

class ActionButtonsWidget extends StatelessWidget {
  final bool isSubmitting;
  final int haveSkillsCount;
  final int passedSkillsCount;
  final Map<String, double> quizResults;
  final List<String> selectedSkillsHaveIds;
  final List<String> selectedSkillsHave;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const ActionButtonsWidget({
    super.key,
    required this.isSubmitting,
    required this.haveSkillsCount,
    required this.passedSkillsCount,
    required this.quizResults,
    required this.selectedSkillsHaveIds,
    required this.selectedSkillsHave,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final allPassed = haveSkillsCount > 0 && passedSkillsCount == haveSkillsCount;

    return Column(
      children: [
        if (haveSkillsCount > 0) _buildProgressIndicator(isDarkMode, allPassed),
        Row(
          children: [
            Expanded(child: _buildCancelButton(context, isDarkMode, isArabic)),
            SizedBox(width: 16.w),
            Expanded(child: _buildSaveButton(context, isDarkMode, isArabic, allPassed)),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(bool isDarkMode, bool allPassed) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: allPassed ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            allPassed ? Icons.check_circle : Icons.info_outline,
            color: allPassed ? Colors.green : Colors.orange,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allPassed
                      ? 'All "Skills I Have" quizzes passed! 🎉'
                      : 'Quizzes Progress 📊',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$passedSkillsCount of $haveSkillsCount "Skills I Have" passed (≥50%)',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Note: "Skills I Want to Learn" don\'t require a quiz.',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context, bool isDarkMode, bool isArabic) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: isDarkMode ? AppColors.darkGrey : Colors.grey[200],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onCancel,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppLocalizations.of(context)!.translate('cancel') ?? 'Cancel',
            style: TextStyle(
              fontSize: isArabic ? 14.sp : 16.sp,
              fontWeight: FontWeight.w600,
              fontFamily: 'Tajawal',
              color: isDarkMode ? AppColors.darkText : Colors.grey[800],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context, bool isDarkMode, bool isArabic, bool allPassed) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: allPassed ? [Colors.green, Colors.green.withOpacity(0.8)] : [AppColors.primaryColor, AppColors.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: allPassed ? Colors.green.withOpacity(0.4) : AppColors.primaryColor.withOpacity(0.4),
            blurRadius: 15.r,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isSubmitting ? null : onSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        ),
        child: isSubmitting
            ? SizedBox(
          width: 24.r,
          height: 24.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                allPassed ? Icons.check_circle : Icons.save_alt,
                color: Colors.white,
                size: isArabic ? 18.sp : 20.sp,
              ),
              SizedBox(width: isArabic ? 6.w : 8.w),
              Text(
                allPassed ? 'Save All' : (AppLocalizations.of(context)!.translate('save_changes') ?? 'Save Changes'),
                style: TextStyle(
                  fontSize: isArabic ? 14.sp : 16.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Tajawal',
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}