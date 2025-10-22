import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/features/home/cubit/home_cubit.dart';
import 'package:swapskill/features/home/widgets/skill_card.dart';
import 'package:swapskill/features/profile/screens/profile_screen.dart';

import '../cubit/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit()..loadSkills(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to',
                      style: AppStyles.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ).animate().fadeIn(duration: 400.ms),

                    Text(
                      AppStrings.appName,
                      style: AppStyles.titleLarge.copyWith(
                        color: Colors.white,
                      ),
                    ).animate().fadeIn(duration: 500.ms),
                  ],
                ),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfileScreen()),
                    );
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      backgroundImage: AssetImage('assets/images/profile.png'),
                    ),
                  ).animate().scale(duration: 400.ms).fadeIn(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.white.withOpacity(0.7), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search for skills...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSection(BuildContext context) {
    return Expanded(
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is HomeError) {
            return Center(
              child: Text(
                state.message,
                style: AppStyles.bodyMedium,
              ),
            );
          }

          if (state is HomeLoaded) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  Text(
                    'Available Skills',
                    style: AppStyles.titleMedium.copyWith(
                      color: AppColors.darkBlue,
                    ),
                  ).animate().fadeIn(duration: 400.ms),

                  const SizedBox(height: 10),

                  Text(
                    'Discover and exchange skills with our community',
                    style: AppStyles.bodySmall.copyWith(
                      color: Colors.grey,
                    ),
                  ).animate().fadeIn(duration: 500.ms),

                  const SizedBox(height: 20),

                  Expanded(
                    child: ListView.builder(
                      itemCount: state.skills.length,
                      itemBuilder: (context, index) {
                        final skill = state.skills[index];
                        return SkillCard(
                          title: skill['title'],
                          category: skill['category'],
                          onTap: () {
                            // Handle skill tap
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Selected: ${skill['title']}')),
                            );
                          },
                          index: index,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          _buildSkillsSection(context),
        ],
      ),
    );
  }
}