import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/features/profile/screens/QuizScreen.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/services/SkillsApiService.dart';
import '../../../../core/services/ChallengeService.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../data/mappers/TechGroup.dart';

class TechGroupDetailsPage extends StatefulWidget {
  final TechGroup techGroup;
  final bool isDarkMode;

  const TechGroupDetailsPage({
    super.key,
    required this.techGroup,
    required this.isDarkMode,
  });

  @override
  State<TechGroupDetailsPage> createState() => _TechGroupDetailsPageState();
}

class _TechGroupDetailsPageState extends State<TechGroupDetailsPage> {
  late final ChallengeService _challengeService;
  late final SkillsApiService _skillsApi;

  Map<String, int>? _skillsProgress;
  bool _isLoading = true;
  bool _challengeCompleted = false;
  int _totalScore = 0;
  int _bonusPoints = 0;

  @override
  void initState() {
    super.initState();
    _skillsApi = SkillsApiService(
      baseUrl: 'https://swapskillapi-production.up.railway.app',
    );
    _challengeService = ChallengeService();
    _loadChallengeProgress();
  }

  String get _langCode => Localizations.localeOf(context).languageCode;
  bool get _isArabic => _langCode == 'ar';

  Future<void> _loadChallengeProgress() async {
    try {
      final progress = await _challengeService.getChallengeProgress(
        widget.techGroup.header['en']!,
      );

      if (progress != null) {
        setState(() {
          _skillsProgress = Map<String, int>.from(progress['skillsProgress'] ?? {});
          _challengeCompleted = progress['isCompleted'] == true;
          _totalScore = progress['totalScore'] ?? 0;
          _bonusPoints = progress['challengeScore'] ?? 0;
        });
      }
    } catch (e) {
      print('Error loading challenge progress: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSkillTap(String skill) async {
    try {
      final questions = await _skillsApi.fetchQuestionsByName(skill);
      if (!mounted) return;

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            questions: questions,
            skillName: skill,
            sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
          ),
        ),
      );

      if (result != null && mounted) {
        await _updateSkillProgress(skill, result.toInt());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.translate('failed_to_load_questions'))),
        );
      }
    }
  }

  int _calculateChallengeScore(int percentage) {
    if (percentage >= 90) return 10;
    if (percentage >= 80) return 9;
    if (percentage >= 70) return 8;
    if (percentage >= 60) return 7;
    if (percentage >= 50) return 6;
    if (percentage >= 40) return 5;
    if (percentage >= 30) return 4;
    if (percentage >= 20) return 3;
    if (percentage >= 10) return 2;
    return 1;
  }

  Future<void> _updateSkillProgress(String skill, int score) async {
    final user = await FirebaseUserService().getCurrentUser();
    if (user == null) return;

    _skillsProgress ??= {};
    _skillsProgress![skill] = score;

    final allCompleted = widget.techGroup.skills.every(
          (s) => (_skillsProgress?[s] ?? 0) >= 0,
    );

    if (allCompleted) {
      final totalFrom100 = _skillsProgress!.values.fold(0, (sum, s) => sum + s);
      final averageFrom100 = totalFrom100 ~/ widget.techGroup.skills.length;
      final challengeScoreFrom10 = _calculateChallengeScore(score);

      await _challengeService.updateChallengeProgress(
        challengeId: widget.techGroup.header['en']!,
        challengeName: widget.techGroup.getHeader(_langCode),
        skillsProgress: _skillsProgress!,
        totalScore: averageFrom100,
        challengeScore: challengeScoreFrom10,
      );

      await _loadChallengeProgress();

      if (mounted) {
        _showChallengeCompletionDialog(score, challengeScoreFrom10);
      }
    } else {
      _skillsProgress![skill] = score;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.translate('you_scored')} $score% ${AppLocalizations.of(context)!.translate('in')} $skill',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showChallengeCompletionDialog(int score, int challengeScore) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber),
            SizedBox(width: 10),
            Text(AppLocalizations.of(context)!.translate('skill_completed')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue),
              ),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate('your_score'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '$score%',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: _getScoreColor(score),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate('bonus_earned'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '+',
                        style: TextStyle(
                          fontSize: 32,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        '$challengeScore',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        '/10',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    AppLocalizations.of(context)!.translate('challenge_points'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),


          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.translate('close'),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildChallengeHeader() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    final completedCount = _skillsProgress?.length ?? 0;
    final totalCount = widget.techGroup.skills.length;
    final bool isFullyCompleted = completedCount == totalCount;
    final double progress = totalCount == 0 ? 0 : completedCount / totalCount;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: widget.isDarkMode
            ? AppColors.darkText.withOpacity(0.1)
            : AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Use Column for better layout on small screens
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context)!
                          .translate('challenge_progress'),
                      style: TextStyle(
                        fontSize: 16.sp, // Reduced font size
                        fontWeight: FontWeight.bold,
                        color: widget.isDarkMode ? Colors.white : Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  SizedBox(width: 8.w), // Add spacing

                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w, // Reduced padding
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isFullyCompleted
                            ? Colors.green.withOpacity(0.1)
                            : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isFullyCompleted ? Colors.green : Colors.orange,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isFullyCompleted
                                ? Icons.verified
                                : Icons.hourglass_empty,
                            color: isFullyCompleted
                                ? Colors.green
                                : Colors.orange,
                            size: 12.sp, // Reduced icon size
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text(
                              isFullyCompleted
                                  ? AppLocalizations.of(context)!
                                  .translate('completed')
                                  : AppLocalizations.of(context)!
                                  .translate('not_completed'),
                              style: TextStyle(
                                fontSize: 10.sp, // Reduced font size
                                fontWeight: FontWeight.bold,
                                color: isFullyCompleted
                                    ? Colors.green
                                    : Colors.orange,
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
            ],
          ),

          SizedBox(height: 12.h),

          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: isFullyCompleted
                ? Colors.green
                : AppColors.primaryColor,
            minHeight: 8.h,
          ),

          SizedBox(height: 8.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '$completedCount/$totalCount ${AppLocalizations.of(context)!.translate('skills_completed')}',
                  style: TextStyle(
                    fontSize: 12.sp, // Reduced font size
                    color: Colors.grey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_totalScore > 0)
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$_totalScore%',
                        style: TextStyle(
                          fontSize: 14.sp, // Reduced font size
                          fontWeight: FontWeight.bold,
                          color: _getScoreColor(_totalScore),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }


  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getSkillStatusText(int? score) {
    if (score == null) return AppLocalizations.of(context)!.translate('start_quiz');
    if (score >= 70) return AppLocalizations.of(context)!.translate('excellent');
    if (score >= 50) return AppLocalizations.of(context)!.translate('good');
    return AppLocalizations.of(context)!.translate('needs_improvement');
  }

  Color _getSkillStatusColor(int? score) {
    if (score == null) return Colors.blue;
    if (score >= 70) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDarkMode ? const Color(0xFF0F172A) : Colors.white;
    final cardColor = widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white;

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              color: widget.isDarkMode
                  ? AppColors.darkText.withOpacity(0.15)
                  : AppColors.primaryColor,
            ),
          ),
          title: Text(
            widget.techGroup.getHeader(_langCode),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  widget.techGroup.getDescription(_langCode),
                  style: TextStyle(
                    fontSize: 17.sp,
                    height: 1.7,
                    color: widget.isDarkMode ? Colors.white70 : Colors.grey.shade800,
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              _buildChallengeHeader(),
              SizedBox(height: 24.h),

              Text(
                AppLocalizations.of(context)!.translate('skills_technologies'),
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w600,
                  color: widget.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: 16.h),

              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.techGroup.skills.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final skill = widget.techGroup.skills[index];
                  final score = _skillsProgress?[skill];

                  return InkWell(
                    onTap: () => _handleSkillTap(skill),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getSkillStatusColor(score).withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  skill,
                                  style: TextStyle(
                                    fontSize: 16.sp, // Reduced font size
                                    fontWeight: FontWeight.w600,
                                    color: widget.isDarkMode ? Colors.white : Colors.black,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  _getSkillStatusText(score),
                                  style: TextStyle(
                                    fontSize: 12.sp, // Reduced font size
                                    color: _getSkillStatusColor(score),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: 8.w), // Add spacing between text and button

                          if (score != null)
                            Container(
                              constraints: BoxConstraints(
                                minWidth: 60.w, // Minimum width for consistency
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w, // Reduced padding
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: _getSkillStatusColor(score).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getSkillStatusColor(score),
                                ),
                              ),
                              child: Text(
                                '$score%',
                                style: TextStyle(
                                  fontSize: 14.sp, // Reduced font size
                                  fontWeight: FontWeight.bold,
                                  color: _getSkillStatusColor(score),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          else
                            Container(
                              constraints: BoxConstraints(
                                minWidth: 70.w, // Minimum width for consistency
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w, // Reduced padding
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.translate('start'),
                                style: TextStyle(
                                  fontSize: 12.sp, // Reduced font size
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 30.h),

              if (!_challengeCompleted && (_skillsProgress?.isNotEmpty ?? false))
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: Colors.blue),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.translate('challenge_tip'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}