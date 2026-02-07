import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/services/ChallengeService.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

import 'ChallengeDetails.dart';

class ChallengePointsScreen extends StatefulWidget {
  const ChallengePointsScreen({Key? key}) : super(key: key);

  @override
  State<ChallengePointsScreen> createState() => _ChallengePointsScreenState();
}

class _ChallengePointsScreenState extends State<ChallengePointsScreen> {
  final ChallengeService _challengeService = ChallengeService();
  List<Map<String, dynamic>> _challenges = [];
  bool _isLoading = true;
  Map<String, List<Map<String, dynamic>>> _groupedChallenges = {};

  @override
  void initState() {
    super.initState();
    // We'll load challenges after the widget is built
  }

  Future<void> _loadChallenges() async {
    try {
      final challenges = await _challengeService.getUserChallenges();
      setState(() {
        _challenges = challenges;
        _groupChallenges();
      });
    } catch (e) {
      print('Error loading challenges: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _groupChallenges() {
    _groupedChallenges = {};

    for (var challenge in _challenges) {
      final challengeId = challenge['challengeId'] as String?;
      if (challengeId != null) {
        if (!_groupedChallenges.containsKey(challengeId)) {
          _groupedChallenges[challengeId] = [];
        }
        _groupedChallenges[challengeId]!.add(challenge);
      }
    }
  }

  String _getDateFormatted(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildChallengeCard(
      BuildContext context,
      String challengeId,
      List<Map<String, dynamic>> challengeHistory,
      ) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    // Add responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final fontSizeMultiplier = isSmallScreen ? 0.85 : 1.0;

    // Get the latest challenge result
    final latestChallenge = challengeHistory.first;
    final challengeName = latestChallenge['challengeName'] as String? ?? challengeId;
    final challengeScore = latestChallenge['challengeScore'] as int? ?? 0;
    final totalScore = latestChallenge['totalScore'] as int? ?? 0;
    final skillsProgress = Map<String, dynamic>.from(
      latestChallenge['skillsProgress'] ?? {},
    );

    // Handle date conversion
    DateTime completedDate = DateTime.now();
    final completedAt = latestChallenge['completedAt'];

    if (completedAt != null) {
      if (completedAt is Timestamp) {
        completedDate = completedAt.toDate();
      } else if (completedAt is String) {
        try {
          completedDate = DateTime.parse(completedAt);
        } catch (e) {
          print('Error parsing date string: $e');
          completedDate = DateTime.now();
        }
      } else if (completedAt is DateTime) {
        completedDate = completedAt;
      }
    }

    return Card(
      margin: EdgeInsets.only(bottom: 16.h),
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      color: isDarkMode ? AppColors.darkCard : Colors.white,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChallengeDetailsScreen(
                challengeName: challengeName,
                challengeScore: challengeScore,
                totalScore: totalScore,
                skillsProgress: skillsProgress,
                completedDate: completedDate,
                isDarkMode: isDarkMode,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDarkMode
                  ? [
                AppColors.darkCard.withOpacity(0.9),
                AppColors.darkCard.withOpacity(0.7),
              ]
                  : [
                Colors.white,
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with challenge name and score
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor.withOpacity(0.1),
                            AppColors.secondaryColor.withOpacity(0.05),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        challengeName,
                        style: TextStyle(
                          fontSize: 18.sp * fontSizeMultiplier,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : AppColors.darkBlue,
                          fontFamily: 'Tajawal',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    flex: 1,
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 70.w * (isSmallScreen ? 0.9 : 1.0),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w * (isSmallScreen ? 0.9 : 1.0),
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getScoreColor(challengeScore).withOpacity(0.9),
                            _getScoreColor(challengeScore).withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(25.r),
                        boxShadow: [
                          BoxShadow(
                            color: _getScoreColor(challengeScore).withOpacity(0.3),
                            blurRadius: 10.r,
                            spreadRadius: 1.r,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.star,
                            color: Colors.white,
                            size: 16.sp * fontSizeMultiplier,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              '$challengeScore/10',
                              style: TextStyle(
                                fontSize: 14.sp * fontSizeMultiplier,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontFamily: 'Tajawal',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // Score progress bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 14.sp * fontSizeMultiplier,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white70 : AppColors.darkBlue.withOpacity(0.8),
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getScoreColor(totalScore).withOpacity(0.2),
                              _getScoreColor(totalScore).withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15.r),
                          border: Border.all(
                            color: _getScoreColor(totalScore).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.percent,
                              size: 12.sp * fontSizeMultiplier,
                              color: _getScoreColor(totalScore),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '$totalScore%',
                              style: TextStyle(
                                fontSize: 14.sp * fontSizeMultiplier,
                                fontWeight: FontWeight.bold,
                                color: _getScoreColor(totalScore),
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: totalScore / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getScoreColor(totalScore),
                              _getScoreColor(totalScore).withOpacity(0.7),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                          boxShadow: [
                            BoxShadow(
                              color: _getScoreColor(totalScore).withOpacity(0.4),
                              blurRadius: 4.r,
                              spreadRadius: 1.r,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Skills progress
              Text(
                AppLocalizations.of(context)!.translate('skills_progress') ?? 'Skills Progress',
                style: TextStyle(
                  fontSize: 16.sp * fontSizeMultiplier,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : AppColors.darkBlue,
                  fontFamily: 'Tajawal',
                ),
              ),

              SizedBox(height: 10.h),

              // Skills chips
              if (skillsProgress.isNotEmpty)
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: skillsProgress.entries.map((entry) {
                    final skill = entry.key;
                    final score = (entry.value as num).toDouble();
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getScoreColor(score.toInt()).withOpacity(0.15),
                            _getScoreColor(score.toInt()).withOpacity(0.08),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: _getScoreColor(score.toInt()).withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _getScoreColor(score.toInt()).withOpacity(0.1),
                            blurRadius: 4.r,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              skill,
                              style: TextStyle(
                                fontSize: 12.sp * fontSizeMultiplier,
                                color: _getScoreColor(score.toInt()),
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Tajawal',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: _getScoreColor(score.toInt()).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              '${score.toInt()}%',
                              style: TextStyle(
                                fontSize: 10.sp * fontSizeMultiplier,
                                fontWeight: FontWeight.bold,
                                color: _getScoreColor(score.toInt()),
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(
                    'No skills recorded',
                    style: TextStyle(
                      fontSize: 14.sp * fontSizeMultiplier,
                      color: isDarkMode ? Colors.white60 : Colors.grey[500],
                      fontFamily: 'Tajawal',
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),

              SizedBox(height: 16.h),

              // Footer with date and attempts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.white.withOpacity(0.1) : AppColors.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          size: 14.sp * fontSizeMultiplier,
                          color: isDarkMode ? Colors.white70 : AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        _getDateFormatted(completedDate),
                        style: TextStyle(
                          fontSize: 13.sp * fontSizeMultiplier,
                          fontWeight: FontWeight.w500,
                          color: isDarkMode ? Colors.white70 : Colors.grey[700],
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ],
                  ),

                  if (challengeHistory.length > 1)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.withOpacity(0.2),
                            Colors.blueAccent.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Colors.blue.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.replay,
                            size: 12.sp * fontSizeMultiplier,
                            color: Colors.blue,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${challengeHistory.length} attempts',
                            style: TextStyle(
                              fontSize: 12.sp * fontSizeMultiplier,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return Colors.lightGreen;
    if (score >= 70) return Color(0xFF4CAF50);
    if (score >= 60) return Colors.orangeAccent;
    if (score >= 50) return Colors.amber;
    return Colors.deepOrangeAccent;
  }

  Widget _buildEmptyState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140.r,
              height: 140.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [
                    AppColors.darkPrimaryColor,
                    AppColors.darkSecondaryColor,
                  ]
                      : [
                    AppColors.primaryColor,
                    AppColors.secondaryColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 20.r,
                    spreadRadius: 5.r,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.emoji_events_outlined,
                  size: 70.sp,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              AppLocalizations.of(context)!.translate('no_challenges_yet') ?? 'No Challenges Yet',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : AppColors.darkBlue,
                fontFamily: 'Tajawal',
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!.translate('start_quizzes_to_earn_points') ??
                  'Start taking quizzes to earn challenge points and track your progress here!',
              style: TextStyle(
                fontSize: 16.sp,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
                fontFamily: 'Tajawal',
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 40.w,
                  vertical: 16.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
                elevation: 6,
                shadowColor: AppColors.primaryColor.withOpacity(0.4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.explore, size: 20.sp),
                  SizedBox(width: 10.w),
                  Text(
                    AppLocalizations.of(context)!.translate('explore_challenges') ?? 'Explore Challenges',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.translate('challenge_points_history') ??
              'Challenge Points History',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: isDarkMode ? AppColors.darkCard : Colors.transparent,
        elevation: 4,
        shadowColor: isDarkMode ? Colors.black : Colors.grey[200],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25.r),
            bottomRight: Radius.circular(25.r),
          ),
        ),
        leading: IconButton(
          icon: Icon(
            isArabic ? Icons.arrow_forward : Icons.arrow_back,
            color: isDarkMode ? Colors.white : AppColors.darkBlue,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: isDarkMode ? AppColors.darkBackground : Color(0xFFF8FAFD),
      body: _isLoading
          ? Center(
        child: Container(
          width: 80.r,
          height: 80.r,
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryColor.withOpacity(0.1),
                AppColors.secondaryColor.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: CircularProgressIndicator(
            color: AppColors.primaryColor,
            strokeWidth: 3.w,
          ),
        ),
      )
          : _challenges.isEmpty
          ? _buildEmptyState(context)
          : SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.w),
              margin: EdgeInsets.only(bottom: 24.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [
                    AppColors.darkCard,
                    AppColors.darkSurface,
                  ]
                      : [
                    AppColors.primaryColor.withOpacity(0.9),
                    AppColors.secondaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25.r),
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.4)
                        : AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 20.r,
                    spreadRadius: 2.r,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.translate('total_challenges') ??
                            'Total Challenges',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: isDarkMode ? Colors.white70 : Colors.white.withOpacity(0.9),
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${_groupedChallenges.length}',
                        style: TextStyle(
                          fontSize: 36.sp,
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
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_up,
                              size: 14.sp,
                              color: Colors.white,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Challenge Points',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.2),
                          blurRadius: 10.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: Colors.white,
                      size: 40.sp,
                    ),
                  ),
                ],
              ),
            ),

            // Challenges list title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Row(
                children: [
                  Container(
                    width: 4.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.secondaryColor,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    AppLocalizations.of(context)!.translate('your_challenges') ??
                        'Your Challenges',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: isDarkMode ? Colors.white : AppColors.darkBlue,
                      fontFamily: 'Tajawal',
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Challenges list
            ..._groupedChallenges.entries.map((entry) {
              return _buildChallengeCard(
                context,
                entry.key,
                entry.value,
              );
            }).toList(),

            SizedBox(height: 32.h),

            // Decorative footer
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Text(
                  'Keep Learning • Keep Growing',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: isDarkMode ? Colors.white60 : Colors.grey[500],
                    fontFamily: 'Tajawal',
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load challenges when the widget is ready
    if (_isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadChallenges();
      });
    }
  }
}