import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swapskill/core/entities/UserEntity.dart';

class EditProfileController {
  late TextEditingController usernameController;
  late TextEditingController bioController;
  AccountType accountType = AccountType.both;
  bool isSubmitting = false;

  EditProfileController(UserEntity user) {
    usernameController = TextEditingController(text: user.name ?? '');
    bioController = TextEditingController(text: user.bio ?? '');
  }

  void initializeData() {
    // Additional initialization if needed
  }

  bool hasChanges({
    required UserEntity originalUser,
    required List<String> currentSkillsHave,
    required List<String> currentSkillsWant,
    required XFile? currentImage,
    required String? currentImageBase64,
  }) {
    return usernameController.text != originalUser.name ||
        bioController.text != originalUser.bio ||
        currentSkillsHave.join(',') != (originalUser.skillsList?.join(',') ?? '') ||
        currentSkillsWant.join(',') != (originalUser.skillsWantToLearn?.join(',') ?? '') ||
        currentImage != null ||
        currentImageBase64 != originalUser.profileImageBase64;
  }

  void dispose() {
    usernameController.dispose();
    bioController.dispose();
  }
}

enum AccountType { teacher, learner, both }