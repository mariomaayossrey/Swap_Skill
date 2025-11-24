import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/models/explore_user_model.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';

class UserCard extends StatelessWidget {
  final ExploreUser user;

  const UserCard({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final exploreCubit = context.read<ExploreCubit>();

    return Container(
      decoration: AppStyles.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Row
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
                child: user.profileImage == null
                    ? Icon(Icons.person, size: 30, color: AppColors.primaryColor)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.username, style: AppStyles.bodyLarge.copyWith(color: AppColors.darkBlue)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: AppColors.accentColor),
                        const SizedBox(width: 4),
                        Text(user.city, style: AppStyles.bodySmall.copyWith(color: AppColors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Skills Section
          _buildSkillsSection('Skills I Have', user.skills),
          const SizedBox(height: 12),
          _buildSkillsSection('Skills I Want', user.desiredSkills),
          const SizedBox(height: 16),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: FutureBuilder<bool>(
              future: exploreCubit.isConnected(user.id),
              builder: (context, snapshotConnected) {
                if (snapshotConnected.connectionState != ConnectionState.done) {
                  return const SizedBox(
                    height: 40,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final connected = snapshotConnected.data ?? false;

                if (connected) {
                  return ElevatedButton(
                    onPressed: null,
                    style: AppStyles.elevatedButtonStyle(AppColors.grey),
                    child: const Text('Friends'),
                  );
                }

                return FutureBuilder<bool>(
                  future: exploreCubit.isRequestPending(user.id),
                  builder: (context, snapshotPending) {
                    if (snapshotPending.connectionState != ConnectionState.done) {
                      return const SizedBox(
                        height: 40,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final pending = snapshotPending.data ?? false;

                    if (pending) {
                      return ElevatedButton(
                        onPressed: null,
                        style: AppStyles.elevatedButtonStyle(AppColors.grey),
                        child: const Text('Pending'),
                      );
                    }

                    return ElevatedButton(
                      onPressed: () {
                        exploreCubit.sendFriendRequest(user.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Friend request sent!'),
                            backgroundColor: AppColors.primaryColor,
                          ),
                        );
                      },
                      style: AppStyles.elevatedButtonStyle(AppColors.primaryColor),
                      child: const Text('Connect'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection(String title, List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppStyles.bodyMedium.copyWith(color: AppColors.darkBlue, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skills.take(5).map((skill) => Chip(
            backgroundColor: AppColors.secondaryColor,
            label: Text(skill, style: AppStyles.caption.copyWith(color: AppColors.darkBlue)),
          )).toList(),
        ),
        if (skills.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('+${skills.length - 5} more', style: AppStyles.caption.copyWith(color: AppColors.grey)),
          ),
      ],
    );
  }
}
