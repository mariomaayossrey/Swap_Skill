import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

import '../../../core/entities/Skill.dart';

class ProfileHelpers {
  static Future<String?> convertImageToBase64(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  static void showSuccessFeedback(BuildContext context, String message, IconData icon, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static String getSkillIdFromName(String skillName, List<Skill> allSkills) {
    final skill = allSkills.firstWhere(
          (s) => s.name.toLowerCase() == skillName.toLowerCase(),
      orElse: () => Skill(id: '', name: skillName),
    );
    return skill.id;
  }
}