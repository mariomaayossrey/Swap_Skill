import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';

class QuizResultDialog {
  static Future<bool?> showRetryDialog(BuildContext context, double previousScore) async {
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blueGrey)),
            const SizedBox(height: 8),
            const Text('Practice makes perfect! Give it another try and see how much you can improve.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Maybe Later', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryColor),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.refresh, size: 18), SizedBox(width: 6), Text('Retry Quiz')]),
          ),
        ],
      ),
    );
  }

  static Future<int?> showFailedQuizDialog(BuildContext context, String skillName, double score) async {
    return showDialog<int>(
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
            Text('You\'re getting closer! You need 50% to demonstrate proficiency in "$skillName".'),
            const SizedBox(height: 8),
            const Text('Would you like to:'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 1), child: const Text('Remove Skill'), style: TextButton.styleFrom(foregroundColor: Colors.grey)),
          TextButton(onPressed: () => Navigator.pop(context, 2), child: const Text('Try Again')),
          ElevatedButton(onPressed: () => Navigator.pop(context, 3), child: const Text('Keep & Practice Later')),
        ],
      ),
    );
  }
}