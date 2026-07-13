import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/features/profile/screens/QuizScreen.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/services/ai_service.dart';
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

  Map<String, int>? _skillsProgress;
  bool _isLoading = true;
  bool _challengeCompleted = false;
  int _totalScore = 0;
  int _bonusPoints = 0;

  bool _loadingQuiz = false;
  String? _loadingSkill;

  @override
  void initState() {
    super.initState();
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
      debugPrint('Error loading challenge progress: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleSkillTap(String skill) async {
    setState(() {
      _loadingQuiz = true;
      _loadingSkill = skill;
    });

    try {
      final questions = await AIService.generateQuestions(skill);

      if (!mounted) return;

      setState(() {
        _loadingQuiz = false;
        _loadingSkill = null;
      });

      final dynamic result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            questions: questions,
            skillName: skill,
            sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
          ),
        ),
      );

      if (result != null && result is num && mounted) {
        await _updateSkillProgress(skill, result.toInt());
      }
    } catch (e) {
      if (mounted) {
        setState(() { _loadingQuiz = false; _loadingSkill = null; });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error occurred while loading the quiz")),
        );
      }
    }
  }

  Future<void> _updateSkillProgress(String skill, int score) async {
    try {
      final user = await FirebaseUserService().getCurrentUser();
      if (user == null) return;

      _skillsProgress ??= {};
      _skillsProgress![skill] = score;

      final allCompleted = widget.techGroup.skills.every(
            (s) => (_skillsProgress?[s] ?? -1) >= 0,
      );

      final totalFrom100 = _skillsProgress!.values.fold(0, (sum, s) => sum + s);
      final averageFrom100 = totalFrom100 ~/ _skillsProgress!.length;
      final challengeScoreFrom10 = _calculateChallengeScore(averageFrom100);


      await _challengeService.updateChallengeProgress(
        challengeId: widget.techGroup.header['en']!,
        challengeName: widget.techGroup.getHeader(_langCode),
        skillsProgress: _skillsProgress!,
        totalScore: averageFrom100,
        challengeScore: challengeScoreFrom10,
      );

      await _loadChallengeProgress();

      if (mounted && allCompleted) {
        _showChallengeCompletionDialog(averageFrom100, challengeScoreFrom10);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Your progress in $skill has been saved successfully!")),
        );
      }
    } catch (e) {
      debugPrint("Error saving to Firestore: $e");
    }
  }

  int _calculateChallengeScore(int percentage) {
    if (percentage >= 90) return 10;
    if (percentage >= 50) return (percentage / 10).floor();
    return 1;
  }

  Widget _buildQuizLoadingOverlay() {
    if (!_loadingQuiz) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;

    return Container(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Container(
          width: 300.w,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLoadingDots(),
              SizedBox(height: 20.h),
              Text(
                loc.translate('ai_preparing_questions'),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: widget.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                _loadingSkill ?? '',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16.h),
              LinearProgressIndicator(
                backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingDots() {
    return SizedBox(
      height: 40.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            height: 12.w,
            width: 12.w,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(
                (DateTime.now().millisecondsSinceEpoch ~/ 500 + index) % 3 == 0 ? 1.0 : 0.3,
              ),
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSkillListItem(int index) {
    final loc = AppLocalizations.of(context)!;
    final skill = widget.techGroup.skills[index];
    final score = _skillsProgress?[skill];
    final isLoadingSkill = _loadingQuiz && _loadingSkill == skill;

    return InkWell(
      onTap: isLoadingSkill ? null : () => _handleSkillTap(skill),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLoadingSkill
                ? AppColors.primaryColor.withOpacity(0.5)
                : _getSkillStatusColor(score).withOpacity(0.3),
          ),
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
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: widget.isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    isLoadingSkill
                        ? loc.translate('generating_questions')
                        : _getSkillStatusText(score),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: isLoadingSkill ? AppColors.primaryColor : _getSkillStatusColor(score),
                    ),
                  ),
                ],
              ),
            ),
            if (isLoadingSkill)
              SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            else if (score != null)
              _buildScoreBadge(score)
            else
              _buildStartButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBadge(int score) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: _getSkillStatusColor(score).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getSkillStatusColor(score)),
      ),
      child: Text('$score%', style: TextStyle(color: _getSkillStatusColor(score), fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStartButton() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primaryColor, AppColors.secondaryColor]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppLocalizations.of(context)!.translate('start'),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildChallengeHeader() {
    final loc = AppLocalizations.of(context)!;
    final completedCount = _skillsProgress?.length ?? 0;
    final totalCount = widget.techGroup.skills.length;
    final bool isFullyCompleted = completedCount == totalCount;
    final double progress = totalCount == 0 ? 0 : completedCount / totalCount;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Colors.white.withOpacity(0.05) : AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.translate('challenge_progress'),
                style: TextStyle(fontWeight: FontWeight.bold, color: widget.isDarkMode ? Colors.white : Colors.black),
              ),
              Text('$completedCount/$totalCount', style: const TextStyle(color: Colors.grey)),
            ],
          ),
          SizedBox(height: 10.h),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.withOpacity(0.2),
            color: isFullyCompleted ? Colors.green : AppColors.primaryColor,
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) => score >= 80 ? Colors.green : (score >= 60 ? Colors.orange : Colors.red);

  Color _getSkillStatusColor(int? score) {
    if (score == null) return Colors.blue;
    return _getScoreColor(score);
  }

  String _getSkillStatusText(int? score) {
    final loc = AppLocalizations.of(context)!;
    if (score == null) return loc.translate('start_quiz');
    if (score >= 70) return loc.translate('excellent');
    if (score >= 50) return loc.translate('good');
    return loc.translate('needs_improvement');
  }

  void _showChallengeCompletionDialog(int score, int challengeScore) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(loc.translate('congratulations_challenge_completed')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.stars, color: Colors.amber, size: 60),
            SizedBox(height: 16.h),
            Text("${loc.translate('average_score')}: $score%"),
            Text("${loc.translate('bonus_points')}: +$challengeScore"),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(loc.translate('ok'))
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: widget.isDarkMode ? const Color(0xFF0F172A) : Colors.white,
            appBar: AppBar(
              title: Text(widget.techGroup.getHeader(_langCode)),
              backgroundColor: widget.isDarkMode ? Colors.transparent : AppColors.primaryColor,
              elevation: 0,
            ),
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(),
                  SizedBox(height: 24.h),
                  _buildChallengeHeader(),
                  SizedBox(height: 24.h),
                  Text(
                    loc.translate('skills_technologies'),
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: widget.isDarkMode ? Colors.white : Colors.black),
                  ),
                  SizedBox(height: 16.h),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.techGroup.skills.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) => _buildSkillListItem(index),
                  ),
                ],
              ),
            ),
          ),
          _buildQuizLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Text(
        widget.techGroup.getDescription(_langCode),
        style: TextStyle(fontSize: 15.sp, height: 1.6, color: widget.isDarkMode ? Colors.white70 : Colors.black87),
      ),
    );
  }
}