import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/cubit/profile_state.dart';
import 'package:swapskill/core/entities/UserEntity.dart';
import '../Dialogs/error_dialog.dart';
import '../widgets/profile_image_widget.dart';
import '../widgets/stats_card_widget.dart';
import '../widgets/basic_info_form_widget.dart';
import '../widgets/skills_input_widget.dart';
import '../widgets/action_buttons_widget.dart';
import '../managers/edit_profile_controller.dart';
import '../managers/skills_manager.dart';
import '../managers/profile_image_handler.dart';
import '../managers/profile_form_manager.dart';
import '../dialogs/unsaved_changes_dialog.dart';
import '../dialogs/quiz_confirmation_dialog.dart';

class EditProfileScreen extends StatefulWidget {
  final UserEntity user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late EditProfileController _controller;
  late ProfileImageHandler _imageHandler;
  late SkillsManager _skillsManager;
  late ProfileFormManager _formManager;

  @override
  void initState() {
    super.initState();
    _controller = EditProfileController(widget.user);
    _imageHandler = ProfileImageHandler();
    _skillsManager = SkillsManager();
    _formManager = ProfileFormManager();

    _initializeData();
    _setupListeners();
    _loadInitialData();
  }

  void _initializeData() {
    _controller.initializeData();
    _skillsManager.initializeSkills(widget.user);
  }

