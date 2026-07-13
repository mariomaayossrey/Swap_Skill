import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';

class QuizConfirmationDialog {
  static void show({
    required BuildContext context,
    required List<String> skillsNeedingQuiz,
    required List<String> skillsHave,
    required VoidCallback onSave,
  }) {
    final message = skillsNeedingQuiz.isNotEmpty
        ? _buildQuizRequiredMessage(skillsNeedingQuiz)
        : _buildReadyMessage();

    AwesomeDialog(
      context: context,
      dialogType: skillsNeedingQuiz.isNotEmpty ? DialogType.info : DialogType.success,
      animType: AnimType.scale,
      title: skillsNeedingQuiz.isNotEmpty ? 'Complete Your Skills Profile' : 'Ready to Update!',
      desc: message,
      dialogBorderRadius: BorderRadius.circular(16.r),
      padding: EdgeInsets.all(16.w),
      btnCancelText: 'Review Profile',
      btnCancelOnPress: () {},
      btnOkText: skillsNeedingQuiz.isEmpty ? 'Update Profile' : 'Save & Update Anyway',
      btnOkColor: skillsNeedingQuiz.isEmpty ? Colors.green : AppColors.primaryColor,
      btnOkOnPress: onSave,
      buttonsTextStyle: TextStyle(fontSize: 13.sp),
      customHeader: Icon(
        skillsNeedingQuiz.isNotEmpty ? Icons.quiz_outlined : Icons.check_circle,
        size: 50.sp,
        color: skillsNeedingQuiz.isNotEmpty ? Colors.amber : Colors.green,
      ),
    ).show();
  }

  static String _buildQuizRequiredMessage(List<String> skills) {
    final skillList = skills.take(3).map((skill) => '• $skill').join('\n');
    final extraCount = skills.length > 3 ? '\n... and ${skills.length - 3} more' : '';
    return 'To showcase these skills, you\'ll need to pass their quizzes (≥50%):\n\n$skillList$extraCount\n\n'
        'Tips:\n1. You can take quizzes later\n2. "Skills I Want to Learn" don\'t require quizzes\n'
        '3. You can still save and update your profile';
  }

  static String _buildReadyMessage() {
    return 'Ready to update your profile? All skills look good!\n\n'
        'Remember: "Skills I Want to Learn" don\'t require quizzes.';
  }
}