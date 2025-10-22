import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';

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
  late TextEditingController usernameController;
  late TextEditingController bioController;
  late TextEditingController skillsController;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController(text: widget.user.username);
    bioController = TextEditingController(text: widget.user.bio);
    skillsController = TextEditingController(text: widget.user.skills);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          AppStrings.editProfile,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.profileUpdated)),
            );
            Navigator.pop(context);
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  // Profile Image with Edit Button
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.8),
                            width: 3,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.grey,
                            backgroundImage: AssetImage('assets/images/profile.png'),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.accentColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                            onPressed: () {
                              // Implement image picker
                            },
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Edit Form
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CustomTextField(
                          label: 'Username',
                          prefixIcon: Icons.person_outline,
                          controller: usernameController,
                        ),

                        const SizedBox(height: 20),

                        CustomTextField(
                          label: 'Bio',
                          prefixIcon: Icons.info_outline,
                          controller: bioController,
                          maxLines: 3,
                        ),

                        const SizedBox(height: 20),

                        CustomTextField(
                          label: 'Skills',
                          prefixIcon: Icons.work_outline,
                          controller: skillsController,
                          maxLines: 2,
                        ),

                        const SizedBox(height: 30),

                        BlocBuilder<ProfileCubit, ProfileState>(
                          builder: (context, state) {
                            return CustomButton(
                              text: AppStrings.saveChanges,
                              // onPressed: state is ProfileUpdating
                              //     ? null
                              //     : () {
                              //   context.read<ProfileCubit>().updateProfile(
                              //     username: usernameController.text.trim(),
                              //     bio: bioController.text.trim(),
                              //     skills: skillsController.text.trim(),
                              //   );
                              // },
                              isLoading: state is ProfileUpdating, onPressed: () {  },
                            );
                          },
                        ),

                        const SizedBox(height: 15),

                        CustomButton(
                          text: AppStrings.cancel,
                          onPressed: () => Navigator.pop(context),
                          isOutlined: true,
                          backgroundColor: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    bioController.dispose();
    skillsController.dispose();
    super.dispose();
  }
}