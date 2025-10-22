import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/profile/cubit/profile_cubit.dart';
import 'package:swapskill/features/profile/screens/edit_profile_screen.dart';

import '../../../core/services/firebase_user_service.dart';
import '../../../widgets/custom_button.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (context) => ProfileCubit(
              userService: FirebaseUserService(),
              userId: authState.user.id,
            ),
            child: const _ProfileScreenContent(),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  Widget _buildTextField({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: AppColors.primaryColor),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
        controller: TextEditingController(text: value),
        readOnly: true,
      ),
    );
  }

  Widget _buildMiniCard({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
  }) {
    return Container(
      width: 160,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.user;

          return Scaffold(
            body: Container(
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
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Profile Image
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.8),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 65,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey,
                            backgroundImage: AssetImage('assets/images/profile.png'),
                          ),
                        ),
                      ).animate().scale(duration: 600.ms).fadeIn(),

                      const SizedBox(height: 20),

                      // User Info
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      const SizedBox(height: 25),

                      // Stats Cards
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildMiniCard(
                            icon: Icons.work_outline,
                            label: 'Skills',
                            count: '12',
                            color: Colors.blue,
                          ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),

                          _buildMiniCard(
                            icon: Icons.handshake_outlined,
                            label: 'Exchanges',
                            count: '8',
                            color: Colors.green,
                          ).animate().slideX(begin: 0.5, duration: 400.ms).fadeIn(),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // Profile Details Card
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
                            _buildTextField(
                              icon: Icons.person_outline,
                              label: 'Username',
                              value: user.username ?? 'Not set',
                            ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

                            const SizedBox(height: 20),

                            _buildTextField(
                              icon: Icons.info_outline,
                              label: 'Bio',
                              value: user.bio ?? 'No bio yet',
                            ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),

                            const SizedBox(height: 20),

                            _buildTextField(
                              icon: Icons.work_outline,
                              label: 'Skills',
                              value: user.skills ?? 'No skills added',
                            ).animate().slideX(begin: -0.3, duration: 700.ms).fadeIn(),

                            const SizedBox(height: 30),

                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: AppStrings.editProfile,
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EditProfileScreen(user: user),
                                        ),
                                      );
                                    },
                                    backgroundColor: AppColors.primaryColor,
                                  ).animate().scale(duration: 400.ms).fadeIn(),
                                ),

                                const SizedBox(width: 15),

                                Expanded(
                                  child: CustomButton(
                                    text: AppStrings.logOut,
                                    onPressed: () {
                                      context.read<AuthCubit>().signOut();
                                    },
                                    isOutlined: true,
                                    backgroundColor: Colors.red,
                                  ).animate().scale(duration: 400.ms).fadeIn(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}