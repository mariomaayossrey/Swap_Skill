import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:image_cropper/image_cropper.dart';

import '../../../core/entities/Skill.dart';
import '../../../core/entities/UserEntity.dart';
import '../../../core/services/SkillsApiService.dart';
import '../cubit/profile_state.dart';
import 'QuizScreen.dart';

class EditProfileScreen extends StatefulWidget {
  final UserEntity user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  AwesomeDialog? _currentDialog;
  AccountType _selectedAccountType = AccountType.both;

  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedImage;
  String? _profileImageBase64;

  final TextEditingController _skillHaveController = TextEditingController();
  final TextEditingController _skillWantController = TextEditingController();
  late List<String> _selectedSkillsHave = [];
  late List<String> _selectedSkillsWant = [];

  List<String> _availableSkills = [];
  List<String> _filteredSkillsHave = [];
  List<String> _filteredSkillsWant = [];
  List<Skill> allSkills = [];
  final skillsApi = SkillsApiService(
    baseUrl: 'https://swapskillapi-production.up.railway.app',
  );
  Map<String, double> _quizResults = {};
  List<String> _selectedSkillsHaveIds = [];
  List<String> _selectedSkillsWantIds = [];

  bool _isImageLoading = false;
  bool _isSubmitting = false;
  final _skillHaveFocusNode = FocusNode();
  final _skillWantFocusNode = FocusNode();
  bool _showSkillHaveSuggestions = false;
  bool _showSkillWantSuggestions = false;

  String _activeSkillInput = 'have';

