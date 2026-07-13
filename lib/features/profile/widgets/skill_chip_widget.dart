import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SkillChipWidget extends StatelessWidget {
  final String skill;
  final Color color;
  final String type;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final double? quizScore;
  final bool showQuizButton;

  const SkillChipWidget({
    super.key,
    required this.skill,
    required this.color,
    required this.type,
    this.onRemove,
    this.onTap,
    this.quizScore,
    this.showQuizButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final quizPassed = quizScore != null && quizScore! >= 50.0;

    return Container(
      margin: EdgeInsets.only(
        right: isArabic ? 0 : 8.w,
        left: isArabic ? 8.w : 0,
        bottom: 8.h,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: type == 'have' && quizPassed
                    ? [Colors.green.withOpacity(0.1), Colors.green.withOpacity(0.05)]
                    : [color.withOpacity(0.15), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: type == 'have' && quizPassed ? Colors.green : color.withOpacity(0.3),
                width: type == 'have' && quizPassed ? 2.0 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isArabic && onRemove != null) _buildDeleteButton(),
                if (isArabic && onRemove != null) SizedBox(width: 6.w),
                if (!isArabic) _buildLeadingIcon(quizPassed),
                if (!isArabic) SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    skill,
                    style: TextStyle(
                      color: type == 'have' && quizPassed ? Colors.green : color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8.w),
                if (type == 'have') _buildQuizIndicator(quizPassed),
                if (type == 'want') _buildWantIcon(),
                if (!isArabic && onRemove != null) SizedBox(width: 8.w),
                if (!isArabic && onRemove != null) _buildDeleteButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon(bool quizPassed) {
    return Icon(
      type == 'have' && quizPassed
          ? Icons.check_circle
          : type == 'have'
          ? Icons.check_circle_outline
          : Icons.school_outlined,
      size: 16.sp,
      color: type == 'have' && quizPassed ? Colors.green : color,
    );
  }

  Widget _buildQuizIndicator(bool quizPassed) {
    if (quizScore != null) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: quizPassed ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          '${quizScore!.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 11.sp,
            color: quizPassed ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (showQuizButton && onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28.r,
          height: 28.r,
          decoration: BoxDecoration(
            color: color.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.quiz, size: 14.sp, color: Colors.white),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildWantIcon() {
    return Icon(Icons.lightbulb_outline, size: 20.sp, color: color.withOpacity(0.7));
  }

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        width: 20.r,
        height: 20.r,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.close, size: 12.sp, color: Colors.red),
      ),
    );
  }
}