  void _setupListeners() {
    _skillsManager.setupListeners(
      onStateChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  Future<void> _loadInitialData() async {
    await _skillsManager.loadTechGroups();
    await _skillsManager.convertUserSkillScoresToQuizResults(widget.user);
    await _skillsManager.loadSkillIdsForExistingSkills();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocListener<ProfileCubit, ProfileState>(
      listener: _handleProfileState,
      child: Scaffold(
        backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightGrey,
        appBar: _buildAppBar(isDarkMode),
        body: _buildBody(isDarkMode),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDarkMode) {
    return AppBar(
      backgroundColor: isDarkMode ? AppColors.darkSurface : AppColors.primaryColor,
      foregroundColor: isDarkMode ? AppColors.darkText : AppColors.white,
      elevation: 0,
      toolbarHeight: 70.h,
      leading: _buildBackButton(),
      title: Text(
        AppLocalizations.of(context)!.translate('edit_profile') ?? 'Edit Profile',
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
    );
  }

  Widget _buildBackButton() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      margin: EdgeInsets.only(
        left: isArabic ? 0 : 10.w,
        right: isArabic ? 10.w : 0,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4.r,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20.sp),
        onPressed: () => _handleBackPress(),
        padding: EdgeInsets.zero,
        splashRadius: 20.r,
      ),
    );
  }

  Widget _buildBody(bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        gradient: isDarkMode ? _buildDarkGradient() : null,
        color: !isDarkMode ? AppColors.lightGrey : null,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          child: Form(
            key: _formManager.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildProfileSection(),
                  ],
                ),
                SizedBox(height: 32.h),
                _buildStatsSection(),
                SizedBox(height: 32.h),
                BasicInfoFormWidget(
                  usernameController: _controller.usernameController,
                  bioController: _controller.bioController,
                  accountType: _controller.accountType,
                  onAccountTypeChanged: (type) {
                    setState(() {
                      _controller.accountType = type;
                    });
                  },
                ),
                SizedBox(height: 24.h),
                _buildSkillsSection(),
                SizedBox(height: 40.h),
                ActionButtonsWidget(
                  isSubmitting: _controller.isSubmitting,
                  haveSkillsCount: _skillsManager.selectedSkillsHave.length,
                  passedSkillsCount: _skillsManager.getPassedSkillsCount(),
                  quizResults: _skillsManager.quizResults,
                  selectedSkillsHaveIds: _skillsManager.selectedSkillsHaveIds,
                  selectedSkillsHave: _skillsManager.selectedSkillsHave,
                  onCancel: _handleBackPress,
                  onSave: _handleSaveProfile,
                ),
                SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Gradient _buildDarkGradient() {
    return LinearGradient(
      colors: [
        AppColors.darkBackground,
        AppColors.darkBackground.withOpacity(0.95),
        AppColors.darkBackground.withOpacity(0.9),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        ProfileImageWidget(
          imageHandler: _imageHandler,
          onImageChanged: () {
            if (mounted) setState(() {});
          },
        ),
        SizedBox(height: 16.h),
        _buildChangePhotoButton(),
      ],
    );
  }

  Widget _buildChangePhotoButton() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor.withOpacity(0.1), AppColors.accentColor.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primaryColor.withOpacity(0.2), width: 1.5),
      ),
      child: TextButton.icon(
        onPressed: () => _imageHandler.showImagePickerDialog(context),
        icon: Icon(Icons.camera_alt, color: AppColors.primaryColor, size: 20.sp),
        label: Text(
          AppLocalizations.of(context)!.translate('change_photo') ?? 'Change Photo',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: isArabic ? 14.sp : 15.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        StatsCardWidget(
          icon: Icons.check_circle,
          value: _skillsManager.selectedSkillsHave.length.toString(),
          label: 'skills_i_have',
          color: AppColors.primaryColor,
        ),
        StatsCardWidget(
          icon: Icons.school,
          value: _skillsManager.selectedSkillsWant.length.toString(),
          label: 'skills_i_want_to_learn',
          color: AppColors.accentColor,
        ),
      ],
    );
  }

  Widget _buildSkillsSection() {
    return Column(
      children: [
        _buildSkillsHeader(),
        SizedBox(height: 20.h),
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor.withOpacity(0.05), AppColors.primaryColor.withOpacity(0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.primaryColor.withOpacity(0.2), width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  blurRadius: 20.r,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SkillsInputWidget(
              title: AppLocalizations.of(context)!.translate('skills_i_have') ?? 'Skills I Have',
              hint: AppLocalizations.of(context)!.translate('search_or_add_skill') ?? 'Search or add a skill...',
              selectedSkills: _skillsManager.selectedSkillsHave,
              controller: _skillsManager.skillHaveController,
              focusNode: _skillsManager.skillHaveFocusNode,
              color: AppColors.primaryColor,
              type: 'have',
              showSuggestions: _skillsManager.showSkillHaveSuggestions,
              filteredSkills: _skillsManager.filteredSkillsHave,
              availableSkills: _skillsManager.availableSkills,
              techGroups: _skillsManager.techGroups,
              quizResults: _skillsManager.quizResults,
              allSkills: _skillsManager.allSkills,
              selectedSkillsIds: _skillsManager.selectedSkillsHaveIds,
              onAddSkill: (skill, type) {
                _skillsManager.addSkill(skill, _skillsManager.selectedSkillsHave, type, context);
                if (mounted) setState(() {});
              },
              onRemoveSkill: (skill, type) {
                _skillsManager.removeSkill(skill, _skillsManager.selectedSkillsHave, type, context);
                if (mounted) setState(() {});
              },
              onTakeQuiz: (skillId, skillName) => _skillsManager.takeSkillQuiz(skillId, skillName, context, () {
                if (mounted) setState(() {});
              }),
              onStateChanged: () {
                if (mounted) setState(() {});
              },
            ),
          ),
        SizedBox(height: 20.h),
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.accentColor.withOpacity(0.05), AppColors.accentColor.withOpacity(0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.accentColor.withOpacity(0.2), width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentColor.withOpacity(0.1),
                  blurRadius: 20.r,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SkillsInputWidget(
              title: AppLocalizations.of(context)!.translate('skills_i_want_to_learn') ?? 'Skills I Want to Learn',
              hint: AppLocalizations.of(context)!.translate('search_or_add_skill') ?? 'Search or add a skill...',
              selectedSkills: _skillsManager.selectedSkillsWant,
              controller: _skillsManager.skillWantController,
              focusNode: _skillsManager.skillWantFocusNode,
              color: AppColors.accentColor,
              type: 'want',
              showSuggestions: _skillsManager.showSkillWantSuggestions,
              filteredSkills: _skillsManager.filteredSkillsWant,
              availableSkills: _skillsManager.availableSkills,
              techGroups: _skillsManager.techGroups,
              quizResults: _skillsManager.quizResults,
              allSkills: _skillsManager.allSkills,
              selectedSkillsIds: _skillsManager.selectedSkillsWantIds,
              onAddSkill: (skill, type) {
                _skillsManager.addSkill(skill, _skillsManager.selectedSkillsWant, type, context);
                if (mounted) setState(() {});
              },
              onRemoveSkill: (skill, type) {
                _skillsManager.removeSkill(skill, _skillsManager.selectedSkillsWant, type, context);
                if (mounted) setState(() {});
              },
              onTakeQuiz: (skillId, skillName) => _skillsManager.takeSkillQuiz(skillId, skillName, context, () {
                if (mounted) setState(() {});
              }),
              onStateChanged: () {
                if (mounted) setState(() {});
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSkillsHeader() {
    final isDarkMode = Provider.of<AppThemeProvider>(context).isDarkMode;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      padding: EdgeInsets.only(
        left: isArabic ? 0 : 8.w,
        right: isArabic ? 8.w : 0,
        bottom: 12.h,
      ),
      child: Row(
        children: [
          Icon(Icons.science, color: AppColors.accentColor, size: 22.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.translate('skills') ?? 'Skills',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                fontFamily: 'Tajawal',
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleProfileState(BuildContext context, ProfileState state) {
    if (state is ProfileUpdated) {
      setState(() {
        _controller.isSubmitting = false;
      });
      _showSuccessSnackBar();
      Navigator.pop(context);
    } else if (state is ProfileError) {
      setState(() {
        _controller.isSubmitting = false;
      });
      ErrorDialog.show(context, 'Update Failed', state.message);
    }
  }

  void _showSuccessSnackBar() {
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
                AppLocalizations.of(context)!.translate('profile_updated') ?? 'Profile updated successfully!',
                style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _handleBackPress() {
    if (_hasChanges()) {
      UnsavedChangesDialog.show(
        context: context,
        onSave: _handleSaveProfile,
        onDiscard: () => Navigator.pop(context),
      );
    } else {
      Navigator.pop(context);
    }
  }

  bool _hasChanges() {
    return _controller.hasChanges(
      originalUser: widget.user,
      currentSkillsHave: _skillsManager.selectedSkillsHave,
      currentSkillsWant: _skillsManager.selectedSkillsWant,
      currentImage: _imageHandler.selectedImage,
      currentImageBase64: _imageHandler.profileImageBase64,
    );
  }

  void _handleSaveProfile() async {
    if (_formManager.formKey.currentState!.validate()) {
      if (_skillsManager.selectedSkillsHave.isEmpty && _skillsManager.selectedSkillsWant.isEmpty) {
        ErrorDialog.show(context, 'Validation Error', 'Please add at least one skill');
      } else {
        _showConfirmUpdateDialog();
      }
    }
  }

  void _showConfirmUpdateDialog() {
    final skillsNeedingQuiz = _skillsManager.getSkillsNeedingQuiz();

    QuizConfirmationDialog.show(
      context: context,
      skillsNeedingQuiz: skillsNeedingQuiz,
      skillsHave: _skillsManager.selectedSkillsHave,
      onSave: () => _saveProfile(),
    );
  }

  Future<void> _saveProfile() async {
    setState(() {
      _controller.isSubmitting = true;
    });

    final imageBase64 = _imageHandler.selectedImage != null
        ? await _imageHandler.convertImageToBase64(_imageHandler.selectedImage!.path)
        : _imageHandler.profileImageBase64;

    final skillScores = _skillsManager.buildSkillScores(context);

    context.read<ProfileCubit>().updateProfileWithScores(
      username: _controller.usernameController.text.trim(),
      bio: _controller.bioController.text.trim(),
      accountType: _controller.accountType.name,
      skillsHave: _skillsManager.selectedSkillsHave,
      skillsWantToLearn: _skillsManager.selectedSkillsWant,
      skillScores: skillScores,
      profileImageBase64: imageBase64,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _imageHandler.dispose();
    _skillsManager.dispose();
    _formManager.dispose();
    super.dispose();
  }
}

enum AccountType { teacher, learner, both }