  @override
  void initState() {
    super.initState();
    _quizResults = {};
    _initializeData();
    _setupListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadAvailableSkills();
      _convertUserSkillScoresToQuizResults();
      _loadSkillIdsForExistingSkills();
    });
  }

  void _convertUserSkillScoresToQuizResults() {
    if (widget.user.skillScores == null || widget.user.skillScores!.isEmpty) {
      print('ℹ️ No skill scores to convert');
      return;
    }

    print('🔄 Converting user skill scores to quiz results...');
    print('📊 Found ${widget.user.skillScores!.length} scores in user entity');

    int convertedCount = 0;

    widget.user.skillScores!.forEach((skillName, score) {
      try {
        // استخدام firstWhereOrNull أو التحقق بدلاً من firstWhere
        final matchingSkill = allSkills.firstWhere(
          (skill) => skill.name.toLowerCase() == skillName.toLowerCase(),
        );

        if (matchingSkill.id.isNotEmpty) {
          _quizResults[matchingSkill.id] = score;
          convertedCount++;
          print(
            '   ✅ Converted: $skillName → ID: ${matchingSkill.id}, Score: ${score}%',
          );
        }
      } catch (e) {
        // إذا لم نجد المهارة في القائمة
        print('   ⚠️ Could not find skill in list: $skillName');
      }
    });

    print(
      '✅ Successfully converted $convertedCount/${widget.user.skillScores!.length} skill scores',
    );
  }

  void _setupListeners() {
    _skillHaveFocusNode.addListener(() {
      if (_skillHaveFocusNode.hasFocus && _availableSkills.isNotEmpty) {
        setState(() {
          _activeSkillInput = 'have';
          _showSkillHaveSuggestions = true;
          _showSkillWantSuggestions = false;
          _filteredSkillsHave = _availableSkills;
        });
      } else if (!_skillHaveFocusNode.hasFocus &&
          _skillHaveController.text.isEmpty) {
        setState(() => _showSkillHaveSuggestions = false);
      }
    });

    _skillWantFocusNode.addListener(() {
      if (_skillWantFocusNode.hasFocus && _availableSkills.isNotEmpty) {
        setState(() {
          _activeSkillInput = 'want';
          _showSkillWantSuggestions = true;
          _showSkillHaveSuggestions = false;
          _filteredSkillsWant = _availableSkills;
        });
      } else if (!_skillWantFocusNode.hasFocus &&
          _skillWantController.text.isEmpty) {
        setState(() => _showSkillWantSuggestions = false);
      }
    });

    _skillHaveController.addListener(() {
      if (_skillHaveController.text.isNotEmpty) {
        setState(() {
          _activeSkillInput = 'have';
          _showSkillHaveSuggestions = true;
          _showSkillWantSuggestions = false;
        });
        _filterSkills(_skillHaveController.text, 'have');
      } else if (_skillHaveFocusNode.hasFocus) {
        setState(() {
          _showSkillHaveSuggestions = true;
          _filteredSkillsHave = _availableSkills;
        });
      }
    });

    _skillWantController.addListener(() {
      if (_skillWantController.text.isNotEmpty) {
        setState(() {
          _activeSkillInput = 'want';
          _showSkillWantSuggestions = true;
          _showSkillHaveSuggestions = false;
        });
        _filterSkills(_skillWantController.text, 'want');
      } else if (_skillWantFocusNode.hasFocus) {
        setState(() {
          _showSkillWantSuggestions = true;
          _filteredSkillsWant = _availableSkills;
        });
      }
    });
  }

  Future<void> _loadAvailableSkills() async {
    try {
      print('🎯 Loading skills from API...');
      allSkills = await skillsApi.fetchSkills();

      print('✅ Loaded ${allSkills.length} skills from API');

      _convertUserSkillScoresToQuizResults();

      setState(() {
        _availableSkills = allSkills.map((e) => e.name).toList();
        _filteredSkillsHave = List.from(_availableSkills);
        _filteredSkillsWant = List.from(_availableSkills);
      });
    } catch (e) {
      print('❌ Error loading skills: $e');

      setState(() {
        _availableSkills = [
          'Flutter',
          'Dart',
          'Java',
          'Spring Boot',
          'API',
          'UI/UX',
          'Database',
          'Mobile Development',
        ];
        _filteredSkillsHave = List.from(_availableSkills);
        _filteredSkillsWant = List.from(_availableSkills);
      });
    }
  }

  Future<void> _loadSkillIdsForExistingSkills() async {
    try {
      _selectedSkillsHaveIds.clear();
      for (var skillName in _selectedSkillsHave) {
        try {
          final skill = allSkills.firstWhere(
            (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          );
          if (skill.id.isNotEmpty) {
            _selectedSkillsHaveIds.add(skill.id);
            print('✅ Found ID for have skill: $skillName -> ${skill.id}');
          } else {
            print('⚠️ No ID found for have skill: $skillName');
          }
        } catch (e) {
          print('⚠️ Skill not found in list: $skillName');
        }
      }

      _selectedSkillsWantIds.clear();
      for (var skillName in _selectedSkillsWant) {
        try {
          final skill = allSkills.firstWhere(
            (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          );
          if (skill.id.isNotEmpty) {
            _selectedSkillsWantIds.add(skill.id);
            print('✅ Found ID for want skill: $skillName -> ${skill.id}');
          } else {
            print('⚠️ No ID found for want skill: $skillName');
          }
        } catch (e) {
          print('⚠️ Skill not found in list: $skillName');
        }
      }
    } catch (e) {
      print('❌ Error loading skill IDs: $e');
    }
  }

  void _initializeData() {
    _usernameController = TextEditingController(text: widget.user.name ?? '');
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _profileImageBase64 = widget.user.profileImageBase64;

    _selectedSkillsHave = widget.user.skillsList != null
        ? List.from(widget.user.skillsList!)
        : [];

    _selectedSkillsWant = widget.user.skillsWantToLearn != null
        ? List.from(widget.user.skillsWantToLearn!)
        : [];

    print(
      '📝 Initialized with ${_selectedSkillsHave.length} have skills and ${_selectedSkillsWant.length} want skills',
    );
  }

  void _filterSkills(String query, String type) {
    setState(() {
      if (query.isEmpty) {
        if (type == 'have') {
          _filteredSkillsHave = List.from(_availableSkills);
        } else {
          _filteredSkillsWant = List.from(_availableSkills);
        }
      } else {
        final filtered = _availableSkills
            .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
            .toList();

        if (type == 'have') {
          _filteredSkillsHave = filtered;
        } else {
          _filteredSkillsWant = filtered;
        }
      }
    });
  }

  void _addSkill(String skill, List<String> targetList, String type) {
    try {
      final skillObj = allSkills.firstWhere(
        (s) => s.name.toLowerCase() == skill.toLowerCase(),
      );

      if (skillObj.id.isEmpty) {
        _showErrorDialog(
          'Invalid Skill',
          'Could not find skill ID for "$skill". Please select from suggestions.',
        );
        return;
      }

      print('➕ Adding skill: $skill');
      print('🆔 Skill ID: ${skillObj.id}');

      if (targetList.contains(skill)) {
        _showSuccessFeedback(
          'Skill already added',
          Icons.info_outline,
          Colors.orange,
        );
        return;
      }

      setState(() {
        targetList.add(skill);

        if (type == 'have') {
          _selectedSkillsHaveIds.add(skillObj.id);
          print(
            '📝 Added to have list. Total: ${_selectedSkillsHave.length} skills, ${_selectedSkillsHaveIds.length} IDs',
          );
        } else {
          _selectedSkillsWantIds.add(skillObj.id);
          print(
            '📝 Added to want list. Total: ${_selectedSkillsWant.length} skills, ${_selectedSkillsWantIds.length} IDs',
          );
        }

        if (type == 'have') {
          _skillHaveController.clear();
          _showSkillHaveSuggestions = false;
        } else {
          _skillWantController.clear();
          _showSkillWantSuggestions = false;
        }
      });

      _showSuccessFeedback(
        'Skill added successfully',
        Icons.check_circle,
        type == 'have' ? AppColors.primaryColor : AppColors.accentColor,
      );
    } catch (e) {
      print('❌ Error adding skill: $e');
      _showErrorDialog(
        'Add Skill Failed',
        'Please select the skill from the dropdown list.',
      );
    }
  }

  void _removeSkill(String skill, List<String> targetList, String type) {
    try {
      final skillObj = allSkills.firstWhere((s) => s.name == skill);
      if (type == 'have') {
        _selectedSkillsHaveIds.remove(skillObj.id);
      } else {
        _selectedSkillsWantIds.remove(skillObj.id);
      }
    } catch (e) {
      print('Could not find skill to remove ID: $skill');
    }

    setState(() {
      targetList.remove(skill);
    });

    _showSuccessFeedback(
      AppLocalizations.of(context)!.translate('skill_removed'),
      Icons.remove_circle_outline,
      type == 'have'
          ? AppColors.primaryColor.withOpacity(0.8)
          : AppColors.accentColor.withOpacity(0.8),
    );
  }

  Future<String?> _convertImageToBase64(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    XFile? pickedImage;

    try {
      setState(() => _isImageLoading = true);

      final status = source == ImageSource.camera
          ? await Permission.camera.request()
          : await Permission.photos.request();

      if (!status.isGranted) {
        _showPermissionDeniedDialog(
          source == ImageSource.camera ? 'Camera' : 'Gallery',
        );
        return;
      }

      pickedImage = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedImage != null) {
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedImage.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
          compressQuality: 85,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: AppLocalizations.of(
                context,
              )!.translate('crop_image'),
              toolbarColor: AppColors.primaryColor,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
              showCropGrid: true,
              hideBottomControls: false,
            ),
            IOSUiSettings(
              title: AppLocalizations.of(context)!.translate('crop_image'),
              aspectRatioLockEnabled: false,
              resetButtonHidden: false,
              rotateButtonsHidden: false,
            ),
          ],
        );

        if (croppedFile != null) {
          setState(() {
            _selectedImage = XFile(croppedFile.path);
            _profileImageBase64 = null;
          });

          _showSuccessFeedback(
            AppLocalizations.of(context)!.translate('image_cropped'),
            Icons.crop,
            AppColors.primaryColor,
          );
        } else {
          setState(() {
            _selectedImage = pickedImage;
            _profileImageBase64 = null;
          });

          _showSuccessFeedback(
            AppLocalizations.of(context)!.translate('image_selected'),
            Icons.check_circle,
            AppColors.primaryColor,
          );
        }
      }
    } catch (e) {
      if (pickedImage != null) {
        setState(() {
          _selectedImage = pickedImage;
          _profileImageBase64 = null;
        });
      }

      _showErrorDialog(
        AppLocalizations.of(context)!.translate('failed_to_pick_image'),
        e.toString(),
      );
    } finally {
      setState(() => _isImageLoading = false);
    }
  }

  void _showImageZoom() {
    final imageProvider = _buildProfileImageProvider();
    if (imageProvider == null) return;

    showDialog(
      context: context,
      builder: (context) {
        final themeProvider = Provider.of<AppThemeProvider>(
          context,
          listen: false,
        );
        final isDarkMode = themeProvider.isDarkMode;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(20.w),
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.r),
                      topRight: Radius.circular(20.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.translate('profile_picture'),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode
                              ? AppColors.darkText
                              : AppColors.darkBlue,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: AppColors.primaryColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PhotoView(
                    imageProvider: imageProvider,
                    minScale: PhotoViewComputedScale.contained * 0.8,
                    maxScale: PhotoViewComputedScale.covered * 3,
                    initialScale: PhotoViewComputedScale.contained,
                    backgroundDecoration: BoxDecoration(
                      color: isDarkMode
                          ? AppColors.darkBackground
                          : Colors.white,
                    ),
                    loadingBuilder: (context, event) => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkCard : Colors.grey[50],
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.zoom_in,
                        size: 16.sp,
                        color: AppColors.primaryColor,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.translate('pinch_to_zoom'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: isDarkMode
                              ? AppColors.darkGrey
                              : AppColors.grey,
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
      },
    );
  }

  void _showPermissionDeniedDialog(String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.perm_camera_mic, color: Colors.blue),
            SizedBox(width: 8),
            Text('Permission Required'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('To use your $permission, we need your permission.'),
            const SizedBox(height: 8),
            const Text('This helps you:'),
            const SizedBox(height: 4),
            const Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Take profile pictures'),
              ],
            ),
            const Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Choose photos from gallery'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showImagePickerDialog() {
    _showAwesomeDialog(
      type: DialogType.info,
      title: AppLocalizations.of(context)!.translate('update_profile_picture'),
      desc: AppLocalizations.of(context)!.translate('choose_update_method'),
      okText: AppLocalizations.of(context)!.translate('camera'),
      onOk: () => _pickImage(ImageSource.camera),
      cancelText: AppLocalizations.of(context)!.translate('gallery'),
      onCancel: () => _pickImage(ImageSource.gallery),
      okColor: AppColors.primaryColor,
    );
  }

  void _showErrorDialog(String title, String message) {
    _showAwesomeDialog(
      type: DialogType.error,
      title: title,
      desc: message,
      okText: AppLocalizations.of(context)!.translate('try_again'),
      okColor: Colors.red,
    );
  }

  void _showUnsavedChangesDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: 'Unsaved Changes',
      titleTextStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      desc:
          'You\'ve made changes that haven\'t been saved yet.\n\n'
          'Would you like to save your progress or leave without saving?',
      descTextStyle: TextStyle(fontSize: 14.sp),
      btnCancelText: 'Keep Editing',
      btnCancelOnPress: () {},
      btnCancelColor: Colors.grey,
      btnOkText: 'Leave Anyway',
      btnOkColor: Colors.grey[400],
      btnOkOnPress: () {},
      buttonsTextStyle: TextStyle(fontSize: 13.sp),
      customHeader: Icon(
        Icons.warning_amber_rounded,
        size: 50.sp,
        color: Colors.amber,
      ),
      showCloseIcon: true,
      dialogBorderRadius: BorderRadius.circular(16.r),
      padding: EdgeInsets.all(16.w),
      onDismissCallback: (_) {},
      btnOk: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        ),
        onPressed: () {
          Navigator.pop(context);
          _showConfirmUpdateDialog();
        },
        child: Text('Save & Exit', style: TextStyle(fontSize: 13.sp)),
      ),
    ).show();
  }

  void _showConfirmUpdateDialog() {
    final skillsNeedingQuiz = <String>[];

    for (int i = 0; i < _selectedSkillsHave.length; i++) {
      if (i < _selectedSkillsHaveIds.length) {
        final skillId = _selectedSkillsHaveIds[i];
        if (!_quizResults.containsKey(skillId) ||
            _quizResults[skillId]! < 50.0) {
          skillsNeedingQuiz.add(_selectedSkillsHave[i]);
        }
      }
    }

    String message;
    if (skillsNeedingQuiz.isNotEmpty) {
      final skillList = skillsNeedingQuiz
          .take(3)
          .map((skill) => '• $skill')
          .join('\n');

      final extraCount = skillsNeedingQuiz.length > 3
          ? '\n... and ${skillsNeedingQuiz.length - 3} more'
          : '';

      message =
          'To showcase these skills, you\'ll need to pass their quizzes (≥50%):\n\n'
          '$skillList$extraCount\n\n'
          ' Tips:\n'
          '1. You can take quizzes later\n'
          '2. "Skills I Want to Learn" don\'t require quizzes\n'
          '3. You can still save and update your profile';
    } else {
      message =
          'Ready to update your profile? All skills look good! \n\n'
          'Remember: "Skills I Want to Learn" don\'t require quizzes.';
    }

    AwesomeDialog(
      context: context,
      dialogType: skillsNeedingQuiz.isNotEmpty
          ? DialogType.info
          : DialogType.success,
      animType: AnimType.scale,
      title: skillsNeedingQuiz.isNotEmpty
          ? 'Complete Your Skills Profile'
          : 'Ready to Update!',
      titleTextStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      desc: message,
      descTextStyle: TextStyle(fontSize: 14.sp),
      dialogBorderRadius: BorderRadius.circular(16.r),
      padding: EdgeInsets.all(16.w),
      btnCancelText: 'Review Profile',
      btnCancelOnPress: () {},
      btnCancelColor: Colors.grey,
      btnOkText: skillsNeedingQuiz.isEmpty
          ? 'Update Profile'
          : 'Save & Update Anyway',
      btnOkColor: skillsNeedingQuiz.isEmpty
          ? Colors.green
          : AppColors.primaryColor,
      btnOkOnPress: () {
        _saveSkillsToServer();
      },
      buttonsTextStyle: TextStyle(fontSize: 13.sp),
      customHeader: Icon(
        skillsNeedingQuiz.isNotEmpty ? Icons.quiz_outlined : Icons.check_circle,
        size: 50.sp,
        color: skillsNeedingQuiz.isNotEmpty ? Colors.amber : Colors.green,
      ),
    ).show();
  }

  void _showAwesomeDialog({
    required DialogType type,
    required String title,
    required String desc,
    required String okText,
    Color? okColor,
    VoidCallback? onOk,
    String? cancelText,
    VoidCallback? onCancel,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: type,
      animType: AnimType.scale,
      title: title,
      desc: desc,
      btnOkText: okText,
      btnOkColor: okColor ?? AppColors.primaryColor,
      btnOkOnPress: onOk,
      btnCancelText: cancelText,
      btnCancelColor: AppColors.grey,
      btnCancelOnPress: onCancel,
    ).show();
  }

  void _showSuccessFeedback(String message, IconData icon, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontFamily: 'Tajawal', fontSize: 14.sp),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _executeProfileUpdate() async {
    if (_selectedImage != null) {
      try {
        setState(() => _isSubmitting = true);
        final imagePath = _selectedImage!.path;
        final base64Image = await _convertImageToBase64(imagePath);

        if (base64Image == null) {
          throw Exception('Failed to process image');
        }

          context.read<ProfileCubit>().updateProfile(
            username: _usernameController.text.trim(),
            bio: _bioController.text.trim(),
            accountType: _selectedAccountType.name,
            skills: _selectedSkillsHave,
            skillsWantToLearn: _selectedSkillsWant,
            profileImageBase64: base64Image,
          );
      } catch (e) {
        setState(() => _isSubmitting = false);
        _showErrorDialog(
          AppLocalizations.of(context)!.translate('update_failed') ??
              'Update Failed',
          e.toString(),
        );
      }
    } else {
      context.read<ProfileCubit>().updateProfile(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        accountType: _selectedAccountType.name,
        skills: _selectedSkillsHave,
        skillsWantToLearn: _selectedSkillsWant,
        profileImageBase64: _profileImageBase64,
      );
    }
  }

  bool _hasChanges() {
    return _usernameController.text != widget.user.name ||
        _bioController.text != widget.user.bio ||
        _selectedSkillsHave.join(',') !=
            (widget.user.skillsList?.join(',') ?? '') ||
        _selectedSkillsWant.join(',') !=
            (widget.user.skillsWantToLearn?.join(',') ?? '') ||
        _selectedImage != null ||
        _profileImageBase64 != widget.user.profileImageBase64;
  }

  ImageProvider? _buildProfileImageProvider() {
    if (_selectedImage != null) {
      return FileImage(File(_selectedImage!.path));
    } else if (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(_profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Widget _buildProfileImage() {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final imageProvider = _buildProfileImageProvider();

    return Container(
      width: 130.r,
      height: 130.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [
                  AppColors.darkPrimaryColor.withOpacity(0.3),
                  AppColors.darkAccentColor.withOpacity(0.2),
                ]
              : [
                  AppColors.primaryColor.withOpacity(0.2),
                  AppColors.secondaryColor.withOpacity(0.1),
                ],
        ),
        boxShadow: [
          BoxShadow(
            color:
                (isDarkMode
                        ? AppColors.darkPrimaryColor
                        : AppColors.primaryColor)
                    .withOpacity(0.3),
            blurRadius: 20.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120.r,
            height: 120.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isDarkMode ? AppColors.darkSurface : Colors.white,
                width: 4.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.2),
                  blurRadius: 10.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: _isImageLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDarkMode
                            ? AppColors.darkPrimaryColor
                            : AppColors.primaryColor,
                      ),
                    )
                  : imageProvider != null
                  ? GestureDetector(
                      onTap: _showImageZoom,
                      child: Image(image: imageProvider!, fit: BoxFit.cover),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDarkMode
                              ? [
                                  AppColors.darkPrimaryColor.withOpacity(0.3),
                                  AppColors.darkAccentColor.withOpacity(0.1),
                                ]
                              : [
                                  AppColors.primaryColor.withOpacity(0.3),
                                  AppColors.accentColor.withOpacity(0.1),
                                ],
                        ),
                      ),
                      child: Icon(
                        Icons.person,
                        size: 50.sp,
                        color:
                            (isDarkMode
                                    ? AppColors.darkPrimaryColor
                                    : AppColors.primaryColor)
                                .withOpacity(0.5),
                      ),
                    ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(60.r),
                onTap: _showImagePickerDialog,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.4),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_isImageLoading)
            Container(
              width: 120.r,
              height: 120.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.5),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6.r,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(Icons.edit, size: 16.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(
    String skill,
    List<String> skillList,
    Color color,
    String type,
  ) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    String? skillId;
    final skillIndex = skillList.indexOf(skill);

    if (type == 'have') {
      if (skillIndex >= 0 && skillIndex < _selectedSkillsHaveIds.length) {
        skillId = _selectedSkillsHaveIds[skillIndex];
      }
    } else {
      if (skillIndex >= 0 && skillIndex < _selectedSkillsWantIds.length) {
        skillId = _selectedSkillsWantIds[skillIndex];
      }
    }

    if (skillId == null || skillId.isEmpty) {
      try {
        final skillObj = allSkills.firstWhere((s) => s.name == skill);
        skillId = skillObj.id;
      } catch (e) {
        skillId = '';
      }
    }

    bool hasQuizResult = false;
    bool quizPassed = false;
    double? quizScore;

    if (type == 'have' && skillId != null && skillId.isNotEmpty) {
      quizScore = _quizResults[skillId];
      hasQuizResult = quizScore != null;
      quizPassed = hasQuizResult && quizScore! >= 50.0;
    }

    return Container(
      margin: EdgeInsets.only(
        right: isArabic ? 0 : 8.w,
        left: isArabic ? 8.w : 0,
        bottom: 8.h,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: () {
            if (type == 'have' && skillId != null && skillId.isNotEmpty) {
              _takeSkillQuiz(skillId, skill);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: type == 'have' && quizPassed
                    ? [
                        Colors.green.withOpacity(0.1),
                        Colors.green.withOpacity(0.05),
                      ]
                    : [color.withOpacity(0.15), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: type == 'have' && quizPassed
                    ? Colors.green
                    : color.withOpacity(0.3),
                width: type == 'have' && quizPassed ? 2.0 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isArabic) _buildDeleteButton(skill, skillList, type),
                if (isArabic) SizedBox(width: 6.w),
                if (!isArabic)
                  Icon(
                    type == 'have' && quizPassed
                        ? Icons.check_circle
                        : type == 'have'
                        ? Icons.check_circle_outline
                        : Icons.school_outlined,
                    size: 16.sp,
                    color: type == 'have' && quizPassed ? Colors.green : color,
                  ),
                if (!isArabic) SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    skill,
                    style: TextStyle(
                      color: type == 'have' && quizPassed
                          ? Colors.green
                          : color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8.w),
                if (type == 'have')
                  if (hasQuizResult && quizScore != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: quizPassed
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '${quizScore.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: quizPassed ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: () {
                        if (skillId != null && skillId.isNotEmpty) {
                          _takeSkillQuiz(skillId, skill);
                        }
                      },
                      child: Container(
                        width: 28.r,
                        height: 28.r,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.quiz,
                          size: 14.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                if (type == 'want')
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20.sp,
                    color: color.withOpacity(0.7),
                  ),
                if (!isArabic) SizedBox(width: 8.w),
                if (!isArabic) _buildDeleteButton(skill, skillList, type),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton(String skill, List<String> skillList, String type) {
    return GestureDetector(
      onTap: () => _removeSkill(skill, skillList, type),
      child: Container(
        width: 20.r,
        height: 20.r,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.close, size: 12.sp, color: Colors.red),
      ),
    );
  }

  void _saveSkillsToServer() async {
    try {
      setState(() => _isSubmitting = true);

      final Map<String, double> skillScores = {};

      for (int i = 0; i < _selectedSkillsHave.length; i++) {
        final skillName = _selectedSkillsHave[i];

        if (i < _selectedSkillsHaveIds.length) {
          final skillId = _selectedSkillsHaveIds[i];

          if (_quizResults.containsKey(skillId)) {
            skillScores[skillName] = _quizResults[skillId]!;
            print(
              '✅ Quiz score found for $skillName: ${_quizResults[skillId]}%',
            );
          } else {
            final userScores = context
                .read<ProfileCubit>()
                .getUserSkillScores();
            if (userScores != null && userScores.containsKey(skillName)) {
              skillScores[skillName] = userScores[skillName]!;
              print(
                '✅ Using stored score for $skillName: ${userScores[skillName]}%',
              );
            } else {
              print('⚠️ No score found for $skillName');
            }
          }
        } else {
          print('⚠️ No skill ID for $skillName');
        }
      }

      final skillsWithoutScores = <String>[];
      for (var skill in _selectedSkillsHave) {
        if (!skillScores.containsKey(skill)) {
          skillsWithoutScores.add(skill);
        }
      }

      if (skillsWithoutScores.isNotEmpty) {
        setState(() => _isSubmitting = false);

        final shouldContinue = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Skills Need Quizzes'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('These skills have no quiz scores:'),
                  const SizedBox(height: 12),
                  ...skillsWithoutScores
                      .map(
                        (skill) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            '• $skill',
                            style: const TextStyle(color: Colors.orange),
                          ),
                        ),
                      )
                      .toList(),
                  const SizedBox(height: 12),
                  const Text(
                    'Without quiz scores, they will be saved with 0%.\n\nDo you want to:',
                  ),
                  const SizedBox(height: 8),
                  const Text('1. Go back and take quizzes'),
                  const Text('2. Save with 0% scores'),
                  const Text('3. Remove these skills'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Go Back'),
              ),
              TextButton(
                onPressed: () {
                  for (var skill in skillsWithoutScores) {
                    skillScores[skill] = 0.0;
                  }
                  Navigator.pop(context, true);
                },
                child: const Text('Save with 0%'),
                style: TextButton.styleFrom(foregroundColor: Colors.orange),
              ),
            ],
          ),
        );

        if (shouldContinue != true) {
          return;
        }
      }

      print('📊 Final Skill Scores Summary:');
      if (skillScores.isEmpty) {
        print('   No skill scores to save');
      } else {
        int passedCount = 0;
        skillScores.forEach((skill, score) {
          final status = score >= 50 ? '✅ PASSED' : '❌ FAILED';
          print('   • $skill: ${score.toStringAsFixed(1)}% - $status');
          if (score >= 50) passedCount++;
        });

        final passRate = (passedCount / skillScores.length * 100);
        print(
          '📈 Pass Rate: $passedCount/${skillScores.length} (${passRate.toStringAsFixed(1)}%)',
        );
      }

      final imageBase64 = _selectedImage != null
          ? await _convertImageToBase64(_selectedImage!.path)
          : _profileImageBase64;

      print('🚀 Calling updateProfileWithScores...');
      await context.read<ProfileCubit>().updateProfileWithScores(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        accountType: _selectedAccountType.name,
        skillsHave: _selectedSkillsHave,
        skillsWantToLearn: _selectedSkillsWant,
        skillScores: skillScores,
        profileImageBase64: imageBase64,
      );

      _showSuccessFeedback(
        'Profile saved successfully!',
        Icons.check_circle,
        Colors.green,
      );
    } catch (e, stackTrace) {
      setState(() => _isSubmitting = false);
      print('❌ Error saving profile with scores: $e');
      print('❌ Stack trace: $stackTrace');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takeSkillQuiz(String skillId, String skillName) async {
    try {
      print('Starting quiz for: $skillName');

      // Replace this part in _takeSkillQuiz method:
      if (_quizResults.containsKey(skillId) && _quizResults[skillId]! < 50.0) {
        final shouldRetry = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Want to Improve Your Score?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, size: 48, color: Colors.amber),
                const SizedBox(height: 12),
                Text(
                  'Previous attempt: ${_quizResults[skillId]!.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Practice makes perfect! Give it another try and see how much you can improve.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Maybe Later',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, size: 18),
                    SizedBox(width: 6),
                    Text('Retry Quiz'),
                  ],
                ),
              ),
            ],
          ),
        );

        if (shouldRetry != true) return;
      }

      // if (_quizResults.containsKey(skillId) && _quizResults[skillId]! < 50.0) {
      //   final shouldRetry = await showDialog<bool>(
      //     context: context,
      //     builder: (context) => AlertDialog(
      //       title: const Text('Retry Quiz?'),
      //       content: Text(
      //           'Your previous score: ${_quizResults[skillId]}%\nYou need 50% to pass.'),
      //       actions: [
      //         TextButton(
      //           onPressed: () => Navigator.pop(context, false),
      //           child: const Text('Cancel'),
      //         ),
      //         TextButton(
      //           onPressed: () => Navigator.pop(context, true),
      //           child: const Text('Retry'),
      //         ),
      //       ],
      //     ),
      //   );
      //
      //   if (shouldRetry != true) return;
      // }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final questions = await skillsApi.fetchQuestions(skillId);
      Navigator.pop(context);

      if (questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No questions available yet.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final result = await Navigator.push<double>(
        context,
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            questions: questions,
            skillName: skillName,
            sessionId:
                "quiz_${skillId}_${DateTime.now().millisecondsSinceEpoch}",
          ),
        ),
      );

      if (result != null) {
        setState(() {
          _quizResults[skillId] = result;
        });

        if (result >= 50.0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '🎉 Congratulations! Passed with ${result.toStringAsFixed(1)}%',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          _handleFailedQuiz(skillId, skillName, result);
        }
      }
    } catch (e) {
      Navigator.of(context).pop();
      print('❌ Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load quiz'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleFailedQuiz(String skillId, String skillName, double score) async {
    final option = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.quiz, color: Colors.amber),
            SizedBox(width: 8),
            Text('Keep Practicing!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You scored: ${score.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You\'re getting closer! You need 50% to demonstrate proficiency in "$skillName".',
            ),
            const SizedBox(height: 8),
            const Text('Would you like to:'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 1),
            child: const Text('Remove Skill'),
            style: TextButton.styleFrom(foregroundColor: Colors.grey),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 2),
            child: const Text('Try Again'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              backgroundColor: AppColors.primaryColor.withOpacity(0.1),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 3),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
            ),
            child: const Text(
              'Keep & Practice Later',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    switch (option) {
      case 1:
        _removeSkillFromLists(skillName);
        break;
      case 2:
        await _takeSkillQuiz(skillId, skillName);
        break;
      case 3:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$skillName" kept. You can retry the quiz anytime!'),
            backgroundColor: Colors.blue,
            action: SnackBarAction(
              label: 'Retry Now',
              textColor: Colors.white,
              onPressed: () => _takeSkillQuiz(skillId, skillName),
            ),
          ),
        );
        break;
    }
  }

  void _removeSkillFromLists(String skillName) {
    setState(() {
      final haveIndex = _selectedSkillsHave.indexOf(skillName);
      if (haveIndex != -1) {
        _selectedSkillsHave.removeAt(haveIndex);
        if (haveIndex < _selectedSkillsHaveIds.length) {
          _selectedSkillsHaveIds.removeAt(haveIndex);
        }
      }

      final wantIndex = _selectedSkillsWant.indexOf(skillName);
      if (wantIndex != -1) {
        _selectedSkillsWant.removeAt(wantIndex);
        if (wantIndex < _selectedSkillsWantIds.length) {
          _selectedSkillsWantIds.removeAt(wantIndex);
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$skillName" removed from your skills'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildSkillsInput({
    required String title,
    required String hint,
    required List<String> selectedSkills,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Color color,
    required String type,
    required bool showSuggestions,
    required List<String> filteredSkills,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                color == AppColors.primaryColor
                    ? Icons.check_circle_outline
                    : Icons.school_outlined,
                color: color,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (selectedSkills.isNotEmpty)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: selectedSkills
                .map(
                  (skill) =>
                      _buildSkillChip(skill, selectedSkills, color, type),
                )
                .toList(),
          )
        else
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.05), color.withOpacity(0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: color.withOpacity(0.1), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20.sp,
                  color: color.withOpacity(0.7),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    AppLocalizations.of(
                          context,
                        )!.translate('add_first_skill') ??
                        'Add your first skill to get started',
                    style: TextStyle(
                      color: color.withOpacity(0.7),
                      fontSize: 14.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: 16.h),
        Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: [
                    isDarkMode ? AppColors.darkCard : Colors.white,
                    isDarkMode
                        ? AppColors.darkCard.withOpacity(0.9)
                        : Colors.white.withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.1),
                    blurRadius: 10.r,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                    fontFamily: 'Tajawal',
                    fontSize: 14.sp,
                  ),
                  prefixIcon: controller.text.isNotEmpty && isArabic
                      ? IconButton(
                          icon: Icon(Icons.clear, color: color, size: 20.sp),
                          onPressed: () {
                            setState(() {
                              if (type == 'have') {
                                setState(() {
                                  _showSkillHaveSuggestions = true;
                                  _filteredSkillsHave = List.from(
                                    _availableSkills,
                                  );
                                });
                              } else {
                                setState(() {
                                  _showSkillWantSuggestions = true;
                                  _filteredSkillsWant = List.from(
                                    _availableSkills,
                                  );
                                });
                              }
                            });
                            focusNode.unfocus();
                          },
                        )
                      : Container(
                          margin: EdgeInsets.only(
                            left: isArabic ? 0 : 16.w,
                            right: isArabic ? 16.w : 12.w,
                          ),
                          child: Icon(Icons.search, color: color, size: 22.sp),
                        ),
                  suffixIcon: controller.text.isNotEmpty && !isArabic
                      ? IconButton(
                          icon: Icon(Icons.clear, color: color, size: 20.sp),
                          onPressed: () {
                            controller.clear();
                            setState(() {
                              if (type == 'have') {
                                _showSkillHaveSuggestions = false;
                              } else {
                                _showSkillWantSuggestions = false;
                              }
                            });
                            focusNode.unfocus();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.transparent,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: color.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: color, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: color.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: 'Tajawal',
                  color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  fontWeight: FontWeight.w500,
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    _addSkill(value.trim(), selectedSkills, type);
                  }
                },
              ),
            ),
            if (showSuggestions && filteredSkills.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      isDarkMode ? AppColors.darkCard : Colors.white,
                      isDarkMode
                          ? AppColors.darkCard.withOpacity(0.9)
                          : Colors.white.withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 15.r,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 200.h),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredSkills.length,
                    itemBuilder: (context, index) {
                      final skill = filteredSkills[index];
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _addSkill(skill, selectedSkills, type),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              border: index < filteredSkills.length - 1
                                  ? Border(
                                      bottom: BorderSide(
                                        color: isDarkMode
                                            ? AppColors.darkGrey.withOpacity(
                                                0.3,
                                              )
                                            : Colors.grey[200]!,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                if (isArabic)
                                  Expanded(
                                    child: Text(
                                      skill,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: 'Tajawal',
                                        color: isDarkMode
                                            ? AppColors.darkText
                                            : AppColors.darkBlue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ),
                                if (!isArabic)
                                  Container(
                                    width: 30.r,
                                    height: 30.r,
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      size: 16.sp,
                                      color: color,
                                    ),
                                  ),
                                if (!isArabic) SizedBox(width: 12.w),
                                if (!isArabic)
                                  Expanded(
                                    child: Text(
                                      skill,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: 'Tajawal',
                                        color: isDarkMode
                                            ? AppColors.darkText
                                            : AppColors.darkBlue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                if (isArabic) SizedBox(width: 12.w),
                                if (isArabic)
                                  Container(
                                    width: 30.r,
                                    height: 30.r,
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      size: 16.sp,
                                      color: color,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 15.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50.r,
              height: 50.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 10.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24.sp),
            ),
            SizedBox(height: 12.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                color: color,
                fontFamily: 'Tajawal',
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              AppLocalizations.of(context)!.translate(label) ?? label,
              style: TextStyle(
                fontSize: isArabic ? 11.sp : 12.sp,
                color: isDarkMode
                    ? color.withOpacity(0.8)
                    : color.withOpacity(0.7),
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w600,
                height: isArabic ? 1.2 : 1.0,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    int passedSkillsCount = 0;
    int haveSkillsCount = _selectedSkillsHave.length;

    for (int i = 0; i < _selectedSkillsHave.length; i++) {
      String? skillId;

      if (i < _selectedSkillsHaveIds.length) {
        skillId = _selectedSkillsHaveIds[i];
      } else {
        final skillName = _selectedSkillsHave[i];
        try {
          final skill = allSkills.firstWhere(
            (s) => s.name.toLowerCase() == skillName.toLowerCase(),
          );
          skillId = skill.id;
        } catch (e) {
          print('⚠️ Error finding ID for $skillName: $e');
        }
      }

      if (skillId != null && skillId.isNotEmpty) {
        final score = _quizResults[skillId];
        if (score != null && score >= 50.0) {
          passedSkillsCount++;
        }
      }
    }

    return Column(
      children: [
        if (haveSkillsCount > 0)
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.darkCard : Colors.grey[50],
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: passedSkillsCount == haveSkillsCount
                    ? Colors.green.withOpacity(0.3)
                    : Colors.orange.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  passedSkillsCount == haveSkillsCount
                      ? Icons.check_circle
                      : Icons.info_outline,
                  color: passedSkillsCount == haveSkillsCount
                      ? Colors.green
                      : Colors.orange,
                  size: 20.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passedSkillsCount == haveSkillsCount
                            ? 'All "Skills I Have" quizzes passed! 🎉'
                            : 'Quizzes Progress 📊',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                          color: isDarkMode
                              ? AppColors.darkText
                              : AppColors.darkBlue,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '$passedSkillsCount of $haveSkillsCount "Skills I Have" passed (≥50%)',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDarkMode
                              ? AppColors.darkGrey
                              : AppColors.grey,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Note: "Skills I Want to Learn" don\'t require a quiz.',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: isDarkMode
                              ? AppColors.darkGrey
                              : AppColors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  color: isDarkMode ? AppColors.darkGrey : Colors.grey[200],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8.r,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    if (_hasChanges()) {
                      _showUnsavedChangesDialog();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppLocalizations.of(context)!.translate('cancel') ??
                          'Cancel',
                      style: TextStyle(
                        fontSize: isArabic ? 14.sp : 16.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                        color: isDarkMode
                            ? AppColors.darkText
                            : Colors.grey[800],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: passedSkillsCount == haveSkillsCount
                        ? [Colors.green, Colors.green.withOpacity(0.8)]
                        : [AppColors.primaryColor, AppColors.accentColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15.r),
                  boxShadow: [
                    BoxShadow(
                      color: passedSkillsCount == haveSkillsCount
                          ? Colors.green.withOpacity(0.4)
                          : AppColors.primaryColor.withOpacity(0.4),
                      blurRadius: 15.r,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            if (_selectedSkillsHave.isEmpty &&
                                _selectedSkillsWant.isEmpty) {
                              _showErrorDialog(
                                'Validation Error',
                                'Please add at least one skill',
                              );
                            } else {
                              _showConfirmUpdateDialog();
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 24.r,
                          height: 24.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                passedSkillsCount == haveSkillsCount
                                    ? Icons.check_circle
                                    : Icons.save_alt,
                                color: Colors.white,
                                size: isArabic ? 18.sp : 20.sp,
                              ),
                              SizedBox(width: isArabic ? 6.w : 8.w),
                              Text(
                                passedSkillsCount == haveSkillsCount
                                    ? 'Save All'
                                    : (AppLocalizations.of(
                                            context,
                                          )!.translate('save_changes') ??
                                          'Save Changes'),
                                style: TextStyle(
                                  fontSize: isArabic ? 14.sp : 16.sp,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Tajawal',
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          setState(() => _isSubmitting = false);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Container(
                    width: 24.r,
                    height: 24.r,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.accentColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: Colors.white, size: 16.sp),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(
                            context,
                          )!.translate('profile_updated') ??
                          'Profile updated successfully!',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: AppColors.primaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (state is ProfileError) {
          setState(() => _isSubmitting = false);
          _showErrorDialog(
            AppLocalizations.of(context)!.translate('update_failed'),
            state.message,
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDarkMode
            ? AppColors.darkBackground
            : AppColors.lightGrey,
        appBar: AppBar(
          backgroundColor: isDarkMode
              ? AppColors.darkSurface
              : AppColors.primaryColor,
          foregroundColor: isDarkMode ? AppColors.darkText : AppColors.white,
          elevation: 0,
          toolbarHeight: 70.h,
          leadingWidth: 60.w,
          leading: Container(
            margin: EdgeInsets.only(
              left: isArabic ? 0 : 10.w,
              right: isArabic ? 10.w : 0,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4.r,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
              onPressed: () {
                if (_hasChanges()) {
                  _showUnsavedChangesDialog();
                } else {
                  Navigator.pop(context);
                }
              },
              padding: EdgeInsets.zero,
              splashRadius: 20.r,
              constraints: BoxConstraints(minWidth: 40.w, minHeight: 40.h),
            ),
          ),
          title: Text(
            AppLocalizations.of(context)!.translate('edit_profile') ??
                'Edit Profile',
            style: TextStyle(
              color: isDarkMode ? AppColors.darkText : AppColors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20.sp,
              fontFamily: 'Tajawal',
            ),
          ),
          centerTitle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: isDarkMode
                ? LinearGradient(
                    colors: [
                      AppColors.darkBackground,
                      AppColors.darkBackground.withOpacity(0.95),
                      AppColors.darkBackground.withOpacity(0.9),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
            color: !isDarkMode ? AppColors.lightGrey : null,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          _buildProfileImage()
                              .animate()
                              .scale(duration: 500.ms)
                              .fadeIn(),
                          SizedBox(height: 16.h),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryColor.withOpacity(0.1),
                                  AppColors.accentColor.withOpacity(0.05),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: TextButton.icon(
                              onPressed: _showImagePickerDialog,
                              icon: Icon(
                                Icons.camera_alt,
                                color: AppColors.primaryColor,
                                size: 20.sp,
                              ),
                              label: Text(
                                AppLocalizations.of(
                                      context,
                                    )!.translate('change_photo') ??
                                    'Change Photo',
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontSize: isArabic ? 14.sp : 15.sp,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 10.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatsCard(
                          icon: Icons.check_circle,
                          value: _selectedSkillsHave.length.toString(),
                          label: 'skills_i_have',
                          color: AppColors.primaryColor,
                        ),
                        _buildStatsCard(
                          icon: Icons.school,
                          value: _selectedSkillsWant.length.toString(),
                          label: 'skills_i_want_to_learn',
                          color: AppColors.accentColor,
                        ),
                      ],
                    ).animate().slideY(begin: 0.2, duration: 600.ms).fadeIn(),
                    SizedBox(height: 32.h),
                    Container(
                      padding: EdgeInsets.only(
                        left: isArabic ? 0 : 8.w,
                        right: isArabic ? 8.w : 0,
                        bottom: 12.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            color: AppColors.primaryColor,
                            size: 22.sp,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                    context,
                                  )!.translate('basic_information') ??
                                  'Basic Information',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                                color: isDarkMode
                                    ? AppColors.darkText
                                    : AppColors.darkBlue,
                                fontFamily: 'Tajawal',
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? AppColors.darkCard
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20.r,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _usernameController,
                                textDirection: isArabic
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText:
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('username') ??
                                      'Username',
                                  labelStyle: TextStyle(
                                    color: isDarkMode
                                        ? AppColors.darkGrey
                                        : AppColors.grey,
                                    fontFamily: 'Tajawal',
                                    fontSize: 14.sp,
                                  ),
                                  prefixIcon: isArabic
                                      ? null
                                      : Container(
                                          margin: EdgeInsets.only(
                                            left: 4.w,
                                            right: 12.w,
                                          ),
                                          child: Icon(
                                            Icons.person,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        ),
                                  suffixIcon: isArabic
                                      ? Container(
                                          margin: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Icon(
                                            Icons.person,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: isDarkMode
                                      ? AppColors.darkBackground.withOpacity(
                                          0.5,
                                        )
                                      : AppColors.lightGrey,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide(
                                      color: AppColors.primaryColor,
                                      width: 2.w,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide(
                                      color: Colors.red,
                                      width: 1.w,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 14.h,
                                  ),
                                ),
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 15.sp,
                                  color: isDarkMode
                                      ? AppColors.darkText
                                      : AppColors.darkBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return AppLocalizations.of(
                                          context,
                                        )!.translate('username_required') ??
                                        'Username is required';
                                  }
                                  if (value.length < 3) {
                                    return AppLocalizations.of(
                                          context,
                                        )!.translate('username_too_short') ??
                                        'Username must be at least 3 characters';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20.h),
                              TextFormField(
                                controller: _bioController,
                                maxLines: 1,
                                textDirection: isArabic
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText:
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('bio') ??
                                      'Bio',
                                  hintText:
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('bio_hint') ??
                                      'Tell us about yourself...',
                                  labelStyle: TextStyle(
                                    color: isDarkMode
                                        ? AppColors.darkGrey
                                        : AppColors.grey,
                                    fontFamily: 'Tajawal',
                                    fontSize: 14.sp,
                                  ),
                                  hintStyle: TextStyle(
                                    color: isDarkMode
                                        ? AppColors.darkGrey
                                        : AppColors.grey,
                                    fontFamily: 'Tajawal',
                                    fontSize: 14.sp,
                                  ),
                                  prefixIcon: isArabic
                                      ? null
                                      : Container(
                                          margin: EdgeInsets.only(
                                            left: 4.w,
                                            right: 12.w,
                                          ),
                                          child: Icon(
                                            Icons.description,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        ),
                                  suffixIcon: isArabic
                                      ? Container(
                                          margin: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Icon(
                                            Icons.description,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: isDarkMode
                                      ? AppColors.darkBackground.withOpacity(
                                          0.5,
                                        )
                                      : AppColors.lightGrey,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide(
                                      color: AppColors.primaryColor,
                                      width: 2.w,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 14.h,
                                  ),
                                ),
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 15.sp,
                                  color: isDarkMode
                                      ? AppColors.darkText
                                      : AppColors.darkBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 20.h),
                              DropdownButtonFormField<AccountType>(
                                value: _selectedAccountType,
                                decoration: InputDecoration(
                                  labelText:
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('account_type'),
                                  labelStyle: TextStyle(
                                    color: isDarkMode
                                        ? AppColors.darkGrey
                                        : AppColors.grey,
                                    fontFamily: 'Tajawal',
                                    fontSize: 14.sp,
                                  ),
                                  prefixIcon: isArabic
                                      ? null
                                      : Container(
                                          margin: EdgeInsets.only(
                                            left: 4.w,
                                            right: 12.w,
                                          ),
                                          child: Icon(
                                            Icons.school,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        ),
                                  suffixIcon: isArabic
                                      ? Container(
                                          margin: EdgeInsets.only(
                                            left: 12.w,
                                            right: 4.w,
                                          ),
                                          child: Icon(
                                            Icons.school,
                                            color: AppColors.primaryColor,
                                            size: 24.sp,
                                          ),
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: isDarkMode
                                      ? AppColors.darkBackground.withOpacity(
                                          0.5,
                                        )
                                      : AppColors.lightGrey,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide(
                                      color: AppColors.primaryColor,
                                      width: 2.w,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 14.h,
                                  ),
                                ),
                                icon: Icon(
                                  Icons.arrow_drop_down,
                                  color: AppColors.primaryColor,
                                ),
                                dropdownColor: isDarkMode
                                    ? AppColors.darkCard
                                    : Colors.white,
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 15.sp,
                                  color: isDarkMode
                                      ? AppColors.darkText
                                      : AppColors.darkBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: AccountType.teacher,
                                    child: Text('Teacher'),
                                  ),
                                  DropdownMenuItem(
                                    value: AccountType.learner,
                                    child: Text('Learner'),
                                  ),
                                  DropdownMenuItem(
                                    value: AccountType.both,
                                    child: Text('Both'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedAccountType = value!;
                                  });
                                },
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .slideX(begin: isArabic ? 0.2 : -0.2, duration: 500.ms)
                        .fadeIn(),
                    SizedBox(height: 24.h),
                    Container(
                      padding: EdgeInsets.only(
                        left: isArabic ? 0 : 8.w,
                        right: isArabic ? 8.w : 0,
                        bottom: 12.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.science,
                            color: AppColors.accentColor,
                            size: 22.sp,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                    context,
                                  )!.translate('skills') ??
                                  'Skills',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                                color: isDarkMode
                                    ? AppColors.darkText
                                    : AppColors.darkBlue,
                                fontFamily: 'Tajawal',
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppLocalizations.of(
                            context,
                          )!.translate('skills_description') ??
                          'Add skills you have and skills you want to learn',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                        fontFamily: 'Tajawal',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 20.h),
                    if (_selectedAccountType == AccountType.teacher ||
                        _selectedAccountType == AccountType.both)
                      Container(
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryColor.withOpacity(0.05),
                                  AppColors.primaryColor.withOpacity(0.02),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryColor.withOpacity(
                                    0.1,
                                  ),
                                  blurRadius: 20.r,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: _buildSkillsInput(
                              title:
                                  AppLocalizations.of(
                                    context,
                                  )!.translate('skills_i_have') ??
                                  'Skills I Have',
                              hint:
                                  AppLocalizations.of(
                                    context,
                                  )!.translate('search_or_add_skill') ??
                                  'Search or add a skill...',
                              selectedSkills: _selectedSkillsHave,
                              controller: _skillHaveController,
                              focusNode: _skillHaveFocusNode,
                              color: AppColors.primaryColor,
                              type: 'have',
                              showSuggestions: _showSkillHaveSuggestions,
                              filteredSkills: _filteredSkillsHave,
                            ),
                          )
                          .animate()
                          .slideX(
                            begin: isArabic ? 0.2 : -0.2,
                            duration: 600.ms,
                          )
                          .fadeIn(),
                    SizedBox(height: 20.h),
                    if (_selectedAccountType == AccountType.learner ||
                        _selectedAccountType == AccountType.both)
                      Container(
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accentColor.withOpacity(0.05),
                                  AppColors.accentColor.withOpacity(0.02),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: AppColors.accentColor.withOpacity(0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentColor.withOpacity(0.1),
                                  blurRadius: 20.r,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: _buildSkillsInput(
                              title:
                                  AppLocalizations.of(
                                    context,
                                  )!.translate('skills_i_want_to_learn') ??
                                  'Skills I Want to Learn',
                              hint:
                                  AppLocalizations.of(
                                    context,
                                  )!.translate('search_or_add_skill') ??
                                  'Search or add a skill...',
                              selectedSkills: _selectedSkillsWant,
                              controller: _skillWantController,
                              focusNode: _skillWantFocusNode,
                              color: AppColors.accentColor,
                              type: 'want',
                              showSuggestions: _showSkillWantSuggestions,
                              filteredSkills: _filteredSkillsWant,
                            ),
                          )
                          .animate()
                          .slideX(
                            begin: isArabic ? 0.2 : -0.2,
                            duration: 700.ms,
                          )
                          .fadeIn(),
                    SizedBox(height: 40.h),
                    _buildActionButtons()
                        .animate()
                        .scale(duration: 500.ms)
                        .fadeIn(),
                    SizedBox(
                      height: MediaQuery.of(context).viewInsets.bottom + 20.h,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _bioController.dispose();
    _skillHaveController.dispose();
    _skillWantController.dispose();
    _skillHaveFocusNode.dispose();
    _skillWantFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

enum AccountType { teacher, learner, both }
