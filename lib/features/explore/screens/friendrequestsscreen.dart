import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/screens/user_detail_screen.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';
import '../../../features/chat/cubit/chat_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../repository/friend_request_repository.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/user_model.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';

class FriendRequestsScreen extends StatelessWidget {
  final dynamic user;
  const FriendRequestsScreen({Key? key, this.user}) : super(key: key);

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;



    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                AppLocalizations.of(context)!.translate('loading_requests'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedEmptyState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? LinearGradient(
          colors: [AppColors.darkBackground, AppColors.darkSurface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.1)
                        : Colors.white.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  size: 60,
                ),
              ).animate().scale(duration: 800.ms),
              const SizedBox(height: 30),
              Text(
                AppLocalizations.of(context)!.translate('no_requests'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                AppLocalizations.of(context)!.translate('when_someone_sends'),
                style: TextStyle(
                  color: isDarkMode
                      ? AppColors.darkText.withOpacity(0.7)
                      : Colors.white70,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? AppColors.darkCard : Colors
                      .white,
                  foregroundColor: isDarkMode ? Colors.white : AppColors
                      .primaryColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  AppLocalizations.of(context)!.translate('go_back'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildEnhancedRequestCard(DocumentSnapshot request, UserModel user,
      BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final currentUserId = (context
        .read<AuthCubit>()
        .state as AuthAuthenticated).user.id;
    final requestId = request.id;
    final senderId = request['senderId'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Info Section
            Row(
              children: [
                _buildEnhancedProfileImage(
                    user.profileImageUrl, size: 60, isDarkMode: isDarkMode),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.username!,
                        style: TextStyle(
                          color: isDarkMode ? AppColors.darkText : AppColors
                              .darkBlue,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().slideX(begin: 0.5, duration: 300.ms).fadeIn(),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)!.translate(
                            'wants_to_connect'),
                        style: TextStyle(
                          color: isDarkMode
                              ? AppColors.darkText.withOpacity(0.7)
                              : Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ).animate().slideX(begin: 0.5, duration: 400.ms).fadeIn(),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) =>  UserDetailScreen(user: user,),
                          ),);
                        },
                        child: Text(
                          AppLocalizations.of(context)!.translate(
                              'tap_to_view_profile'),
                          style: TextStyle(
                            color: isDarkMode
                                ? AppColors.primaryColor.withOpacity(0.5)
                                : AppColors.primaryColor.withOpacity(0.7),
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Skills Preview (if available)
            _buildSkillsPreview(
                context, _getSkillsList(user.skillsList), isDarkMode),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    textKey: 'accept',
                    icon: Icons.check_rounded,
                    color: Colors.green,
                    onPressed: () async {
                      await _acceptFriendRequest(
                          context, requestId, senderId, currentUserId);
                    },
                    isDarkMode: isDarkMode,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    textKey: 'decline',
                    icon: Icons.close_rounded,
                    color: Colors.red,
                    isOutlined: true,
                    onPressed: () async {
                      await _declineFriendRequest(context, requestId);
                    },
                    isDarkMode: isDarkMode,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().scale(duration: 500.ms).fadeIn();
  }

  Widget _buildEnhancedProfileImage(String? profileImageUrl,
      {double size = 50, required bool isDarkMode}) {
    final imageProvider = _getProfileImage(profileImageUrl);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDarkMode
              ? AppColors.primaryColor.withOpacity(0.5)
              : AppColors.primaryColor.withOpacity(0.3),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: size,
        backgroundColor: isDarkMode ? AppColors.darkSurface : Colors.white,
        child: imageProvider != null
            ? CircleAvatar(
          radius: size - 2,
          backgroundColor: isDarkMode ? AppColors.darkCard : Colors.grey
              .shade300,
          backgroundImage: imageProvider,
        )
            : Container(
          width: (size - 2) * 2,
          height: (size - 2) * 2,
          decoration: BoxDecoration(
            gradient: isDarkMode
                ? const LinearGradient(
              colors: [AppColors.darkSurface, AppColors.darkCard],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : const LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person, color: Colors.white, size: size * 0.6),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      if (profileImageUrl.startsWith('http')) {
        return NetworkImage(profileImageUrl);
      }
    }
    return null;
  }

  List<String> _getSkillsList(dynamic skillsData) {
    if (skillsData == null) {
      return [];
    } else if (skillsData is List<String>) {
      return skillsData;
    } else if (skillsData is String) {
      if (skillsData.isNotEmpty) {
        return skillsData.split(',').map((skill) => skill.trim()).toList();
      } else {
        return [];
      }
    } else if (skillsData is List) {
      return skillsData.map((item) => item.toString()).toList().cast<String>();
    } else {
      return [];
    }
  }

  Widget _buildSkillsPreview(BuildContext context, List<String> skills,
      bool isDarkMode) {
    if (skills.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayedSkills = skills.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('skills'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: displayedSkills
              .asMap()
              .entries
              .map((entry) {
            final index = entry.key;
            final skill = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: isDarkMode
                    ? const LinearGradient(
                  colors: [AppColors.darkSurface, AppColors.darkCard],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                skill,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ).animate().scale(duration: 300.ms);
          }).toList(),
        ),
        if (skills.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              AppLocalizations.of(context)!.translate('more_skills').replaceAll(
                  '{count}', (skills.length - 3).toString()),
              style: TextStyle(
                color: isDarkMode
                    ? AppColors.darkText.withOpacity(0.7)
                    : Colors.grey.shade600,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String textKey,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isOutlined = false,
    required bool isDarkMode,
  }) {
    final text = AppLocalizations.of(context)!.translate(textKey);

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
        shadowColor: color.withOpacity(0.4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptFriendRequest(BuildContext context, String requestId,
      String senderId, String currentUserId) async {
    try {
      await FriendRequestRepository().acceptFriendRequest(
        requestId,
        senderId,
        currentUserId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.translate(
              'friend_requests.request_accepted')),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );

      final roomId = await context.read<ChatCubit>().startChat(senderId);
      Navigator.pushNamed(context, '/chat-room', arguments: roomId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.translate(
              'error_accepting')}: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    }
  }

  Future<void> _declineFriendRequest(BuildContext context,
      String requestId) async {
    try {
      await FirebaseFirestore.instance
          .collection('friend_requests')
          .doc(requestId)
          .update({'status': 'rejected'});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.translate('accept')),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.translate(
              'error_declining')}: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final currentUserId = (context
        .read<AuthCubit>()
        .state as AuthAuthenticated).user.id;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.8],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Enhanced App Bar
              Container(
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? LinearGradient(
                    colors: [AppColors.darkSurface, AppColors.darkCard],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                      : LinearGradient(
                    colors: [
                      AppColors.primaryColor.withOpacity(0.9),
                      AppColors.secondaryColor.withOpacity(0.7)
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_rounded,
                            color: isDarkMode ? AppColors.darkText : Colors
                                .white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)!.translate(
                            'friend_requests'),
                        style: TextStyle(
                          color: isDarkMode ? AppColors.darkText : Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 500.ms),
                    ],
                  ),
                ),
              ),

              // Requests List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('friend_requests')
                      .where('receiverId', isEqualTo: currentUserId)
                      .where('status', isEqualTo: 'pending')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildEnhancedLoadingState(context);
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return _buildEnhancedEmptyState(context);
                    }

                    final requests = snapshot.data!.docs;

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        final senderId = request['senderId'];

                        return FutureBuilder<UserModel>(
                          future: FriendRequestRepository().getUserById(
                              senderId),
                          builder: (context, userSnapshot) {
                            if (userSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _buildRequestSkeleton(isDarkMode);
                            }

                            if (!userSnapshot.hasData) {
                              return const SizedBox();
                            }

                            final user = userSnapshot.data!;
                            return _buildEnhancedRequestCard(
                                request, user, context);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestSkeleton(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(radius: 30, backgroundColor: Colors.grey),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    height: 16,
                    child: LinearProgressIndicator(),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    width: 180,
                    height: 14,
                    child: LinearProgressIndicator(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

