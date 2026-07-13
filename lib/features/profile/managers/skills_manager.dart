import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/core/entities/UserEntity.dart';
import 'package:swapskill/core/entities/Skill.dart';
import 'package:swapskill/core/services/ai_service.dart';
import 'package:swapskill/features/home/data/mappers/TechGroup.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import '../../../core/constants/colors.dart';
import '../screens/QuizScreen.dart';

class SkillsManager {
  final TextEditingController skillHaveController = TextEditingController();
  final TextEditingController skillWantController = TextEditingController();
  final FocusNode skillHaveFocusNode = FocusNode();
  final FocusNode skillWantFocusNode = FocusNode();

  List<String> selectedSkillsHave = [];
  List<String> selectedSkillsWant = [];
  List<String> availableSkills = [];
  List<String> filteredSkillsHave = [];
  List<String> filteredSkillsWant = [];
  List<TechGroup> techGroups = [];
  List<Skill> allSkills = [];
  List<String> selectedSkillsHaveIds = [];
  List<String> selectedSkillsWantIds = [];

  bool showSkillHaveSuggestions = false;
  bool showSkillWantSuggestions = false;
  String activeSkillInput = 'have';

  final Map<String, double> quizResults = {};

  void initializeSkills(UserEntity user) {
    selectedSkillsHave = user.skillsList != null ? List.from(user.skillsList!) : [];
    selectedSkillsWant = user.skillsWantToLearn != null ? List.from(user.skillsWantToLearn!) : [];
    selectedSkillsHaveIds = List.from(selectedSkillsHave);
    selectedSkillsWantIds = List.from(selectedSkillsWant);
  }

  void setupListeners({required VoidCallback onStateChanged}) {
    skillHaveFocusNode.addListener(() {
      if (skillHaveFocusNode.hasFocus && availableSkills.isNotEmpty) {
        activeSkillInput = 'have';
        showSkillHaveSuggestions = true;
        showSkillWantSuggestions = false;
        filteredSkillsHave = List.from(availableSkills);
        onStateChanged();
      } else if (!skillHaveFocusNode.hasFocus && skillHaveController.text.isEmpty) {
        showSkillHaveSuggestions = false;
        onStateChanged();
      }
    });

    skillWantFocusNode.addListener(() {
      if (skillWantFocusNode.hasFocus && availableSkills.isNotEmpty) {
        activeSkillInput = 'want';
        showSkillWantSuggestions = true;
        showSkillHaveSuggestions = false;
        filteredSkillsWant = List.from(availableSkills);
        onStateChanged();
      } else if (!skillWantFocusNode.hasFocus && skillWantController.text.isEmpty) {
        showSkillWantSuggestions = false;
        onStateChanged();
      }
    });

    skillHaveController.addListener(() {
      if (skillHaveController.text.isNotEmpty) {
        activeSkillInput = 'have';
        showSkillHaveSuggestions = true;
        showSkillWantSuggestions = false;
        _filterSkills(skillHaveController.text, 'have');
        onStateChanged();
      } else if (skillHaveFocusNode.hasFocus) {
        showSkillHaveSuggestions = true;
        filteredSkillsHave = List.from(availableSkills);
        onStateChanged();
      }
    });

    skillWantController.addListener(() {
      if (skillWantController.text.isNotEmpty) {
        activeSkillInput = 'want';
        showSkillWantSuggestions = true;
        showSkillHaveSuggestions = false;
        _filterSkills(skillWantController.text, 'want');
        onStateChanged();
      } else if (skillWantFocusNode.hasFocus) {
        showSkillWantSuggestions = true;
        filteredSkillsWant = List.from(availableSkills);
        onStateChanged();
      }
    });
  }

  void _filterSkills(String query, String type) {
    if (query.isEmpty) {
      if (type == 'have') {
        filteredSkillsHave = List.from(availableSkills);
      } else {
        filteredSkillsWant = List.from(availableSkills);
      }
    } else {
      final filtered = availableSkills
          .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
          .toList();
      if (type == 'have') {
        filteredSkillsHave = filtered;
      } else {
        filteredSkillsWant = filtered;
      }
    }
  }

  Future<void> loadTechGroups() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/tech_groups.json');
      final List<dynamic> jsonResponse = json.decode(jsonString);
      techGroups = jsonResponse.map((json) => TechGroup.fromJson(json)).toList();

      final Set<String> allSkillsSet = {};
      for (final group in techGroups) {
        allSkillsSet.addAll(group.skills);
      }

