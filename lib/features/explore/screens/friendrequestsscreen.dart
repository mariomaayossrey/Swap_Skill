import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/screens/user_detail_screen.dart';
import '../../../core/constants/colors.dart';
import '../../../features/chat/cubit/chat_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/explore_cubit.dart';
import '../repository/friend_request_repository.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/user_model.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';

class FriendRequestsScreen extends StatelessWidget {
  final dynamic user;

  const FriendRequestsScreen({Key? key, this.user}) : super(key: key);

  bool get _isSmallScreen => 1.sw < 400;







  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenSize = _isSmallScreen;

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
                width: screenSize ? 60.w : 80.w,
                height: screenSize ? 60.w : 80.w,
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
                  borderRadius: BorderRadius.circular(screenSize ? 15.r : 20.r),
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
                  size: screenSize ? 30.w : 40.w,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              SizedBox(height: screenSize ? 20.h : 30.h),
              Text(
                AppLocalizations.of(context)!.translate('loading_requests'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: screenSize ? 16.sp : 20.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Tajawal',
                ),
              ),
              SizedBox(height: screenSize ? 10.h : 15.h),
              SizedBox(
                width: screenSize ? 150.w : 200.w,
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(screenSize ? 8.r : 10.r),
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
    final screenSize = _isSmallScreen;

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
          padding: EdgeInsets.all(screenSize ? 16.w : 20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: screenSize ? 100.w : 150.w,
                height: screenSize ? 100.w : 150.w,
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
                  size: screenSize ? 40.w : 60.w,
                ),
              ).animate().scale(duration: 800.ms),
              SizedBox(height: screenSize ? 20.h : 30.h),
              Text(
                AppLocalizations.of(context)!.translate('no_requests'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: screenSize ? 20.sp : 24.sp,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Tajawal',
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenSize ? 10.h : 15.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenSize ? 20.w : 40.w),
                child: Text(
                  AppLocalizations.of(context)!.translate('when_someone_sends'),
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.white70,
                    fontSize: screenSize ? 14.sp : 16.sp,
                    height: 1.5,
                    fontFamily: 'Tajawal',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: screenSize ? 20.h : 30.h),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
                  foregroundColor: isDarkMode ? Colors.white : AppColors.primaryColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenSize ? 24.w : 30.w,
                    vertical: screenSize ? 12.h : 15.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenSize ? 12.r : 15.r),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  AppLocalizations.of(context)!.translate('go_back'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: screenSize ? 14.sp : 16.sp,
                    fontFamily: 'Tajawal',
                  ),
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
    final screenSize = _isSmallScreen;
    final currentUserId = (context.read<AuthCubit>().state as AuthAuthenticated).user.id;
    final requestId = request.id;
    final senderId = request['senderId'];

    ImageProvider? _getCachedImageProvider() {
      try {
        final exploreCubit = context.read<ExploreCubit>();
        return exploreCubit.getCachedImageProvider(user);
      } catch (e) {
        return null;
      }
    }

