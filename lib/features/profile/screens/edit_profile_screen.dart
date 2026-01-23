import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:image_cropper/image_cropper.dart';

import '../cubit/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;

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

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedImage;
  String? _profileImageBase64;

  // Skills management
  final TextEditingController _skillHaveController = TextEditingController();
  final TextEditingController _skillWantController = TextEditingController();
  final List<String> _selectedSkillsHave = [];
  final List<String> _selectedSkillsWant = [];

  List<String> _availableSkills = [];
  List<String> _filteredSkillsHave = [];
  List<String> _filteredSkillsWant = [];

  // Animation and UI state
  bool _isImageLoading = false;
  bool _isSubmitting = false;
  final _skillHaveFocusNode = FocusNode();
  final _skillWantFocusNode = FocusNode();
  bool _showSkillHaveSuggestions = false;
  bool _showSkillWantSuggestions = false;

  // Track which skill input is currently active
  String _activeSkillInput = 'have'; // 'have' or 'want'

  @override
  void initState() {
    super.initState();
    _initializeData();
    _loadAvailableSkills();
    _setupListeners();
  }

  void _setupListeners() {
    _skillHaveController.addListener(() {
      if (_skillHaveController.text.isNotEmpty) {
        setState(() {
          _activeSkillInput = 'have';
          _showSkillHaveSuggestions = true;
          _showSkillWantSuggestions = false;
        });
        _filterSkills(_skillHaveController.text, 'have');
      } else {
        setState(() => _showSkillHaveSuggestions = false);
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
      } else {
        setState(() => _showSkillWantSuggestions = false);
      }
    });
  }

  Future<void> _loadAvailableSkills() async {
    try {
      final String response = await rootBundle.loadString('assets/data/skills.json');
      final List<dynamic> data = json.decode(response);

      setState(() {
        _availableSkills = data.map((e) => e.toString()).toList();
        _filteredSkillsHave = _availableSkills;
        _filteredSkillsWant = _availableSkills;
      });
    } catch (e) {

      _filteredSkillsHave = _availableSkills;
      _filteredSkillsWant = _availableSkills;
    }
  }

  void _initializeData() {
    _usernameController = TextEditingController(text: widget.user.username ?? '');
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _profileImageBase64 = widget.user.profileImageBase64;

    if (widget.user.skillsList != null && widget.user.skillsList!.isNotEmpty) {
      _selectedSkillsHave.addAll(widget.user.skillsList!);
    }
    if (widget.user.skillsWantToLearn != null && widget.user.skillsWantToLearn!.isNotEmpty) {
      _selectedSkillsWant.addAll(widget.user.skillsWantToLearn!);
    }
  }

  void _filterSkills(String query, String type) {
    setState(() {
      final filtered = _availableSkills
          .where((skill) => skill.toLowerCase().contains(query.toLowerCase()))
          .toList();

      if (type == 'have') {
        _filteredSkillsHave = filtered;
      } else {
        _filteredSkillsWant = filtered;
      }
    });
  }

  void _addSkill(String skill, List<String> targetList, String type) {
    // Check if skill exists in available skills
    if (!_availableSkills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
      // Skill not in available list, show error
      _showErrorDialog(
        AppLocalizations.of(context)!.translate('invalid_skill'),
        AppLocalizations.of(context)!.translate('please_select_from_suggestions') ,
      );
      return;
    }

    // Check if skill already exists in the target list
    if (targetList.any((s) => s.toLowerCase() == skill.toLowerCase())) {
      _showSuccessFeedback(
        AppLocalizations.of(context)!.translate('skill_already_added') ,
        Icons.info_outline,
        Colors.orange,
      );
      return;
    }

    setState(() {
      targetList.add(skill);
      if (type == 'have') {
        _skillHaveController.clear();
        _showSkillHaveSuggestions = false;
        _skillHaveFocusNode.unfocus();
      } else {
        _skillWantController.clear();
        _showSkillWantSuggestions = false;
        _skillWantFocusNode.unfocus();
      }
    });

    _showSuccessFeedback(
      AppLocalizations.of(context)!.translate('skill_added') ,
      Icons.check_circle_outline,
      type == 'have' ? AppColors.primaryColor : AppColors.accentColor,
    );
  }

  void _removeSkill(String skill, List<String> targetList, String type) {
    setState(() {
      targetList.remove(skill);
    });

    _showSuccessFeedback(
      AppLocalizations.of(context)!.translate('skill_removed') ,
      Icons.remove_circle_outline,
      type == 'have' ? AppColors.primaryColor.withOpacity(0.8) : AppColors.accentColor.withOpacity(0.8),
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
        _showPermissionDeniedDialog(source == ImageSource.camera ? 'Camera' : 'Gallery');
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
              toolbarTitle: AppLocalizations.of(context)!.translate('crop_image') ?? 'Crop Image',
              toolbarColor: AppColors.primaryColor,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
              showCropGrid: true,
              hideBottomControls: false,
            ),
            IOSUiSettings(
              title: AppLocalizations.of(context)!.translate('crop_image') ?? 'Crop Image',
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
            AppLocalizations.of(context)!.translate('image_cropped') ?? 'Image cropped successfully',
            Icons.crop,
            AppColors.primaryColor,
          );
        } else {
          setState(() {
            _selectedImage = pickedImage;
            _profileImageBase64 = null;
          });

          _showSuccessFeedback(
            AppLocalizations.of(context)!.translate('image_selected') ?? 'Image selected',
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
        AppLocalizations.of(context)!.translate('failed_to_pick_image') ?? 'Failed to pick image',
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
        final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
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
                // Header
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
                        AppLocalizations.of(context)!.translate('profile_picture') ?? 'Profile Picture',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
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

                // Zoomable Image
                Expanded(
                  child: PhotoView(
                    imageProvider: imageProvider,
                    minScale: PhotoViewComputedScale.contained * 0.8,
                    maxScale: PhotoViewComputedScale.covered * 3,
                    initialScale: PhotoViewComputedScale.contained,
                    backgroundDecoration: BoxDecoration(
                      color: isDarkMode ? AppColors.darkBackground : Colors.white,
                    ),
                    loadingBuilder: (context, event) => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),

                // Instructions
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
                        AppLocalizations.of(context)!.translate('pinch_to_zoom') ?? 'Pinch to zoom',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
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
    _showAwesomeDialog(
      type: DialogType.warning,
      title: AppLocalizations.of(context)!.translate('permission_required'),
      desc: AppLocalizations.of(context)!.translate('${permission.toLowerCase()}_permission_denied_desc')  ,
      okText: AppLocalizations.of(context)!.translate('open_settings') ,
      onOk: openAppSettings,
      cancelText: AppLocalizations.of(context)!.translate('cancel') ,
      okColor: AppColors.primaryColor,
    );
  }

  void _showImagePickerDialog() {
    _showAwesomeDialog(
      type: DialogType.info,
      title: AppLocalizations.of(context)!.translate('update_profile_picture') ,
      desc: AppLocalizations.of(context)!.translate('choose_update_method') ,
      okText: AppLocalizations.of(context)!.translate('camera') ,
      onOk: () => _pickImage(ImageSource.camera),
      cancelText: AppLocalizations.of(context)!.translate('gallery') ,
      onCancel: () => _pickImage(ImageSource.gallery),
      okColor: AppColors.primaryColor,
    );
  }

  void _showErrorDialog(String title, String message) {
    _showAwesomeDialog(
      type: DialogType.error,
      title: title,
      desc: message,
      okText: AppLocalizations.of(context)!.translate('try_again') ,
      okColor: Colors.red,
    );
  }

  void _showUnsavedChangesDialog() {
    _showAwesomeDialog(
      type: DialogType.warning,
      title: AppLocalizations.of(context)!.translate('unsaved_changes') ,
      desc: AppLocalizations.of(context)!.translate('unsaved_changes_desc') ,
      okText: AppLocalizations.of(context)!.translate('discard') ,
      onOk: () => Navigator.pop(context),
      cancelText: AppLocalizations.of(context)!.translate('continue_editing') ?? 'Continue Editing',
      okColor: AppColors.accentColor,
    );
  }

  void _showConfirmUpdateDialog() {
    _showAwesomeDialog(
      type: DialogType.question,
      title: AppLocalizations.of(context)!.translate('update_profile') ?? 'Update Profile',
      desc: AppLocalizations.of(context)!.translate('update_profile_confirm') ?? 'Are you sure you want to update your profile?',
      okText: AppLocalizations.of(context)!.translate('yes_update') ?? 'Yes, Update',
      onOk: _executeProfileUpdate,
      cancelText: AppLocalizations.of(context)!.translate('review') ?? 'Review',
      okColor: AppColors.primaryColor,
    );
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
          skills: _selectedSkillsHave,
          skillsWantToLearn: _selectedSkillsWant,
          profileImageBase64: base64Image,
        );
      } catch (e) {
        setState(() => _isSubmitting = false);
        _showErrorDialog(
          AppLocalizations.of(context)!.translate('update_failed') ?? 'Update Failed',
          e.toString(),
        );
      }
    } else {
      context.read<ProfileCubit>().updateProfile(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        skills: _selectedSkillsHave,
        skillsWantToLearn: _selectedSkillsWant,
        profileImageBase64: _profileImageBase64,
      );
    }
  }

  bool _hasChanges() {
    return _usernameController.text != widget.user.username ||
        _bioController.text != widget.user.bio ||
        _selectedSkillsHave.join(',') != (widget.user.skillsList?.join(',') ?? '') ||
        _selectedSkillsWant.join(',') != (widget.user.skillsWantToLearn?.join(',') ?? '') ||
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
              ? [AppColors.darkPrimaryColor.withOpacity(0.3), AppColors.darkAccentColor.withOpacity(0.2)]
              : [AppColors.primaryColor.withOpacity(0.2), AppColors.secondaryColor.withOpacity(0.1)],
        ),
        boxShadow: [
          BoxShadow(
            color: (isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor).withOpacity(0.3),
            blurRadius: 20.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Profile image container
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
                  color: isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
                ),
              )
                  : imageProvider != null
                  ? GestureDetector(
                onTap: _showImageZoom,
                child: Image(
                  image: imageProvider!,
                  fit: BoxFit.cover,
                ),
              )
                  : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDarkMode
                        ? [AppColors.darkPrimaryColor.withOpacity(0.3), AppColors.darkAccentColor.withOpacity(0.1)]
                        : [AppColors.primaryColor.withOpacity(0.3), AppColors.accentColor.withOpacity(0.1)],
                  ),
                ),
                child: Icon(
                  Icons.person,
                  size: 50.sp,
                  color: (isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor).withOpacity(0.5),
                ),

              ),
            ),
          ),

          // Camera icon overlay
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

          // Loading overlay
          if (_isImageLoading)
            Container(
              width: 120.r,
              height: 120.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.5),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),

          // Edit indicator
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6.r,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.edit,
                size: 16.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String skill, List<String> skillList, Color color, String type) {
    final locale = Localizations.localeOf(context);
    final isArabic = locale.languageCode == 'ar';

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
          onTap: () {},
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: color.withOpacity(0.3), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 4.r,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isArabic)
                  GestureDetector(
                    onTap: () => _removeSkill(skill, skillList, type),
                    child: Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 12.sp,
                        color: color,
                      ),
                    ),
                  ),
                if (isArabic) SizedBox(width: 6.w),
                if (!isArabic)
                  Icon(
                    Icons.circle,
                    size: 8.sp,
                    color: color,
                  ),
                if (!isArabic) SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    skill,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                      fontFamily: 'Tajawal',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!isArabic) SizedBox(width: 8.w),
                if (!isArabic)
                  GestureDetector(
                    onTap: () => _removeSkill(skill, skillList, type),
                    child: Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 12.sp,
                        color: color,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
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
    required String type, // 'have' or 'want'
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
                color == AppColors.primaryColor ? Icons.check_circle_outline : Icons.school_outlined,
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

        // Selected skills chips
        if (selectedSkills.isNotEmpty)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: selectedSkills
                .map((skill) => _buildSkillChip(skill, selectedSkills, color, type))
                .toList(),
          )
        else
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.05),
                  color.withOpacity(0.02),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: color.withOpacity(0.1),
                width: 1.5,
              ),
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
                    AppLocalizations.of(context)!.translate('add_first_skill') ?? 'Add your first skill to get started',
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

        // Skills input with suggestions
        Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  colors: [
                    isDarkMode ? AppColors.darkCard : Colors.white,
                    isDarkMode ? AppColors.darkCard.withOpacity(0.9) : Colors.white.withOpacity(0.9),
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
                    icon: Icon(
                      Icons.clear,
                      color: color,
                      size: 20.sp,
                    ),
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
                      : Container(
                    margin: EdgeInsets.only(left: isArabic ? 0 : 16.w, right: isArabic ? 16.w : 12.w),
                    child: Icon(
                      Icons.search,
                      color: color,
                      size: 22.sp,
                    ),
                  ),
                  suffixIcon: controller.text.isNotEmpty && !isArabic
                      ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: color,
                      size: 20.sp,
                    ),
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
                    borderSide: BorderSide(
                      color: color,
                      width: 2,
                    ),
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

            // Suggestions dropdown
            if (showSuggestions && filteredSkills.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      isDarkMode ? AppColors.darkCard : Colors.white,
                      isDarkMode ? AppColors.darkCard.withOpacity(0.9) : Colors.white.withOpacity(0.9),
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
                                      ? AppColors.darkGrey.withOpacity(0.3)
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
                                        color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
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
                                        color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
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
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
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
              child: Icon(
                icon,
                color: Colors.white,
                size: 24.sp,
              ),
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
                color: isDarkMode ? color.withOpacity(0.8) : color.withOpacity(0.7),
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

    return Row(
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
                  AppLocalizations.of(context)!.translate('cancel') ?? 'Cancel',
                  style: TextStyle(
                    fontSize: isArabic ? 14.sp : 16.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Tajawal',
                    color: isDarkMode ? AppColors.darkText : Colors.grey[800],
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
                colors: [AppColors.primaryColor, AppColors.accentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.4),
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
                  if (_selectedSkillsHave.isEmpty && _selectedSkillsWant.isEmpty) {
                    _showErrorDialog(
                      AppLocalizations.of(context)!.translate('validation_error') ?? 'Validation Error',
                      AppLocalizations.of(context)!.translate('add_at_least_one_skill') ?? 'Please add at least one skill',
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
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.save_alt,
                      color: Colors.white,
                      size: isArabic ? 18.sp : 20.sp,
                    ),
                    SizedBox(width: isArabic ? 6.w : 8.w),
                    Text(
                      AppLocalizations.of(context)!.translate('save_changes') ?? 'Save Changes',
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
                      gradient: LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.accentColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.translate('profile_updated') ?? 'Profile updated successfully!',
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (state is ProfileError) {
          setState(() => _isSubmitting = false);
          _showErrorDialog(
            AppLocalizations.of(context)!.translate('update_failed') ,
            state.message,
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightGrey,

          appBar: AppBar(
            backgroundColor: isDarkMode ? AppColors.darkSurface : AppColors.primaryColor,
            foregroundColor: isDarkMode ? AppColors.darkText : AppColors.white,
            elevation: 0,
            toolbarHeight: 70.h,
            leadingWidth: 60.w, // Reduced for smaller button area
            leading: Container(
              margin: EdgeInsets.only(left: isArabic ? 0 : 10.w, right: isArabic ? 10.w : 0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12), // Reduced opacity
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2), // Reduced opacity
                  width: 1.w, // Thinner border
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1), // Reduced opacity
                    blurRadius: 4.r, // Much smaller blur
                    spreadRadius: 0, // No spread
                    offset: const Offset(0, 1), // Smaller offset
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded, // Always use same icon
                  color: Colors.white,
                  size: 20.sp, // Slightly smaller
                ),
                onPressed: () {
                  if (_hasChanges()) {
                    _showUnsavedChangesDialog();
                  } else {
                    Navigator.pop(context);
                  }
                },
                padding: EdgeInsets.zero,
                splashRadius: 20.r, // Smaller splash
                constraints: BoxConstraints(
                  minWidth: 40.w, // Smaller minimum width
                  minHeight: 40.h, // Smaller minimum height
                ),
              ),
            ),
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
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(20.r),
              ),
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
                    // Profile Image Section
                    Center(
                      child: Column(
                        children: [
                          _buildProfileImage().animate().scale(duration: 500.ms).fadeIn(),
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
                                AppLocalizations.of(context)!.translate('change_photo') ?? 'Change Photo',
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

                    // Stats Cards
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

                    // Basic Information Section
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
                              AppLocalizations.of(context)!.translate('basic_information') ?? 'Basic Information',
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
                    ),

                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: isDarkMode ? AppColors.darkCard : AppColors.white,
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
                            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.translate('username') ?? 'Username',
                              labelStyle: TextStyle(
                                color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                                fontFamily: 'Tajawal',
                                fontSize: 14.sp,
                              ),
                              prefixIcon: isArabic ? null : Container(
                                margin: EdgeInsets.only(left: 4.w, right: 12.w),
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.primaryColor,
                                  size: 24.sp,
                                ),
                              ),
                              suffixIcon: isArabic ? Container(
                                margin: EdgeInsets.only(left: 12.w, right: 4.w),
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.primaryColor,
                                  size: 24.sp,
                                ),
                              ) : null,
                              filled: true,
                              fillColor: isDarkMode ? AppColors.darkBackground.withOpacity(0.5) : AppColors.lightGrey,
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
                              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                              fontWeight: FontWeight.w500,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!.translate('username_required') ?? 'Username is required';
                              }
                              if (value.length < 3) {
                                return AppLocalizations.of(context)!.translate('username_too_short') ?? 'Username must be at least 3 characters';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          TextFormField(
                            controller: _bioController,
                            maxLines: 1,
                            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.translate('bio') ?? 'Bio',
                              hintText: AppLocalizations.of(context)!.translate('bio_hint') ?? 'Tell us about yourself...',
                              labelStyle: TextStyle(
                                color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                                fontFamily: 'Tajawal',
                                fontSize: 14.sp,
                              ),
                              hintStyle: TextStyle(
                                color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                                fontFamily: 'Tajawal',
                                fontSize: 14.sp,
                              ),
                              prefixIcon: isArabic ? null : Container(
                                margin: EdgeInsets.only(left: 4.w, right: 12.w),
                                child: Icon(
                                  Icons.description,
                                  color: AppColors.primaryColor,
                                  size: 24.sp,
                                ),
                              ),
                              suffixIcon: isArabic ? Container(
                                margin: EdgeInsets.only(left: 12.w, right: 4.w),
                                child: Icon(
                                  Icons.description,
                                  color: AppColors.primaryColor,
                                  size: 24.sp,
                                ),
                              ) : null,
                              filled: true,
                              fillColor: isDarkMode ? AppColors.darkBackground.withOpacity(0.5) : AppColors.lightGrey,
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
                              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ).animate().slideX(begin: isArabic ? 0.2 : -0.2, duration: 500.ms).fadeIn(),

                    SizedBox(height: 32.h),

                    // Skills Section Header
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
                    ),

                    Text(
                      AppLocalizations.of(context)!.translate('skills_description') ?? 'Add skills you have and skills you want to learn',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: isDarkMode ? AppColors.darkGrey : AppColors.grey,
                        fontFamily: 'Tajawal',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 20.h),

                    // Skills I Have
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
                        border: Border.all(color: AppColors.primaryColor.withOpacity(0.2), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            blurRadius: 20.r,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: _buildSkillsInput(
                        title: AppLocalizations.of(context)!.translate('skills_i_have') ?? 'Skills I Have',
                        hint: AppLocalizations.of(context)!.translate('search_or_add_skill') ?? 'Search or add a skill...',
                        selectedSkills: _selectedSkillsHave,
                        controller: _skillHaveController,
                        focusNode: _skillHaveFocusNode,
                        color: AppColors.primaryColor,
                        type: 'have',
                        showSuggestions: _showSkillHaveSuggestions,
                        filteredSkills: _filteredSkillsHave,
                      ),
                    ).animate().slideX(begin: isArabic ? 0.2 : -0.2, duration: 600.ms).fadeIn(),

                    SizedBox(height: 20.h),

                    // Skills I Want to Learn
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
                        border: Border.all(color: AppColors.accentColor.withOpacity(0.2), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentColor.withOpacity(0.1),
                            blurRadius: 20.r,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: _buildSkillsInput(
                        title: AppLocalizations.of(context)!.translate('skills_i_want_to_learn') ?? 'Skills I Want to Learn',
                        hint: AppLocalizations.of(context)!.translate('search_or_add_skill') ?? 'Search or add a skill...',
                        selectedSkills: _selectedSkillsWant,
                        controller: _skillWantController,
                        focusNode: _skillWantFocusNode,
                        color: AppColors.accentColor,
                        type: 'want',
                        showSuggestions: _showSkillWantSuggestions,
                        filteredSkills: _filteredSkillsWant,
                      ),
                    ).animate().slideX(begin: isArabic ? 0.2 : -0.2, duration: 700.ms).fadeIn(),

                    SizedBox(height: 40.h),

                    // Action Buttons
                    _buildActionButtons().animate().scale(duration: 500.ms).fadeIn(),

                    SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20.h),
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