      availableSkills = allSkillsSet.toList();
      filteredSkillsHave = List.from(availableSkills);
      filteredSkillsWant = List.from(availableSkills);
    } catch (e) {
      availableSkills = [
        'Flutter', 'Dart', 'Java', 'Spring Boot', 'API', 'UI/UX', 'Database', 'Mobile Development',
      ];
      filteredSkillsHave = List.from(availableSkills);
      filteredSkillsWant = List.from(availableSkills);
    }
  }

  Future<void> convertUserSkillScoresToQuizResults(UserEntity user) async {
    if (user.skillScores == null || user.skillScores!.isEmpty) return;

    for (final entry in user.skillScores!.entries) {
      final matchingSkill = allSkills.firstWhere(
            (skill) => skill.name.toLowerCase() == entry.key.toLowerCase(),
        orElse: () => Skill(id: '', name: entry.key),
      );
      if (matchingSkill.id.isNotEmpty) {
        quizResults[matchingSkill.id] = entry.value;
      }
    }
  }

  Future<void> loadSkillIdsForExistingSkills() async {
    selectedSkillsHaveIds.clear();
    for (var skillName in selectedSkillsHave) {
      if (availableSkills.contains(skillName)) {
        selectedSkillsHaveIds.add(skillName);
      }
    }

    selectedSkillsWantIds.clear();
    for (var skillName in selectedSkillsWant) {
      if (availableSkills.contains(skillName)) {
        selectedSkillsWantIds.add(skillName);
      }
    }
  }

  void addSkill(String skill, List<String> targetList, String type, BuildContext context) {
    if (!availableSkills.contains(skill)) {
      _showErrorDialog(context, 'Invalid Skill', 'Could not find "$skill" in available skills.');
      return;
    }

    if (targetList.contains(skill)) {
      _showSuccessFeedback(context, 'Skill already added', Icons.info_outline, Colors.orange);
      return;
    }

    targetList.add(skill);
    if (type == 'have') {
      if (!selectedSkillsHaveIds.contains(skill)) {
        selectedSkillsHaveIds.add(skill);
      }
      skillHaveController.clear();
      showSkillHaveSuggestions = false;
    } else {
      if (!selectedSkillsWantIds.contains(skill)) {
        selectedSkillsWantIds.add(skill);
      }
      skillWantController.clear();
      showSkillWantSuggestions = false;
    }

    _showSuccessFeedback(context, 'Skill added successfully', Icons.check_circle,
        type == 'have' ? AppColors.primaryColor : AppColors.accentColor);
  }

  void removeSkill(String skill, List<String> targetList, String type, BuildContext context) {
    if (type == 'have') {
      selectedSkillsHaveIds.remove(skill);
    } else {
      selectedSkillsWantIds.remove(skill);
    }
    targetList.remove(skill);
    _showSuccessFeedback(context, 'Skill removed', Icons.remove_circle_outline,
        type == 'have' ? AppColors.primaryColor.withOpacity(0.8) : AppColors.accentColor.withOpacity(0.8));
  }

  int getPassedSkillsCount() {
    int count = 0;
    for (int i = 0; i < selectedSkillsHave.length; i++) {
      String? skillId;
      if (i < selectedSkillsHaveIds.length) {
        skillId = selectedSkillsHaveIds[i];
      } else {
        final skillName = selectedSkillsHave[i];
        final skill = allSkills.firstWhere(
              (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          orElse: () => Skill(id: '', name: skillName),
        );
        skillId = skill.id;
      }
      if (skillId != null && skillId.isNotEmpty) {
        final score = quizResults[skillId];
        if (score != null && score >= 50.0) {
          count++;
        }
      }
    }
    return count;
  }

  List<String> getSkillsNeedingQuiz() {
    final skillsNeedingQuiz = <String>[];
    for (int i = 0; i < selectedSkillsHave.length; i++) {
      String? skillId;
      if (i < selectedSkillsHaveIds.length) {
        skillId = selectedSkillsHaveIds[i];
      } else {
        final skillName = selectedSkillsHave[i];
        final skill = allSkills.firstWhere(
              (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          orElse: () => Skill(id: '', name: skillName),
        );
        skillId = skill.id;
      }
      if (skillId != null && skillId.isNotEmpty) {
        if (!quizResults.containsKey(skillId) || quizResults[skillId]! < 50.0) {
          skillsNeedingQuiz.add(selectedSkillsHave[i]);
        }
      }
    }
    return skillsNeedingQuiz;
  }

  Map<String, double> buildSkillScores(BuildContext context) {
    final Map<String, double> skillScores = {};
    for (int i = 0; i < selectedSkillsHave.length; i++) {
      final skillName = selectedSkillsHave[i];
      String? skillId;
      if (i < selectedSkillsHaveIds.length) {
        skillId = selectedSkillsHaveIds[i];
      } else {
        final skill = allSkills.firstWhere(
              (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          orElse: () => Skill(id: '', name: skillName),
        );
        skillId = skill.id;
      }
      if (quizResults.containsKey(skillId)) {
        skillScores[skillName] = quizResults[skillId]!;
      } else {
        final userScores = context.read<ProfileCubit>().getUserSkillScores();
        if (userScores != null && userScores.containsKey(skillName)) {
          skillScores[skillName] = userScores[skillName]!;
        } else {
          skillScores[skillName] = 0.0;
        }
      }
    }
    return skillScores;
  }

  Future<void> takeSkillQuiz(String skillId, String skillName, BuildContext context, VoidCallback onComplete) async {
    try {
      if (quizResults.containsKey(skillId) && quizResults[skillId]! < 50.0) {
        final shouldRetry = await _showRetryDialog(context, quizResults[skillId]!);
        if (shouldRetry != true) return;
      }

      _showLoadingDialog(context);
      final questions = await AIService.generateQuestions(skillId);
      Navigator.pop(context);

      if (questions.isEmpty) {
        _showErrorDialog(context, 'No Questions', 'No questions available yet.');
        return;
      }

      final result = await Navigator.push<double>(
        context,
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            questions: questions,
            skillName: skillName,
            sessionId: "quiz_${skillId}_${DateTime.now().millisecondsSinceEpoch}",
          ),
        ),
      );

      if (result != null) {
        quizResults[skillId] = result;
        onComplete();
        if (result >= 50.0) {
          _showSuccessFeedback(context, '🎉 Passed with ${result.toStringAsFixed(1)}%', Icons.celebration, Colors.green);
        } else {
          await _handleFailedQuiz(context, skillId, skillName, result);
        }
      }
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog(context, 'Quiz Error', 'Failed to load quiz: ${e.toString()}');
    }
  }

  Future<bool?> _showRetryDialog(BuildContext context, double previousScore) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Want to Improve Your Score?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 48, color: Colors.amber),
            const SizedBox(height: 12),
            Text('Previous attempt: ${previousScore.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('Practice makes perfect! Give it another try.', textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Maybe Later')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Retry Quiz')),
        ],
      ),
    );
  }

  Future<void> _handleFailedQuiz(BuildContext context, String skillId, String skillName, double score) async {
    final option = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(children: [Icon(Icons.quiz, color: Colors.amber), SizedBox(width: 8), Text('Keep Practicing!')]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You scored: ${score.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
            const SizedBox(height: 12),
            Text('You need 50% to demonstrate proficiency in "$skillName".'),
            const SizedBox(height: 8),
            const Text('Would you like to:'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 1), child: const Text('Remove Skill')),
          TextButton(onPressed: () => Navigator.pop(context, 2), child: const Text('Try Again')),
          ElevatedButton(onPressed: () => Navigator.pop(context, 3), child: const Text('Keep & Practice Later')),
        ],
      ),
    );

    switch (option) {
      case 1:
        _removeSkillFromLists(skillName, context);
        break;
      case 2:
        await takeSkillQuiz(skillId, skillName, context, () {});
        break;
      case 3:
        _showKeepSkillFeedback(context, skillName, skillId);
        break;
    }
  }

  void _removeSkillFromLists(String skillName, BuildContext context) {
    final haveIndex = selectedSkillsHave.indexOf(skillName);
    if (haveIndex != -1) {
      selectedSkillsHave.removeAt(haveIndex);
      if (haveIndex < selectedSkillsHaveIds.length) {
        selectedSkillsHaveIds.removeAt(haveIndex);
      }
    }
    _showSuccessFeedback(context, '"$skillName" removed from your skills', Icons.remove_circle, Colors.orange);
  }

  void _showKeepSkillFeedback(BuildContext context, String skillName, String skillId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$skillName" kept. You can retry the quiz anytime!'),
        backgroundColor: Colors.blue,
        action: SnackBarAction(
          label: 'Retry Now',
          textColor: Colors.white,
          onPressed: () => takeSkillQuiz(skillId, skillName, context, () {}),
        ),
      ),
    );
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessFeedback(BuildContext context, String message, IconData icon, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [Icon(icon, color: Colors.white), SizedBox(width: 8), Expanded(child: Text(message))]),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void dispose() {
    skillHaveController.dispose();
    skillWantController.dispose();
    skillHaveFocusNode.dispose();
    skillWantFocusNode.dispose();
  }
}