    ImageProvider? _cachedImageProvider;
    final imageProvider = _getCachedImageProvider();




    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenSize ? 16.w : 20.w,
        vertical: screenSize ? 6.h : 8.h,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(screenSize ? 20.r : 25.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenSize ? 16.w : 20.w),
        child: Column(
          children: [
            // User Info Section
            Row(
              children: [
                _buildEnhancedProfileImage(
                  user.profileImageBase64,
                  size: screenSize ? 48.w : 60.w,
                  isDarkMode: isDarkMode,
                ),
                SizedBox(width: screenSize ? 12.w : 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.username!,
                        style: TextStyle(
                          color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                          fontSize: screenSize ? 16.sp : 18.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                        ),
                      ).animate().slideX(begin: 0.5, duration: 300.ms).fadeIn(),
                      SizedBox(height: screenSize ? 4.h : 6.h),
                      Text(
                        AppLocalizations.of(context)!.translate('wants_to_connect'),
                        style: TextStyle(
                          color: isDarkMode
                              ? AppColors.darkText.withOpacity(0.7)
                              : Colors.grey.shade600,
                          fontSize: screenSize ? 12.sp : 14.sp,
                          fontFamily: 'Tajawal',
                        ),
                      ).animate().slideX(begin: 0.5, duration: 400.ms).fadeIn(),
                      SizedBox(height: screenSize ? 6.h : 8.h),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserDetailScreen(user: user),
                            ),
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.translate('tap_to_view_profile'),
                          style: TextStyle(
                            color: isDarkMode
                                ? AppColors.primaryColor.withOpacity(0.5)
                                : AppColors.primaryColor.withOpacity(0.7),
                            fontSize: screenSize ? 10.sp : 12.sp,
                            fontStyle: FontStyle.italic,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenSize ? 16.h : 20.h),

            // Skills Preview (if available)
            _buildSkillsPreview(
              context,
              _getSkillsList(user.skillsList),
              isDarkMode,
              screenSize,
            ),

            SizedBox(height: screenSize ? 16.h : 20.h),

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
                        context,
                        requestId,
                        senderId,
                        currentUserId,
                      );
                    },
                    isDarkMode: isDarkMode,
                    screenSize: screenSize,
                  ),
                ),
                SizedBox(width: screenSize ? 8.w : 12.w),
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
                    screenSize: screenSize,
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
      {required double size, required bool isDarkMode, ImageProvider? imageProvider,}) {
    final imageProvider = _getProfileImage(profileImageUrl);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDarkMode
              ? AppColors.primaryColor.withOpacity(0.5)
              : AppColors.primaryColor.withOpacity(0.3),
          width: 3.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10.w,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: size,
        backgroundColor: isDarkMode ? AppColors.darkSurface : Colors.white,
        child: imageProvider != null
            ? CircleAvatar(
          radius: size - 2.w,
          backgroundColor: isDarkMode ? AppColors.darkCard : Colors.grey.shade300,
          backgroundImage: imageProvider,
        )
            : Container(
          width: (size - 2.w) * 2,
          height: (size - 2.w) * 2,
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
          child: Icon(
            Icons.person,
            color: Colors.white,
            size: size * 0.6,
          ),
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

  Widget _buildSkillsPreview(
      BuildContext context,
      List<String> skills,
      bool isDarkMode,
      bool screenSize,
      ) {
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
            fontSize: screenSize ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ),
        SizedBox(height: screenSize ? 6.h : 8.h),
        Wrap(
          spacing: screenSize ? 6.w : 8.w,
          runSpacing: screenSize ? 6.h : 8.h,
          children: displayedSkills
              .asMap()
              .entries
              .map((entry) {
            final skill = entry.value;
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenSize ? 10.w : 12.w,
                vertical: screenSize ? 4.h : 6.h,
              ),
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
                borderRadius: BorderRadius.circular(screenSize ? 12.r : 15.r),
              ),
              child: Text(
                skill,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenSize ? 10.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Tajawal',
                ),
              ),
            ).animate().scale(duration: 300.ms);
          })
              .toList(),
        ),
        if (skills.length > 3)
          Padding(
            padding: EdgeInsets.only(top: screenSize ? 6.h : 8.h),
            child: Text(
              AppLocalizations.of(context)!
                  .translate('more_skills')
                  .replaceAll('{count}', (skills.length - 3).toString()),
              style: TextStyle(
                color: isDarkMode
                    ? AppColors.darkText.withOpacity(0.7)
                    : Colors.grey.shade600,
                fontSize: screenSize ? 10.sp : 12.sp,
                fontStyle: FontStyle.italic,
                fontFamily: 'Tajawal',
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
    required bool screenSize,
  }) {
    final text = AppLocalizations.of(context)!.translate(textKey);

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 2.w),
          padding: EdgeInsets.symmetric(vertical: screenSize ? 10.h : 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenSize ? 12.r : 15.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: screenSize ? 18.w : 20.w),
            SizedBox(width: screenSize ? 6.w : 8.w),
            Text(
              text,
              style: TextStyle(
                fontSize: screenSize ? 12.sp : 14.sp,
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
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
        padding: EdgeInsets.symmetric(vertical: screenSize ? 10.h : 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenSize ? 12.r : 15.r),
        ),
        elevation: 5,
        shadowColor: color.withOpacity(0.4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: screenSize ? 18.w : 20.w),
          SizedBox(width: screenSize ? 6.w : 8.w),
          Text(
            text,
            style: TextStyle(
              fontSize: screenSize ? 12.sp : 14.sp,
              fontWeight: FontWeight.w600,
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptFriendRequest(
      BuildContext context,
      String requestId,
      String senderId,
      String currentUserId,
      ) async {
    try {
      await FriendRequestRepository().acceptFriendRequest(
        requestId,
        senderId,
        currentUserId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.translate('friend_requests.request_accepted')),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
        ),
      );

      final roomId = await context.read<ChatCubit>().startChat(senderId);
      Navigator.pushNamed(context, '/chat-room', arguments: roomId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.translate('error_accepting')}: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
        ),
      );
    }
  }

  Future<void> _declineFriendRequest(BuildContext context, String requestId) async {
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
            borderRadius: BorderRadius.circular(15.r),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.translate('error_declining')}: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenSize = _isSmallScreen;
    final currentUserId = (context.read<AuthCubit>().state as AuthAuthenticated).user.id;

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
                  padding: EdgeInsets.symmetric(
                    horizontal: screenSize ? 16.w : 20.w,
                    vertical: screenSize ? 12.h : 16.h,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: isDarkMode ? AppColors.darkText : Colors.white,
                          size: screenSize ? 24.w : 28.w,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: screenSize ? 6.w : 8.w),
                      Text(
                        AppLocalizations.of(context)!.translate('friend_requests'),
                        style: TextStyle(
                          color: isDarkMode ? AppColors.darkText : Colors.white,
                          fontSize: screenSize ? 20.sp : 24.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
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
                      padding: EdgeInsets.symmetric(vertical: screenSize ? 16.h : 20.h),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        final senderId = request['senderId'];

                        return FutureBuilder<UserModel>(
                          future: FriendRequestRepository().getUserById(senderId),
                          builder: (context, userSnapshot) {
                            if (userSnapshot.connectionState == ConnectionState.waiting) {
                              return _buildRequestSkeleton(isDarkMode, screenSize);
                            }

                            if (!userSnapshot.hasData) {
                              return const SizedBox();
                            }

                            final user = userSnapshot.data!;
                            return _buildEnhancedRequestCard(request, user, context);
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

  Widget _buildRequestSkeleton(bool isDarkMode, bool screenSize) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenSize ? 16.w : 20.w,
        vertical: screenSize ? 6.h : 8.h,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(screenSize ? 20.r : 25.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenSize ? 16.w : 20.w),
        child: Row(
          children: [
            CircleAvatar(
              radius: screenSize ? 24.w : 30.w,
              backgroundColor: Colors.grey,
            ),
            SizedBox(width: screenSize ? 12.w : 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: screenSize ? 100.w : 120.w,
                    height: screenSize ? 12.h : 16.h,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
                    ),
                  ),
                  SizedBox(height: screenSize ? 6.h : 8.h),
                  SizedBox(
                    width: screenSize ? 140.w : 180.w,
                    height: screenSize ? 10.h : 14.h,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
                    ),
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