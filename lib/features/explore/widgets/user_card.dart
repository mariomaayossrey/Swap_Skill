import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swapskill/features/chat/cubit/chat_cubit.dart';
import 'package:swapskill/features/explore/models/explore_user_model.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';

class UserCard extends StatelessWidget {
  final ExploreUser user;

  const UserCard({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppStyles.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Row
          Row(
            children: [
              // Profile Image
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                backgroundImage: user.profileImage != null
                    ? NetworkImage(user.profileImage!)
                    : null,
                child: user.profileImage == null
                    ? Icon(
                  Icons.person,
                  size: 30,
                  color: AppColors.primaryColor,
                )
                    : null,
              ),
              const SizedBox(width: 16),

              // User Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: AppStyles.bodyLarge.copyWith(color: AppColors.darkBlue),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          user.city,
                          style: AppStyles.bodySmall.copyWith(color: AppColors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${user.rating} • ${user.completedSwaps} swaps',
                          style: AppStyles.caption.copyWith(color: AppColors.grey),
                        ),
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
            child: ElevatedButton(
              onPressed: () {
                _connectWithUser(context, user);
              },
              style: AppStyles.elevatedButtonStyle(AppColors.primaryColor),
              child: Text(
                'Connect',
                style: AppStyles.bodyMedium.copyWith(color: AppColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _connectWithUser(BuildContext context, ExploreUser user) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Start chat with the user
    context.read<ChatCubit>().startChat(user.id).then((roomId) {
      // Close loading dialog
      Navigator.pop(context);

      // Navigate to chat screen
      Navigator.pushNamed(
        context,
        '/chat-room',
        arguments: roomId, // Pass the roomId as argument
      );
    }).catchError((error) {
      // Close loading dialog
      Navigator.pop(context);

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to connect: $error'),
          backgroundColor: Colors.red,
        ),
      );
    });
  }

  Widget _buildSkillsSection(String title, List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.bodyMedium.copyWith(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skills.take(5).map((skill) => Chip(
            backgroundColor: AppColors.secondaryColor,
            label: Text(
              skill,
              style: AppStyles.caption.copyWith(color: AppColors.darkBlue),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )).toList(),
        ),
        if (skills.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+${skills.length - 5} more',
              style: AppStyles.caption.copyWith(color: AppColors.grey),
            ),
          ),
      ],
    );
  }
}