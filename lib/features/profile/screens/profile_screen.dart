import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/screens/edit_profile_screen.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/profile/screens/settings_screen.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../../core/entities/UserEntity.dart';
import '../../auth/presentation/cubit/AuthCubit.dart';
import '../../auth/presentation/cubit/AuthState.dart';

import '../../auth/presentation/views/LoginScreen.dart';
import '../cubit/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (context) =>
            ProfileCubit(
              userService: FirebaseUserService(),
              userId: authState.user.id,
            )
              ..loadProfile(),
            child: const _ProfileScreenContent(),
          );
        } else if (authState is AuthUnauthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()));
          });
        }

        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();


  Map<String, dynamic> _getSkillScoreInfo(String skill, UserEntity user) {
    final score = user.skillScores?[skill];

    return {
      'score': score,
      'hasScore': score != null,
      'passed': score != null && score >= 50,
      'color': score != null
          ? (score >= 80 ? Colors.green
          : score >= 50 ? Colors.orange
          : Colors.red)
          : Colors.grey,
      'icon': score != null
          ? (score >= 50 ? Icons.check_circle : Icons.error_outline)
          : Icons.circle,
    };
  }

  void _removeProfilePicture(BuildContext context) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    debugPrint('AUTH UID = $userId');
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'profileImageBase64': null,
      });
      // Reload profile after removing picture
      context.read<ProfileCubit>().loadProfile();
    } catch (e) {
      debugPrint('Error removing profile picture: $e');
      _showErrorDialog(context, e.toString());
    }
  }

  void _showRemovePhotoDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title:
      AppLocalizations.of(context)!.translate('remove_profile_picture'),
      desc: AppLocalizations.of(context)!.translate('remove_photo_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('remove'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => _removeProfilePicture(context),
    ).show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('profile_error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('try_again'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => context.read<ProfileCubit>().loadProfile(),
    ).show();
  }

  void _showLogoutDialog(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('log_out'),
      desc: AppLocalizations.of(context)!.translate('log_out_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnOkText: AppLocalizations.of(context)!.translate('yes_log_out'),
      btnOkColor: Colors.red,
      btnOkOnPress: () => context.read<AuthCubit>().signOut(),
    ).show();
  }

  Widget _buildProfileField({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String value,
    int maxLines = 1,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.1)
              : AppColors.lightGrey.withOpacity(0.8),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                color: AppColors.primaryColor,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate(labelKey),
                    style: TextStyle(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.7)
                          : Colors.grey[600]!,
                      fontWeight: FontWeight.w500,
                      fontSize: 12.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    value.isNotEmpty ? value : '—',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCard({
    required BuildContext context,
    required IconData icon,
    required String labelKey,
    required String count,
    required Color color,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Flexible(
      child: Container(
        constraints: BoxConstraints(minWidth: 150.w),
        height: 110.h,
        // Increased height to accommodate Arabic text
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: isDarkMode ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.2),
                    color.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 20.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              count,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 22.sp,
                fontFamily: 'Tajawal',
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w), // Reduced padding
              child: Text(
                AppLocalizations.of(context)!.translate(labelKey),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis, // Added overflow handling
                style: TextStyle(
                  color: isDarkMode ? Colors.white.withOpacity(0.7) : Colors
                      .grey[700]!,
                  fontWeight: FontWeight.w500,
                  fontSize: 11.sp,
                  fontFamily: 'Tajawal',
                  height: 1.1, // Reduced line height for Arabic
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _countSkills(List<String>? skills) => (skills ?? []).length;

  Widget _buildSkillsChipsSection({
    required BuildContext context,
    required String titleKey,
    required List<String> skills,
    required Color color,
    required IconData icon,
    required UserEntity user, // أضف هذا الباراميتر
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard.withOpacity(0.9) : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate(titleKey),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // إضافة ملخص الدرجات
                    if (titleKey == 'skills_i_have' && user.skillScores != null)
                      _buildScoreSummary(user.skillScores!, context),
                    if (titleKey != 'skills_i_have' || user.skillScores == null)
                      Text(
                        '${skills.length} ${AppLocalizations.of(context)!.translate('skills')}',
                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.6)
                              : Colors.grey[600]!,
                          fontSize: 12.sp,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          if (skills.isNotEmpty)
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: skills
                  .map((skill) => _buildSkillChip(skill, color, context, user))
                  .toList(),
            )
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? AppColors.darkSurface
                    : color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.translate('no_skills_added'),
                  style: TextStyle(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.grey[600]!,
                    fontSize: 13.sp,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

// دالة مساعدة لعرض ملخص الدرجات
  Widget _buildScoreSummary(Map<String, double> scores, BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    // حساب الإحصائيات
    final totalSkills = scores.length;
    final passedSkills = scores.values.where((score) => score >= 50).length;
    final averageScore = scores.values.reduce((a, b) => a + b) / totalSkills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$totalSkills ${AppLocalizations.of(context)!.translate('skills')}',
          style: TextStyle(
            color: isDarkMode ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            fontSize: 12.sp,
            fontFamily: 'Tajawal',
          ),
        ),

      ],
    );
  }

  Widget _buildSkillScoresSection(UserEntity user, BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final scores = user.skillScores;

    if (scores == null || scores.isEmpty) {
      return SizedBox();
    }

    // تصنيف المهارات حسب الدرجات
    final advancedSkills = scores.entries.where((e) => e.value >= 80).toList();
    final intermediateSkills = scores.entries.where((e) => e.value >= 50 && e.value < 80).toList();
    final beginnerSkills = scores.entries.where((e) => e.value < 50).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.blue.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // العنوان
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.assessment,
                  color: Colors.blue,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Skill Scores',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // تصنيفات المهارات
          _buildSkillCategory(
            context: context,
            title: 'Advanced 🏆 (80-100%)',
            skills: advancedSkills,
            color: Colors.green,
          ),

          if (intermediateSkills.isNotEmpty) SizedBox(height: 12.h),
          _buildSkillCategory(
            context: context,
            title: 'Intermediate ⚡ (50-80%)',
            skills: intermediateSkills,
            color: Colors.orange,
          ),

          if (beginnerSkills.isNotEmpty) SizedBox(height: 12.h),
          _buildSkillCategory(
            context: context,
            title: 'Beginner 🌱 (0-50%)',
            skills: beginnerSkills,
            color: Colors.red,
          ),

          // إحصائيات إضافية
          SizedBox(height: 16.h),
          Divider(
            color: Colors.grey.withOpacity(0.3),
            height: 1,
          ),
          SizedBox(height: 12.h),

          _buildScoreStatistics(scores, context),
        ],
      ),
    );
  }

  Widget _buildSkillCategory({
    required BuildContext context,
    required String title,
    required List<MapEntry<String, double>> skills,
    required Color color,
  }) {
    if (skills.isEmpty) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: color,
            fontFamily: 'Tajawal',
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: skills.map((entry) {
            final skill = entry.key;
            final score = entry.value;

            return Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    skill,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
                      fontSize: 11.sp,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    '${score.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildScoreStatistics(Map<String, double> scores, BuildContext context) {
    final totalSkills = scores.length;
    final passedSkills = scores.values.where((score) => score >= 50).length;
    final averageScore = scores.values.reduce((a, b) => a + b) / totalSkills;
    final highestScore = scores.values.reduce((a, b) => a > b ? a : b);
    final lowestScore = scores.values.reduce((a, b) => a < b ? a : b);

    // إيجاد المهارة بأعلى وأقل درجة
    final highestSkill = scores.entries.reduce((a, b) => a.value > b.value ? a : b);
    final lowestSkill = scores.entries.reduce((a, b) => a.value < b.value ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.blue,
            fontFamily: 'Tajawal',
          ),
        ),
        SizedBox(height: 12.h),

        // إحصائيات
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatItem(
              label: 'Average',
              value: '${averageScore.toStringAsFixed(1)}%',
              color: Colors.blue,
            ),
            _buildStatItem(
              label: 'Pass Rate',
              value: '${(passedSkills / totalSkills * 100).toStringAsFixed(0)}%',
              color: Colors.green,
            ),
          ],
        ),
        SizedBox(height: 12.h),

        // أفضل وأسوأ مهارة
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.arrow_upward, size: 14.sp, color: Colors.green),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Best: ${highestSkill.key} (${highestSkill.value.toStringAsFixed(1)}%)',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                Icon(Icons.arrow_downward, size: 14.sp, color: Colors.red),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Needs Improvement: ${lowestSkill.key} (${lowestSkill.value.toStringAsFixed(1)}%)',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSkillChip(String skill, Color color, BuildContext context, UserEntity user) {
    final double? skillScore = user.skillScores?[skill];
    final bool hasScore = skillScore != null;
    final bool passedQuiz = hasScore && skillScore >= 50.0;

    final Color scoreColor = hasScore
        ? (skillScore >= 80
        ? Colors.green
        : skillScore >= 50
        ? Colors.orange
        : Colors.red)
        : Colors.grey;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
            color: passedQuiz ? Colors.green : color.withOpacity(0.3),
            width: passedQuiz ? 1.5 : 1.0
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            passedQuiz
                ? Icons.check_circle
                : hasScore
                ? Icons.error_outline
                : Icons.circle,
            size: 14.sp,
            color: passedQuiz ? Colors.green : color,
          ),
          SizedBox(width: 6.w),

          Flexible(
            child: Text(
              skill,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: passedQuiz ? Colors.green : color,
                fontWeight: FontWeight.w500,
                fontSize: 12.sp,
                fontFamily: 'Tajawal',
              ),
            ),
          ),

          if (hasScore) ...[
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '${skillScore.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: scoreColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10.sp,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ImageProvider? _getProfileImage(UserEntity user) {
    if (user.profileImageBase64 != null &&
        user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
      }
    }

    return null;
  }


  void _showFullScreenImage(BuildContext context, UserEntity user) {
    final imageProvider = _getProfileImage(user);
    if (imageProvider == null) return;

    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85), // شفافية مع لون أسود
      barrierDismissible: true, // يسمح بالإغلاق بالضغط خارج الصورة
      barrierLabel: 'صورة البروفايل',
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur للخلفية
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: Stack(
                children: [
                  // ========== الصورة مع الزووم ==========
                  Center(
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                        maxHeight: MediaQuery.of(context).size.height * 0.95,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: PhotoView(
                          imageProvider: imageProvider,
                          minScale: PhotoViewComputedScale.contained * 0.8,
                          maxScale: PhotoViewComputedScale.covered * 4,
                          initialScale: PhotoViewComputedScale.contained,
                          backgroundDecoration: BoxDecoration(
                            color: Colors.transparent, // شفافية كاملة
                          ),
                          loadingBuilder: (context, event) => Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ========== زر الإغلاق ==========
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10.h,
                    right: 10.w,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.w,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileImage(UserEntity user, BuildContext context) {
    final imageProvider = _getProfileImage(user);

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        GestureDetector(
          onTap: imageProvider != null
              ? () => _showFullScreenImage(context, user)  // افتح الصورة كاملة
              : null,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryColor.withOpacity(0.2),
                  AppColors.secondaryColor.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 3.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20.r,
                  spreadRadius: 1.r,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 60.r,
              backgroundColor: Colors.transparent,
              child: CircleAvatar(
                radius: 57.r,
                backgroundColor: Colors.white,
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Icon(
                  Icons.person,
                  size: 40.sp,
                  color: AppColors.primaryColor.withOpacity(0.3),
                )
                    : null,
              ),
            ),
          ),
        ),
        if (imageProvider != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => _showRemovePhotoDialog(context),
              child: Container(
                width: 28.w,
                height: 28.h,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6.r,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.close,
                  size: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIconSettingToggle(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: themeProvider.isDarkMode
                  ? [
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ]
                  : [
                Colors.white.withOpacity(0.2),
                Colors.white.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.3),
            //     blurRadius: 15.r,
            //     offset: const Offset(0, 5),
            //   ),
            //   BoxShadow(
            //     color: Colors.white.withOpacity(0.1),
            //     blurRadius: 5.r,
            //     offset: const Offset(-2, -2),
            //   ),
            // ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              // borderRadius: BorderRadius.circular(30.r),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              ),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(Icons.settings,
                      key: const ValueKey('settings'),
                      size: 22.sp,
                      color: Colors.white)
              ),
            ),
          ),
        );
      },
    );
  }


  Widget _buildIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 44.r,
      height: 44.r,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20.sp),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildStatsSection(UserEntity user, BuildContext context) {
    final skillsHave = user.skillsList ?? [];
    final skillsWant = user.skillsWantToLearn ?? [];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildMiniCard(
          context: context,
          icon: Icons.check_circle,
          labelKey: 'skills_i_have',
          count: _countSkills(skillsHave).toString(),
          color: Colors.green,
        ),
        SizedBox(width: 8.w),
        _buildMiniCard(
          context: context,
          icon: Icons.school,
          labelKey: 'skills_i_want_to_learn',
          count: _countSkills(skillsWant).toString(),
          color: Colors.blue,
        ),
      ],
    );
  }

  // Fixed button builder with proper sizing for both languages
  Widget _buildActionButtons(BuildContext context, UserEntity user,
      ProfileCubit cubit) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Column(
      children: [
        // Edit Profile Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      BlocProvider.value(
                        value: cubit,
                        child: EditProfileScreen(user: user),
                      ),
                ),
              ).then((_) => cubit.loadProfile());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: isArabic ? 12.w : 24
                    .w, // Adjust padding based on language
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 4,
              shadowColor: AppColors.primaryColor.withOpacity(0.3),
              textStyle: TextStyle(
                fontSize: isArabic ? 15.sp : 16.sp,
                // Slightly smaller font for Arabic
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.edit,
                    size: isArabic ? 18.sp : 20.sp,
                  ),
                  SizedBox(width: isArabic ? 6.w : 8.w),
                  Text(
                    AppLocalizations.of(context)!.translate('edit_profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 12.h),

        // Logout Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _showLogoutDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: isArabic ? 12.w : 24
                    .w, // Adjust padding based on language
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 4,
              shadowColor: Colors.red.withOpacity(0.3),
              textStyle: TextStyle(
                fontSize: isArabic ? 15.sp : 16.sp,
                // Slightly smaller font for Arabic
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.logout,
                    size: isArabic ? 18.sp : 20.sp,
                  ),
                  SizedBox(width: isArabic ? 6.w : 8.w),
                  Text(
                    AppLocalizations.of(context)!.translate('log_out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileError) _showErrorDialog(context, state.message);
      },
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.user;
          final cubit = context.read<ProfileCubit>();
          final skillsHave = user.skillsList ?? [];
          final skillsWant = user.skillsWantToLearn ?? [];

          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: isDarkMode
                    ? LinearGradient(
                  colors: [
                    Color(0xFF121212),
                    Color(0xFF1E1E1E),
                    Color(0xFF2C2C2C),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
                    : LinearGradient(
                  colors: [
                    AppColors.primaryColor.withOpacity(0.95),
                    AppColors.secondaryColor.withOpacity(0.9),
                    Colors.white.withOpacity(0.9),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.6, 1.0],
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header Section
                      Container(
                        padding: EdgeInsets.only(
                          top: 24.h,
                          bottom: 32.h,
                          left: 16.w,
                          right: 16.w,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDarkMode
                                ? [
                              Colors.transparent,
                              Colors.black.withOpacity(0.3),
                            ]
                                : [
                              AppColors.primaryColor.withOpacity(0.1),
                              Colors.transparent,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                            _buildIconSettingToggle(context)
                              ],
                            ),

                            _buildProfileImage(user, context)
                                .animate()
                                .scale(duration: 500.ms)
                                .fadeIn(delay: 200.ms),
                            SizedBox(height: 12.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                user.name ?? 'User',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Tajawal',
                                  height: 1.2,
                                ),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                user.email ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: Colors.white.withOpacity(0.8),
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main Content
                      Container(
                        padding: EdgeInsets.only(
                          top: 24.h,
                          left: 16.w,
                          right: 16.w,
                          bottom: 24.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.transparent : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24.r),
                            topRight: Radius.circular(24.r),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Stats Cards
                            _buildStatsSection(user, context)
                                .animate()
                                .slideY(begin: 0.1, duration: 400.ms)
                                .fadeIn(delay: 300.ms),
                            SizedBox(height: 24.h),

                            // Profile Info Section
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? Colors.white.withOpacity(0.05)
                                    : Colors.grey[50]!,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.translate(
                                        'profile_info') ??
                                        'Profile Information',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Tajawal',
                                      color: isDarkMode
                                          ? Colors.white
                                          : Color(0xFF2D3748),
                                      // Elegant dark gray
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 2.r,
                                          offset: Offset(0, 1.h),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: 16.h),

                                  // Bio field
                                  _buildProfileField(
                                    context: context,
                                    icon: Icons.description_outlined,
                                    labelKey: 'bio',
                                    value: user.bio ?? '',
                                    maxLines: 3,
                                  ).animate().fadeIn(delay: 400.ms),
                                  SizedBox(height: 12.h),

                                  // Email field
                                  _buildProfileField(
                                    context: context,
                                    icon: Icons.email_outlined,
                                    labelKey: 'email',
                                    value: user.email ?? '',
                                  ).animate().fadeIn(delay: 450.ms),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),

                            // Skills Sections
                            Column(
                              children: [
                                _buildSkillsChipsSection(
                                  context: context,
                                  titleKey: 'skills_i_have',
                                  skills: skillsHave,
                                  color: Colors.green,
                                  icon: Icons.check_circle,
                                  user: user,
                                ).animate().fadeIn(delay: 500.ms),
                                SizedBox(height: 16.h),
                                _buildSkillsChipsSection(
                                  context: context,
                                  titleKey: 'skills_i_want_to_learn',
                                  skills: skillsWant,
                                  color: Colors.blue,
                                  icon: Icons.school,
                                  user: user,
                                ).animate().fadeIn(delay: 550.ms),
                              ],
                            ),
                            SizedBox(height: 24.h),

                            // Action Buttons
                            _buildActionButtons(context, user, cubit)
                                .animate()
                                .fadeIn(delay: 600.ms),

                            // Bottom padding
                            SizedBox(height: 20.h), // Increased bottom padding
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Loading state
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? LinearGradient(
                colors: [
                  Color(0xFF121212),
                  Color(0xFF1E1E1E),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
                  : LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.secondaryColor,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80.r,
                    height: 80.r,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    AppLocalizations.of(context)!.translate(
                        'loading_profile') ?? 'Loading Profile...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}