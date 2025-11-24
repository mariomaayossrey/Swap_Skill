import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:image/image.dart' as img;
import 'package:swapskill/features/profile/screens/profile_screen.dart';

import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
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
  AwesomeDialog? _currentDialog;

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedImage;
  String? _imageUrl;
  String? _profileImageBase64;

  // Skills management
  final TextEditingController _skillHaveController = TextEditingController();
  final TextEditingController _skillWantController = TextEditingController();
  final List<String> _selectedSkillsHave = [];
  final List<String> _selectedSkillsWant = [];

  final List<String> _availableSkills = [
    'Flutter', 'Dart', 'UI/UX Design', 'Graphic Design', 'Web Development',
    'Mobile Development', 'Photography', 'Video Editing', 'Content Writing',
    'Digital Marketing', 'Social Media Management', 'Project Management',
    'Data Analysis', 'Machine Learning', 'Artificial Intelligence',
    'Cloud Computing', 'Cybersecurity', 'Blockchain', 'Game Development',
    '3D Modeling', 'Animation', 'Music Production', 'Language Teaching',
    'Fitness Training', 'Yoga', 'Meditation', 'Life Coaching',
  ];
  List<String> _filteredSkills = [];

  // Responsive breakpoints
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) => MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;
  bool _isLargeMobile(BuildContext context) => MediaQuery.of(context).size.width >= 400 && MediaQuery.of(context).size.width < 600;
  bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600;

  // Responsive scaling
  double _getScaleFactor(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 0.85;
    if (width < 400) return 0.9;
    if (width < 600) return 1.0;
    return 1.2;
  }

  double _getVerticalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 12.0 * scale;
    if (_isMediumMobile(context)) return 16.0 * scale;
    if (_isLargeMobile(context)) return 20.0 * scale;
    return 24.0 * scale;
  }

  double _getHorizontalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 10.0 * scale;
    if (_isMediumMobile(context)) return 12.0 * scale;
    if (_isLargeMobile(context)) return 16.0 * scale;
    return 20.0 * scale;
  }

  EdgeInsets _getScreenPadding(BuildContext context) {
    if (_isSmallMobile(context)) return const EdgeInsets.all(16.0);
    if (_isMediumMobile(context)) return const EdgeInsets.all(18.0);
    if (_isLargeMobile(context)) return const EdgeInsets.all(20.0);
    return const EdgeInsets.all(24.0);
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    _usernameController = TextEditingController(text: widget.user.username ?? '');
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _imageUrl = widget.user.profileImageUrl;
    _profileImageBase64 = widget.user.profileImageBase64;

    // Initialize skills
    if (widget.user.skillsList != null && widget.user.skillsList!.isNotEmpty) {
      _selectedSkillsHave.addAll(widget.user.skillsList!);
    }
    if (widget.user.skillsWantToLearn != null && widget.user.skillsWantToLearn!.isNotEmpty) {
      _selectedSkillsWant.addAll(widget.user.skillsWantToLearn!);
    }

    _filteredSkills = _availableSkills;
    _skillHaveController.addListener(_filterSkills);
    _skillWantController.addListener(_filterSkills);
  }

  void _filterSkills() {
    final query = _skillHaveController.text.isNotEmpty
        ? _skillHaveController.text.toLowerCase()
        : _skillWantController.text.toLowerCase();

    setState(() {
      _filteredSkills = query.isEmpty
          ? _availableSkills
          : _availableSkills.where((skill) => skill.toLowerCase().contains(query)).toList();
    });
  }

  void _addSkill(String skill, List<String> targetList) {
    if (!targetList.contains(skill)) {
      setState(() {
        targetList.add(skill);
        _skillHaveController.clear();
        _skillWantController.clear();
      });
    }
  }

  void _removeSkill(String skill, List<String> targetList) {
    setState(() {
      targetList.remove(skill);
    });
  }

  // Base64 Image Conversion Methods
  Future<String?> _convertImageToBase64(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        print('Image file does not exist: $imagePath');
        return null;
      }

      // Read the file bytes
      final bytes = await file.readAsBytes();

      // Decode image to check dimensions and potentially resize
      final image = img.decodeImage(bytes);

      // Resize if too large (max 500x500 pixels to keep base64 size manageable)
      img.Image? resizedImage;
      if (image != null && (image.width > 500 || image.height > 500)) {
        resizedImage = img.copyResize(image, width: 500, height: 500);
      }

      // Convert to bytes (use resized if available)
      final imageBytes = resizedImage != null
          ? img.encodeJpg(resizedImage, quality: 80)
          : bytes;

      // Convert to base64
      final base64String = base64Encode(imageBytes);

      return base64String;
    } catch (e) {
      print('Error converting image to base64: $e');
      return null;
    }
  }

  // Image Picker Methods
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = image;
          _imageUrl = null;
          _profileImageBase64 = null;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      if (e.toString().contains('permission') || e.toString().contains('PERMISSION')) {
        _showPermissionDeniedDialog(source == ImageSource.camera ? 'Camera' : 'Storage');
      } else {
        _showErrorDialog('Failed to pick image: ${e.toString()}');
      }
    }
  }

  void _removeProfilePicture() {
    setState(() {
      _selectedImage = null;
      _imageUrl = null;
      _profileImageBase64 = null;
    });
  }

  // Dialog Methods
  void _showPermissionDeniedDialog(String permission) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('permission_required'),
      desc: AppLocalizations.of(context)!.translateWithParams(
          '${permission.toLowerCase()}_permission_denied',
          {'permission': permission}
      ),
      btnOkText: AppLocalizations.of(context)!.translate('open_settings'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: openAppSettings,
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
    ).show();
  }

  void _showImagePickerDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.infoReverse,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('update_profile_picture'),
      desc: AppLocalizations.of(context)!.translate('choose_update_method'),
      btnCancelText: AppLocalizations.of(context)!.translate('gallery'),
      btnCancelColor: AppColors.accentColor,
      btnCancelIcon: Icons.photo_library,
      btnCancelOnPress: () => _pickImage(ImageSource.gallery),
      btnOkText: AppLocalizations.of(context)!.translate('camera'),
      btnOkColor: AppColors.primaryColor,
      btnOkIcon: Icons.camera_alt,
      btnOkOnPress: () => _pickImage(ImageSource.camera),
    ).show();
  }

  void _showRemovePhotoDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('remove_profile_picture'),
      desc: AppLocalizations.of(context)!.translate('remove_photo_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('remove'),
      btnOkColor: Colors.red,
      btnOkOnPress: _removeProfilePicture,
    ).show();
  }

  void _showErrorDialog(String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('update_failed'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('try_again'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
  }

  void _showUnsavedChangesDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('unsaved_changes'),
      desc: AppLocalizations.of(context)!.translate('unsaved_changes_desc'),
      btnCancelText: AppLocalizations.of(context)!.translate('continue_editing'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('discard'),
      btnOkColor: Colors.orange,
      btnOkOnPress: () => Navigator.pop(context),
    ).show();
  }

  void _showConfirmUpdateDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('update_profile'),
      desc: AppLocalizations.of(context)!.translate('update_profile_confirm'),
      btnCancelText: AppLocalizations.of(context)!.translate('review'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('yes_update'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: _executeProfileUpdate,
    ).show();
  }

  void _executeProfileUpdate() {
    // Show loading dialog immediately
    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.translate('updating_profile'),
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    ).show();

    // Execute the profile update
    if (_selectedImage != null) {
      _updateProfileWithImage().then((_) {
        _showSuccessAndNavigate();
      }).catchError((error) {
        Navigator.pop(context);
        _showErrorDialog(error.toString());
      });
    } else {
      context.read<ProfileCubit>().updateProfile(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        skills: _selectedSkillsHave,
        skillsWantToLearn: _selectedSkillsWant,
        profileImageUrl: _imageUrl,
        profileImageBase64: _profileImageBase64,
      );

      _showSuccessAndNavigate();
    }
  }

  void _showSuccessAndNavigate() {
    Navigator.pop(context);

    Future.delayed(Duration(milliseconds: 100), () {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.scale,
        title: AppLocalizations.of(context)!.translate('success'),
        desc: AppLocalizations.of(context)!.translate('profile_updated_successfully'),
        btnOkText: AppLocalizations.of(context)!.translate('ok'),
        btnOkColor: AppColors.primaryColor,
        btnOkOnPress: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen()),
                (route) => false,
          );
        },
        autoHide: Duration(seconds: 2),
      ).show();
    });
  }

  Future<void> _updateProfileWithImage() async {
    try {
      _showLoadingDialog();

      String imagePath = _selectedImage!.path;

      // Convert image to base64
      String? base64Image = await _convertImageToBase64(imagePath);

      if (base64Image == null) {
        Navigator.of(context, rootNavigator: true).pop();
        _showErrorDialog('Failed to process image. Please try again.');
        return;
      }

      // Update profile with base64 image
      context.read<ProfileCubit>().updateProfile(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        skills: _selectedSkillsHave,
        skillsWantToLearn: _selectedSkillsWant,
        profileImageUrl: null,
        profileImageBase64: base64Image,
      );
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      _showErrorDialog('Failed to update profile: ${e.toString()}');
    }
  }

  void _showLoadingDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.translate('updating_profile'),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
      dismissOnTouchOutside: false,
      dismissOnBackKeyPress: false,
    ).show();
  }

  bool _hasChanges() {
    return _usernameController.text != widget.user.username ||
        _bioController.text != widget.user.bio ||
        _selectedSkillsHave.join(',') != (widget.user.skillsList?.join(',') ?? '') ||
        _selectedSkillsWant.join(',') != (widget.user.skillsWantToLearn?.join(',') ?? '') ||
        _selectedImage != null ||
        _imageUrl != widget.user.profileImageUrl ||
        _profileImageBase64 != widget.user.profileImageBase64;
  }

  // Image Provider with Base64 Support
  ImageProvider? _buildProfileImageProvider() {
    if (_selectedImage != null) {
      return FileImage(File(_selectedImage!.path));
    }
    else if (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(_profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('Error decoding base64 image: $e');
      }
    }
    else if (_imageUrl != null && _imageUrl!.isNotEmpty) {
      if (_imageUrl!.contains('/') && !_imageUrl!.startsWith('http')) {
        return FileImage(File(_imageUrl!));
      } else {
        return NetworkImage(_imageUrl!);
      }
    }
    return null;
  }

  // UI Components
  Widget _buildSkillChip(String skill, List<String> skillList, Color color) {
    return Chip(
      label: Text(
        skill,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: _isSmallMobile(context) ? 10 : 12,
          fontFamily: 'Tajawal',
        ),
      ),
      deleteIcon: Icon(Icons.close, size: _isSmallMobile(context) ? 14 : 16, color: color),
      onDeleted: () => _removeSkill(skill, skillList),
      backgroundColor: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
    ).animate().scale(duration: 300.ms);
  }

  Widget _buildSkillsSubsection({
    required String titleKey,
    required String subtitleKey,
    required List<String> selectedSkills,
    required TextEditingController skillController,
    required IconData icon,
    required Color color,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    final padding = _isSmallMobile(context) ? 12.0 : 16.0;
    final borderRadius = _isSmallMobile(context) ? 12.0 : 16.0;
    final titleFontSize = _isSmallMobile(context) ? 14.0 : 16.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(_isSmallMobile(context) ? 6.0 : 8.0),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    color: color,
                    size: _isSmallMobile(context) ? 16.0 : 20.0
                ),
              ),
              SizedBox(width: _isSmallMobile(context) ? 8.0 : 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate(titleKey),
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    SizedBox(height: 2.0),
                    Text(
                      AppLocalizations.of(context)!.translate(subtitleKey),
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
                        fontSize: _isSmallMobile(context) ? 10.0 : 12.0,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: _isSmallMobile(context) ? 12.0 : 16.0),

          // Selected skills chips
          if (selectedSkills.isNotEmpty) ...[
            Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              children: selectedSkills.map((skill) => _buildSkillChip(skill, selectedSkills, color)).toList(),
            ),
            SizedBox(height: _isSmallMobile(context) ? 12.0 : 16.0),
          ],

          // Skills search input
          Container(
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(_isSmallMobile(context) ? 10.0 : 12.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6.0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: skillController,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.translate('search_or_type_skill'),
                    hintStyle: TextStyle(
                      color: isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
                      fontFamily: 'Tajawal',
                      fontSize: _isSmallMobile(context) ? 12.0 : 14.0,
                    ),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search,
                        color: color,
                        size: _isSmallMobile(context) ? 18.0 : 20.0
                    ),
                    suffixIcon: Icon(Icons.arrow_drop_down,
                        color: color,
                        size: _isSmallMobile(context) ? 18.0 : 20.0
                    ),
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: _isSmallMobile(context) ? 12.0 : 16.0,
                        vertical: _isSmallMobile(context) ? 12.0 : 14.0
                    ),
                  ),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    color: isDarkMode ? AppColors.darkText : Colors.black87,
                    fontSize: _isSmallMobile(context) ? 12.0 : 14.0,
                  ),
                ),

                // Dropdown list
                if (skillController.text.isNotEmpty && _filteredSkills.isNotEmpty)
                  Container(
                    height: _isSmallMobile(context) ? 120.0 : 150.0,
                    decoration: BoxDecoration(
                      color: isDarkMode ? AppColors.darkCard : Colors.white,
                      border: Border(top: BorderSide(color: isDarkMode ? AppColors.darkSurface : Colors.grey[300]!)),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: ListView.builder(
                      itemCount: _filteredSkills.length,
                      itemBuilder: (context, index) {
                        final skill = _filteredSkills[index];
                        return ListTile(
                          leading: Container(
                            width: _isSmallMobile(context) ? 24.0 : 30.0,
                            height: _isSmallMobile(context) ? 24.0 : 30.0,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.add,
                                size: _isSmallMobile(context) ? 12.0 : 16.0,
                                color: color
                            ),
                          ),
                          title: Text(
                            skill,
                            style: TextStyle(
                              fontSize: _isSmallMobile(context) ? 12.0 : 14.0,
                              fontFamily: 'Tajawal',
                              color: isDarkMode ? AppColors.darkText : Colors.black87,
                            ),
                          ),
                          onTap: () => _addSkill(skill, selectedSkills),
                          dense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: _isSmallMobile(context) ? 12.0 : 16.0
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: 0.3, duration: 500.ms).fadeIn();
  }

  Widget _buildSkillsSection() {
    return Column(
      children: [
        _buildSkillsSubsection(
          titleKey: 'skills_i_have',
          subtitleKey: 'skills_have_desc',
          selectedSkills: _selectedSkillsHave,
          skillController: _skillHaveController,
          icon: Icons.check_circle_outline,
          color: Colors.green,
        ),

        SizedBox(height: _getVerticalSpacing(context)),

        _buildSkillsSubsection(
          titleKey: 'skills_i_want_to_learn',
          subtitleKey: 'skills_want_desc',
          selectedSkills: _selectedSkillsWant,
          skillController: _skillWantController,
          icon: Icons.school_outlined,
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildProfileImage() {
    final imageProvider = _buildProfileImageProvider();
    final profileSize = _isSmallMobile(context) ? 80.0 :
    (_isMediumMobile(context) ? 100.0 : 120.0);
    final editButtonSize = _isSmallMobile(context) ? 28.0 :
    (_isMediumMobile(context) ? 32.0 : 36.0);
    final removeButtonSize = _isSmallMobile(context) ? 22.0 :
    (_isMediumMobile(context) ? 24.0 : 28.0);

    return Stack(
      children: [
        // Profile Image Container
        Container(
          width: profileSize,
          height: profileSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 12.0,
                spreadRadius: 1.0,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? Icon(Icons.person,
                size: _isSmallMobile(context) ? 30.0 : 40.0,
                color: Colors.grey.shade400
            )
                : null,
          ),
        ),

        // Edit Button
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: editButtonSize,
            height: editButtonSize,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryColor, AppColors.accentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6.0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.edit,
                  size: _isSmallMobile(context) ? 12.0 : 16.0,
                  color: Colors.white
              ),
              onPressed: _showImagePickerDialog,
              padding: EdgeInsets.zero,
            ),
          ),
        ),

        // Remove Button
        if (imageProvider != null)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: removeButtonSize,
              height: removeButtonSize,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4.0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.close,
                    size: _isSmallMobile(context) ? 10.0 : 12.0,
                    color: Colors.white
                ),
                onPressed: _showRemovePhotoDialog,
                padding: EdgeInsets.zero,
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

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.translate('edit_profile'),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: _isSmallMobile(context) ? 18.0 : 20.0,
            fontFamily: 'Tajawal',
          ),
        ),
        leading: IconButton(
          icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: _isSmallMobile(context) ? 16.0 : 20.0
          ),
          onPressed: () {
            if (_hasChanges()) {
              _showUnsavedChangesDialog();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        centerTitle: true,
      ),
      body: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdated) {
            Navigator.of(context, rootNavigator: true).pop();
          } else if (state is ProfileError) {
            Navigator.of(context, rootNavigator: true).pop();
            _showErrorDialog(state.message);
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: isDarkMode
                ? LinearGradient(
              colors: [AppColors.darkBackground, AppColors.darkSurface],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            )
                : const LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: _getScreenPadding(context),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Image Section
                    _buildProfileImage().animate().scale(duration: 600.ms).fadeIn(),

                    SizedBox(height: _getVerticalSpacing(context)),

                    // Edit Form Card
                    Container(
                      padding: EdgeInsets.all(_isSmallMobile(context) ? 16.0 : 24.0),
                      decoration: BoxDecoration(
                        color: isDarkMode ? AppColors.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(_isSmallMobile(context) ? 20.0 : 24.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20.0,
                            spreadRadius: 1.0,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Username Field
                          CustomTextField(
                            label: AppLocalizations.of(context)!.translate('username'),
                            prefixIcon: Icons.person_outline,
                            controller: _usernameController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a username';
                              }
                              if (value.length < 3) {
                                return 'Username must be at least 3 characters';
                              }
                              return null;
                            },
                          ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

                          SizedBox(height: _getVerticalSpacing(context)),

                          // Bio Field
                          CustomTextField(
                            label: AppLocalizations.of(context)!.translate('bio'),
                            prefixIcon: Icons.info_outline,
                            controller: _bioController,
                            maxLines: 3,
                            validator: (value) {
                              if (value != null && value.length > 150) {
                                return 'Bio must be less than 150 characters';
                              }
                              return null;
                            },
                          ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

                          SizedBox(height: _getVerticalSpacing(context) + 4.0),

                          // Skills Section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.translate('skills'),
                                style: TextStyle(
                                  fontSize: _isSmallMobile(context) ? 14.0 : 16.0,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode ? AppColors.darkText : Colors.black87,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                              SizedBox(height: _isSmallMobile(context) ? 8.0 : 12.0),
                              _buildSkillsSection(),
                            ],
                          ),

                          SizedBox(height: _getVerticalSpacing(context) + 8.0),

                          // Action Buttons
                          BlocBuilder<ProfileCubit, ProfileState>(
                            builder: (context, state) {
                              return Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: CustomButton(
                                      text: AppLocalizations.of(context)!.translate('save_changes'),
                                      onPressed: state is ProfileUpdating
                                          ? (){}
                                          : () {
                                        if (_formKey.currentState!.validate()) {
                                          if (_selectedSkillsHave.isEmpty && _selectedSkillsWant.isEmpty) {
                                            _showErrorDialog(
                                              AppLocalizations.of(context)!.translate('add_at_least_one_skill'),
                                            );
                                          } else {
                                            _showConfirmUpdateDialog();
                                          }
                                        }
                                      },
                                      isLoading: state is ProfileUpdating,
                                      backgroundColor: AppColors.primaryColor,
                                    ),
                                  ).animate().scale(duration: 400.ms).fadeIn(),

                                  SizedBox(height: _getVerticalSpacing(context)),

                                  SizedBox(
                                    width: double.infinity,
                                    child: CustomButton(
                                      text: AppLocalizations.of(context)!.translate('cancel'),
                                      onPressed: () {
                                        if (_hasChanges()) {
                                          _showUnsavedChangesDialog();
                                        } else {
                                          Navigator.pop(context);
                                        }
                                      },
                                      isOutlined: true,
                                      backgroundColor: isDarkMode ? AppColors.darkSurface : Colors.grey.shade400,
                                      textColor: isDarkMode ? AppColors.darkText : Colors.black87,
                                    ),
                                  ).animate().scale(duration: 400.ms).fadeIn(),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),

                    // Bottom spacing
                    SizedBox(height: _getVerticalSpacing(context)),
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
    super.dispose();
  }
}