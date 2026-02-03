import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/features/profile/screens/QuizScreen.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/services/SkillsApiService.dart';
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
  late final SkillsApiService _skillsApi;
  late final FirebaseUserService _firebaseService;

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
    _firebaseService = FirebaseUserService();
    _loadChallengeProgress();
  }

  String get _langCode{
    return Localizations.localeOf(context).languageCode;
  }

  bool get _isArabic {
    return _langCode == 'ar';
  }

  Future<void> _loadChallengeProgress() async {
    try {
      final currentUser = await _firebaseService.getCurrentUser();
      if (currentUser == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final progress = await _firebaseService.getChallengeProgress(
        userId: currentUser.id,
        techGroupId: widget.techGroup.header['en']!,
      );

      if (progress != null) {
        setState(() {
          _skillsProgress = Map<String, int>.from(progress['skillsProgress'] ?? {});
          _challengeCompleted = progress['isCompleted'] == true;
          _totalScore = progress['totalScore'] ?? 0;
          _bonusPoints = progress['bonusPoints'] ?? 0;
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
          SnackBar(content: Text('Failed to load questions: $e')),
        );
      }
    }
  }

  Future<void> _updateSkillProgress(String skill, int score) async {
    final currentUser = await _firebaseService.getCurrentUser();
    if (currentUser == null) return;

    if (_skillsProgress == null) {
      _skillsProgress = {};
    }

    // تحديث نتيجة المهارة
    _skillsProgress![skill] = score;

    // تحديث skillScore في الملف الشخصي
    await _firebaseService.updateSkillScore(
      userId: currentUser.id,
      skillName: skill,
      score: score.toDouble(),
    );

    // حساب إحصائيات التحدي
    final allCompleted = widget.techGroup.skills.every(
            (s) => (_skillsProgress?[s] ?? 0) >= 70
    );

    final totalScore = _skillsProgress!.values.fold(0, (sum, s) => sum + s);
    final averageScore = totalScore ~/ widget.techGroup.skills.length;
    final bonusPoints = allCompleted ? _calculateBonus(averageScore) : 0;

    // حفظ تقدم التحدي
    await _firebaseService.updateChallengeProgress(
      userId: currentUser.id,
      techGroupId: widget.techGroup.header['en']!,
      techGroupName: widget.techGroup.getHeader(_langCode),
      skillsProgress: _skillsProgress!,
      isCompleted: allCompleted,
      totalScore: averageScore,
      bonusPoints: bonusPoints,
    );

    // إعادة تحميل البيانات
    await _loadChallengeProgress();

    // عرض رسالة إكمال التحدي
    if (allCompleted && mounted) {
      _showChallengeCompletionDialog(bonusPoints);
    }
  }

  int _calculateBonus(int averageScore) {
    if (averageScore >= 90) return 150;
    if (averageScore >= 80) return 100;
    if (averageScore >= 70) return 50;
    return 0;
  }

  void _showChallengeCompletionDialog(int bonusPoints) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber),
            SizedBox(width: 10),
            Text(AppLocalizations.of(context)!.translate('challenge_completed')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.translate('congrats_challenge_complete'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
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
                    '+$bonusPoints',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.translate('bonus_points'),
                    style: TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.translate('ok')),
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
    final progress = completedCount / totalCount;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isArabic ? 'تقدم التحدي' : 'Challenge Progress',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: widget.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              if (_challengeCompleted)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: Colors.green, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        AppLocalizations.of(context)!.translate('completed'),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),

          // شريط التقدم
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: _challengeCompleted ? Colors.green : AppColors.primaryColor,
            minHeight: 8.h,
          ),
          SizedBox(height: 8.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount/$totalCount ${_isArabic ? 'مهارة مكتملة' : 'Skills Completed'}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey,
                ),
              ),
              if (_totalScore > 0)
                Text(
                  '${_totalScore}%',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: _getScoreColor(_totalScore),
                  ),
                ),
            ],
          ),

          // عرض البونص إذا كان هناك
          if (_bonusPoints > 0)
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: Row(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 16.sp),
                  SizedBox(width: 8.w),
                  Text(
                    '+$_bonusPoints ${_isArabic ? 'نقطة بونص' : 'Bonus Points'}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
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

  List<Color> _getSkillGradient(int? score) {
    if (score == null) {
      return [AppColors.primaryColor, AppColors.secondaryColor];
    } else if (score >= 70) {
      return [Colors.green, Colors.green.shade700];
    } else if (score >= 50) {
      return [Colors.orange, Colors.orange.shade700];
    } else {
      return [Colors.red, Colors.red.shade700];
    }
  }

  String _getSkillStatusText(int? score) {
    if (score == null) return _isArabic ? 'ابدأ الكويز' : 'Start Quiz';
    if (score >= 70) return _isArabic ? 'ممتاز' : 'Excellent';
    if (score >= 50) return _isArabic ? 'جيد' : 'Good';
    return _isArabic ? 'تحتاج تحسين' : 'Needs Improvement';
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
              // وصف المجموعة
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

              // تقدم التحدي
              _buildChallengeHeader(),

              SizedBox(height: 24.h),

              // المهارات
              Text(
                _isArabic ? "المهارات والتقنيات" : "Skills & Technologies",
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
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                    color: widget.isDarkMode ? Colors.white : Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  _getSkillStatusText(score),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: _getSkillStatusColor(score),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // عرض النتيجة إذا كانت موجودة
                          if (score != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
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
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: _getSkillStatusColor(score),
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _isArabic ? 'ابدأ' : 'Start',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 30.h),

              // نصيحة لاستكمال التحدي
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
                          _isArabic
                              ? 'احصل على 70% أو أكثر في كل مهارة لإكمال التحدي والفوز بنقاط البونص!'
                              : 'Get 70% or more on each skill to complete the challenge and win bonus points!',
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