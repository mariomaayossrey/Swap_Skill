import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';

class ChallengeDetailsScreen extends StatefulWidget {
  final String challengeName;
  final int challengeScore;
  final int totalScore;
  final Map<String, dynamic> skillsProgress;
  final DateTime completedDate;
  final bool isDarkMode;

  const ChallengeDetailsScreen({
    Key? key,
    required this.challengeName,
    required this.challengeScore,
    required this.totalScore,
    required this.skillsProgress,
    required this.completedDate,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<ChallengeDetailsScreen> createState() => _ChallengeDetailsScreenState();
}

class _ChallengeDetailsScreenState extends State<ChallengeDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    // Get the color for the overall score card
    final overallScoreColor = _getOverallScoreCardColor(widget.totalScore);
    final overallScoreGradient = _getOverallScoreGradient(widget.totalScore);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.challengeName,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
          ),
        ),
        centerTitle: true,
        backgroundColor: widget.isDarkMode ? AppColors.darkCard : Colors.transparent,
        elevation: 2,
        shadowColor: widget.isDarkMode ? Colors.black : Colors.grey[100],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.r),
            bottomRight: Radius.circular(20.r),
          ),
        ),
        leading: IconButton(
          icon: Icon(
            isArabic ? Icons.arrow_forward : Icons.arrow_back,
            color: widget.isDarkMode ? Colors.white : AppColors.darkBlue,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: widget.isDarkMode ? AppColors.darkBackground : Color(0xFFF8FAFD),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        child: Column(
          children: [
            // Score Overview Card with dynamic color
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              margin: EdgeInsets.only(bottom: 16.h),
              decoration: BoxDecoration(
                gradient: overallScoreGradient,
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: overallScoreColor.withOpacity(0.3),
                    blurRadius: 12.r,
                    spreadRadius: 1.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate('overall_score') ?? 'Overall Score',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white.withOpacity(0.95),
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    '${widget.totalScore}%',
                    style: TextStyle(
                      fontSize: 42.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Tajawal',
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // Score indicator with matching color
                  Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: widget.totalScore / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Colors.white.withOpacity(0.8),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Score level indicator
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getScoreLevelText(widget.totalScore),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCompactStatItem(
                        icon: Icons.star,
                        label: 'Points',
                        value: '${widget.challengeScore}/10',
                        color: Colors.white,
                      ),
                      _buildCompactStatItem(
                        icon: Icons.calendar_today,
                        label: 'Date',
                        value: _formatDate(widget.completedDate),
                        color: Colors.white,
                      ),
                      _buildCompactStatItem(
                        icon: Icons.assessment,
                        label: 'Skills',
                        value: '${widget.skillsProgress.length}',
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Performance Card - Compact
            _buildCompactSectionCard(
              title: 'Performance',
              icon: Icons.assessment,
              iconColor: overallScoreColor, // Use same color as overall score
              child: Column(
                children: [
                  _buildCompactPerformanceIndicator(widget.totalScore),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: overallScoreColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: overallScoreColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            color: overallScoreColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getPerformanceIcon(widget.totalScore),
                            color: overallScoreColor,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            _getPerformanceMessage(widget.totalScore),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: widget.isDarkMode
                                  ? Colors.white70
                                  : overallScoreColor.withOpacity(0.9),
                              fontFamily: 'Tajawal',
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Skills Breakdown Card - Compact
            _buildCompactSectionCard(
              title: 'Skills',
              icon: Icons.library_books,
              iconColor: Colors.blue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${widget.skillsProgress.length} skills',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: widget.isDarkMode ? Colors.white70 : Colors.grey[600],
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          'Details',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  ...widget.skillsProgress.entries.map((entry) {
                    final skill = entry.key;
                    final score = (entry.value as num).toDouble();
                    return _buildCompactSkillProgressItem(skill, score.toInt());
                  }).toList(),
                ],
              ),
            ),

            // Score Distribution Card - Compact
            _buildCompactSectionCard(
              title: 'Distribution',
              icon: Icons.pie_chart,
              iconColor: Colors.purple,
              child: Column(
                children: [
                  _buildCompactScoreDistribution(),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.purple.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Insights',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: widget.isDarkMode ? Colors.white : Colors.purple,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          _getPerformanceInsight(),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
                            fontFamily: 'Tajawal',
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Recommendations Card - Compact
            _buildCompactSectionCard(
              title: 'Tips',
              icon: Icons.lightbulb_outline,
              iconColor: Colors.amber,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCompactRecommendations(),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next Steps',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: widget.isDarkMode ? Colors.white : Colors.amber,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          _getNextSteps(),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
                            fontFamily: 'Tajawal',
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  // Helper methods for overall score card color
  Color _getOverallScoreCardColor(int score) {
    if (score >= 90) return Colors.green; // Excellent - Green
    if (score >= 80) return Colors.lightGreen; // Very Good - Light Green
    if (score >= 70) return Color(0xFF4CAF50); // Good - Green
    if (score >= 60) return Colors.orangeAccent; // Above Average - Orange
    if (score >= 50) return Colors.amber; // Average - Yellow/Amber
    if (score >= 40) return Colors.orange; // Below Average - Orange
    return Colors.redAccent; // Poor - Red
  }

  LinearGradient _getOverallScoreGradient(int score) {
    final baseColor = _getOverallScoreCardColor(score);

    if (score >= 90) {
      // Excellent - Green gradient
      return LinearGradient(
        colors: [
          Colors.green.withOpacity(0.9),
          Color(0xFF4CAF50).withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (score >= 80) {
      // Very Good - Light Green gradient
      return LinearGradient(
        colors: [
          Colors.lightGreen.withOpacity(0.9),
          Colors.green.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (score >= 70) {
      // Good - Green gradient
      return LinearGradient(
        colors: [
          Color(0xFF4CAF50).withOpacity(0.9),
          Color(0xFF8BC34A).withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (score >= 60) {
      // Above Average - Orange gradient
      return LinearGradient(
        colors: [
          Colors.orangeAccent.withOpacity(0.9),
          Colors.orange.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (score >= 50) {
      // Average - Yellow/Amber gradient
      return LinearGradient(
        colors: [
          Colors.amber.withOpacity(0.9),
          Colors.orange.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (score >= 40) {
      // Below Average - Orange gradient
      return LinearGradient(
        colors: [
          Colors.orange.withOpacity(0.9),
          Colors.deepOrange.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      // Poor - Red gradient
      return LinearGradient(
        colors: [
          Colors.redAccent.withOpacity(0.9),
          Colors.red.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }

  String _getScoreLevelText(int score) {
    if (score >= 90) return 'EXCELLENT ★';
    if (score >= 80) return 'VERY GOOD';
    if (score >= 70) return 'GOOD';
    if (score >= 60) return 'ABOVE AVERAGE';
    if (score >= 50) return 'AVERAGE';
    if (score >= 40) return 'BELOW AVERAGE';
    return 'NEEDS IMPROVEMENT';
  }

  // Rest of the helper methods remain the same...
  Widget _buildCompactSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        color: widget.isDarkMode ? AppColors.darkCard : Colors.white,
        child: Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: widget.isDarkMode ? Colors.white : AppColors.darkBlue,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16.sp),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: color.withOpacity(0.9),
            fontFamily: 'Tajawal',
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: color,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  Widget _buildCompactPerformanceIndicator(int score) {
    final scoreColor = _getOverallScoreCardColor(score);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your Score',
              style: TextStyle(
                fontSize: 15.sp,
                color: widget.isDarkMode ? Colors.white : Colors.black,
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: scoreColor.withOpacity(0.2),
                ),
              ),
              child: Text(
                '$score%',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Container(
          height: 8.h,
          decoration: BoxDecoration(
            color: widget.isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: score / 100,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    scoreColor,
                    scoreColor.withOpacity(0.7),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactSkillProgressItem(String skill, int score) {
    final scoreColor = _getOverallScoreCardColor(score);
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scoreColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: scoreColor.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  skill,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: widget.isDarkMode ? Colors.white : AppColors.darkBlue,
                    fontFamily: 'Tajawal',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: scoreColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: scoreColor.withOpacity(0.2),
                  ),
                ),
                child: Text(
                  '$score%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              color: widget.isDarkMode
                  ? Colors.white.withOpacity(0.1)
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(3.r),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: score / 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      scoreColor,
                      scoreColor.withOpacity(0.7),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(
                _getSkillIcon(score),
                size: 12.sp,
                color: scoreColor,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  _getSkillFeedback(score),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: widget.isDarkMode ? Colors.white60 : Colors.grey[600],
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactScoreDistribution() {
    final skillsCount = widget.skillsProgress.length;
    final advancedCount = widget.skillsProgress.values
        .where((score) => (score as num).toDouble() >= 80)
        .length;
    final intermediateCount = widget.skillsProgress.values
        .where((score) =>
    (score as num).toDouble() >= 50 && (score as num).toDouble() < 80)
        .length;
    final beginnerCount = widget.skillsProgress.values
        .where((score) => (score as num).toDouble() < 50)
        .length;

    return Column(
      children: [
        Container(
          height: 6.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green,
                Colors.orange,
                Colors.deepOrangeAccent,
              ],
              stops: skillsCount == 0 ? [0.0, 0.0, 0.0] : [
                advancedCount / skillsCount,
                (advancedCount + intermediateCount) / skillsCount,
                1.0,
              ],
            ),
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildCompactDistributionCategory(
              'Advanced',
              advancedCount,
              Colors.green,
            ),
            _buildCompactDistributionCategory(
              'Intermediate',
              intermediateCount,
              Colors.orange,
            ),
            _buildCompactDistributionCategory(
              'Beginner',
              beginnerCount,
              Colors.deepOrangeAccent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactDistributionCategory(
      String level,
      int count,
      Color color,
      ) {
    return Column(
      children: [
        Container(
          width: 50.r,
          height: 50.r,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.2), width: 1.5.w),
          ),
          child: Center(
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          level,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: widget.isDarkMode ? Colors.white : color,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  Widget _buildCompactRecommendations() {
    final lowSkills = widget.skillsProgress.entries
        .where((entry) => (entry.value as num).toDouble() < 50)
        .take(2)
        .map((entry) => entry.key)
        .toList();

    final highSkills = widget.skillsProgress.entries
        .where((entry) => (entry.value as num).toDouble() >= 80)
        .take(2)
        .map((entry) => entry.key)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (highSkills.isNotEmpty)
          _buildCompactTipItem(
            icon: Icons.star,
            iconColor: Colors.green,
            content: 'Strengths: ${highSkills.join(', ')}',
          ),
        if (lowSkills.isNotEmpty) ...[
          if (highSkills.isNotEmpty) SizedBox(height: 8.h),
          _buildCompactTipItem(
            icon: Icons.warning,
            iconColor: Colors.deepOrangeAccent,
            content: 'Improve: ${lowSkills.join(', ')}',
          ),
        ],
      ],
    );
  }

  Widget _buildCompactTipItem({
    required IconData icon,
    required Color iconColor,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 16.sp,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            content,
            style: TextStyle(
              fontSize: 13.sp,
              color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
              fontFamily: 'Tajawal',
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  IconData _getPerformanceIcon(int score) {
    if (score >= 80) return Icons.celebration;
    if (score >= 60) return Icons.thumb_up;
    return Icons.lightbulb;
  }

  String _getPerformanceMessage(int score) {
    if (score >= 80) return 'Excellent work! Keep it up.';
    if (score >= 60) return 'Good progress! Stay consistent.';
    return 'Keep learning! Every step counts.';
  }

  IconData _getSkillIcon(int score) {
    if (score >= 80) return Icons.star;
    if (score >= 60) return Icons.check_circle;
    if (score >= 50) return Icons.trending_up;
    return Icons.lightbulb_outline;
  }

  String _getSkillFeedback(int score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 50) return 'Basic';
    return 'Needs work';
  }

  String _getPerformanceInsight() {
    final advancedCount = widget.skillsProgress.values
        .where((score) => (score as num).toDouble() >= 80)
        .length;
    final totalSkills = widget.skillsProgress.length;

    if (advancedCount == totalSkills) {
      return 'Perfect! You mastered all skills.';
    } else if (advancedCount >= totalSkills * 0.7) {
      return 'Strong performance across most areas.';
    } else if (advancedCount >= totalSkills * 0.5) {
      return 'Good balance, some areas to improve.';
    } else {
      return 'Focus on foundational skills first.';
    }
  }

  String _getNextSteps() {
    if (widget.totalScore >= 80) {
      return 'Try advanced challenges to push further.';
    } else if (widget.totalScore >= 60) {
      return 'Review lower-scoring areas and practice.';
    } else {
      return 'Start with basics and build gradually.';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}