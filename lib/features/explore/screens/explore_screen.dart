import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/widgets/user_card.dart';
import 'package:swapskill/features/explore/widgets/search_filter_section.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load users when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExploreCubit>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Text(
          'Explore',
          style: AppStyles.bodyLarge.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Search and Filter Section
              SearchFilterSection(
                searchController: _searchController,
                onSearchChanged: (query) {
                  context.read<ExploreCubit>().searchUsers(query);
                },
                onCitySelected: (city) {
                  context.read<ExploreCubit>().filterByCity(city);
                },
                onSkillSelected: (skill) {
                  context.read<ExploreCubit>().filterBySkill(skill);
                },
                onClearFilters: () {
                  _searchController.clear();
                  context.read<ExploreCubit>().clearFilters();
                },
                onLoadSkillMatches: (skills) {
                  context.read<ExploreCubit>().loadSkillMatches(skills);
                },
              ),
              const SizedBox(height: 20),

              // Users List
              Expanded(
                child: BlocBuilder<ExploreCubit, ExploreState>(
                  builder: (context, state) {
                    final exploreCubit = context.read<ExploreCubit>();

                    if (state is ExploreLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      );
                    }

                    if (state is ExploreError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppColors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.message,
                              style: AppStyles.bodyMedium.copyWith(color: AppColors.grey),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => exploreCubit.loadUsers(),
                              style: AppStyles.elevatedButtonStyle(AppColors.primaryColor),
                              child: Text(
                                'Try Again',
                                style: AppStyles.bodyMedium.copyWith(color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is ExploreLoaded) {
                      final users = exploreCubit.filteredUsers;

                      if (users.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: AppColors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No users found',
                                style: AppStyles.bodyLarge.copyWith(color: AppColors.grey),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try adjusting your search or filters',
                                style: AppStyles.bodySmall.copyWith(color: AppColors.grey),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: UserCard(user: users[index]),
                          );
                        },
                      );
                    }

                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}