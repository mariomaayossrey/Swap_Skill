import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/screens/user_detail_screen.dart';
import '../../../core/constants/colors.dart';
import '../../auth/cubit/auth_state.dart';
import '../../chat/presentation/cubit/chat_cubit.dart';
import '../repository/friend_request_repository.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/user_model.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';

class FriendRequestsScreen extends StatelessWidget {
  final dynamic user;

  const FriendRequestsScreen({Key? key, this.user}) : super(key: key);

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Widget _buildEnhancedProfileImage({
    required BuildContext context,
    required dynamic user,
    double? size,
    bool hasGlow = true,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final imageProvider = _getProfileImage(user);

    final radius = size ?? 60.w;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.95),
            Colors.white.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.95),
          width: 3.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 15.w,
            spreadRadius: 1.w,
            offset: const Offset(0, 6),
          ),
          if (hasGlow)
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 20.w,
              spreadRadius: 2.w,
            ),
        ],
      ),
      child: Stack(
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: Colors.white,
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? Icon(
              Icons.person_rounded,
              size: radius * 0.7,
              color: Colors.grey.shade400,
            )
                : null,
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.0,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.08),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
              : LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.95),
              AppColors.secondaryColor.withOpacity(0.85),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110.w,
                  height: 110.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDarkMode
                          ? [
                        AppColors.darkCard.withOpacity(0.85),
                        AppColors.darkSurface.withOpacity(0.65),
                      ]
                          : [
                        Colors.white.withOpacity(0.95),
                        Colors.white.withOpacity(0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28.r),
                    boxShadow: [
                      BoxShadow(
                        color: (isDarkMode
                            ? Colors.white.withOpacity(0.15)
                            : AppColors.primaryColor.withOpacity(0.25))
                            .withOpacity(0.4),
                        blurRadius: 25,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    color: isDarkMode ? Colors.white : AppColors.primaryColor,
                    size: 52.w,
                  ),
                )
                    .animate(
                  onPlay: (controller) =>
                      controller.repeat(reverse: true),
                )
                    .scale(
                  duration: 2000.ms,
                  curve: Curves.elasticOut,
                )
                    .shimmer(
                  delay: 600.ms,
                  duration: 2500.ms,
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.15)
                      : AppColors.primaryColor.withOpacity(0.25),
                ),
                SizedBox(height: 36.h),
                Text(
                  AppLocalizations.of(context)!.translate('loading_requests'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal',
                    letterSpacing: 0.6,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms)
                    .slideY(begin: 0.3, end: 0),
                SizedBox(height: 20.h),
                SizedBox(
                  width: 240.w,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: LinearProgressIndicator(
                      minHeight: 12.h,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withOpacity(0.9),
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 500.ms)
                    .scale(),
              ]
                  .animate(interval: 150.ms)
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.15, end: 0),
            ),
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
        gradient: LinearGradient(
          colors: isDarkMode
              ? [
            AppColors.darkBackground.withOpacity(0.95),
            AppColors.darkSurface.withOpacity(0.85),
          ]
              : [
            AppColors.primaryColor.withOpacity(0.95),
            AppColors.secondaryColor.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 170.w,
                height: 170.w,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.8,
                    colors: [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 2.5,
                  ),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white.withOpacity(0.95),
                  size: 75.w,
                ),
              )
                  .animate()
                  .scale(
                duration: 1000.ms,
                curve: Curves.elasticOut,
              )
                  .shimmer(
                delay: 700.ms,
                duration: 2500.ms,
                color: Colors.white.withOpacity(0.25),
              ),
              SizedBox(height: 36.h),
              Text(
                AppLocalizations.of(context)!.translate('no_requests'),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Tajawal',
                  letterSpacing: 0.8,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 300.ms)
                  .slideY(begin: 0.3, end: 0),
              SizedBox(height: 50.h),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryColor,
                    padding: EdgeInsets.symmetric(
                      horizontal: 48.w,
                      vertical: 20.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 24.w),
                      SizedBox(width: 14.w),
                      Text(
                        AppLocalizations.of(context)!.translate('go_back'),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17.sp,
                          fontFamily: 'Tajawal',
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 700.ms)
                  .scale(),
            ]
                .animate(interval: 150.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.15, end: 0),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedRequestCard(DocumentSnapshot request, UserModel user,
      BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final currentUserId = (context.read<AuthCubit>().state as AuthAuthenticated).user.id;
    final requestId = request.id;
    final senderId = request['senderId'];
    bool isCardHovered = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => isCardHovered = true),
          onExit: (_) => setState(() => isCardHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            margin: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 12.h,
            ),
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isCardHovered ? 0.25 : 0.15),
                  blurRadius: isCardHovered ? 35 : 25,
                  offset: Offset(0, isCardHovered ? 12 : 8),
                ),
                if (isCardHovered)
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 1,
                  ),
              ],
              border: Border.all(
                color: isCardHovered
                    ? AppColors.primaryColor.withOpacity(0.3)
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28.r),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  splashColor: AppColors.primaryColor.withOpacity(0.15),
                  highlightColor: AppColors.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(28.r),
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => UserDetailScreen(user: user),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.15),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeInOutCubic,
                            )),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.all(28.w),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _buildEnhancedProfileImage(
                              context: context,
                              user: user,
                              size: 65.w,
                              hasGlow: isCardHovered,
                            ),
                            SizedBox(width: 22.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          user.username!,
                                          style: TextStyle(
                                            color: isDarkMode
                                                ? AppColors.darkText
                                                : AppColors.darkBlue,
                                            fontSize: 22.sp,
                                            fontWeight: FontWeight.w900,
                                            fontFamily: 'Tajawal',
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                      if (isCardHovered)
                                        Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 16.w,
                                          color: AppColors.primaryColor
                                              .withOpacity(0.7),
                                        ),
                                    ],
                                  ).animate().slideX(begin: 0.4, duration: 500.ms).fadeIn(),
                                  SizedBox(height: 10.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: AppColors.primaryColor
                                            .withOpacity(0.2),
                                      ),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .translate('wants_to_connect'),
                                      style: TextStyle(
                                        color: isDarkMode
                                            ? AppColors.darkText
                                            .withOpacity(0.8)
                                            : AppColors.primaryColor
                                            .withOpacity(0.9),
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Tajawal',
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 14.h),
                                  Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(6.w),
                                        decoration: BoxDecoration(
                                          color: isDarkMode
                                              ? AppColors.darkSurface
                                              : Colors.grey.shade100,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.access_time_filled_rounded,
                                          size: 14.w,
                                          color: isDarkMode
                                              ? AppColors.darkText
                                              .withOpacity(0.6)
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Text(
                                          _formatRequestTime(request['createdAt']),
                                          style: TextStyle(
                                            color: isDarkMode
                                                ? AppColors.darkText
                                                .withOpacity(0.7)
                                                : Colors.grey.shade700,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: 'Tajawal',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 28.h),

                        // Skills Preview
                        _buildEnhancedSkillsPreview(
                          context,
                          _getSkillsList(user.skillsList),
                          isDarkMode,
                        ),

                        SizedBox(height: 28.h),

                        // Action Buttons
                        Column(
                          children: [
                            // Accept/Decline Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: _buildPremiumActionButton(
                                    context: context,
                                    textKey: 'accept',
                                    icon: Icons.check_rounded,
                                    backgroundColor: Colors.green,
                                    textColor: Colors.white,
                                    onPressed: () async {
                                      await _acceptFriendRequest(
                                        context,
                                        requestId,
                                        senderId,
                                        currentUserId,
                                      );
                                    },
                                    isDarkMode: isDarkMode,
                                    isHovered: isCardHovered,
                                  ),
                                ),
                                SizedBox(width: 18.w),
                                Expanded(
                                  child: _buildPremiumActionButton(
                                    context: context,
                                    textKey: 'decline',
                                    icon: Icons.close_rounded,
                                    backgroundColor: Colors.transparent,
                                    textColor: Colors.red,
                                    isOutlined: true,
                                    onPressed: () async {
                                      await _declineFriendRequest(
                                          context, requestId);
                                    },
                                    isDarkMode: isDarkMode,
                                    isHovered: isCardHovered,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            // View Profile Button
                            _buildPremiumActionButton(
                              context: context,
                              textKey: 'view_profile',
                              icon: Icons.person_outline_rounded,
                              backgroundColor: isDarkMode
                                  ? AppColors.darkSurface
                                  : Colors.grey.shade100,
                              textColor: isDarkMode
                                  ? AppColors.darkText
                                  : AppColors.darkBlue,
                              isOutlined: false,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        UserDetailScreen(user: user),
                                    transitionsBuilder: (context, animation,
                                        secondaryAnimation, child) {
                                      return SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.15),
                                          end: Offset.zero,
                                        ).animate(CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeInOutCubic,
                                        )),
                                        child: FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                              isDarkMode: isDarkMode,
                              isHovered: isCardHovered,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
            .animate()
            .scale(
          duration: 700.ms,
          curve: Curves.elasticOut,
        )
            .fadeIn(duration: 600.ms);
      },
    );
  }

  String _formatRequestTime(dynamic timestamp) {
    if (timestamp == null) return 'Recently';

    DateTime time;
    if (timestamp is Timestamp) {
      time = timestamp.toDate();
    } else if (timestamp is DateTime) {
      time = timestamp;
    } else {
      return 'Recently';
    }

    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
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

  Widget _buildEnhancedSkillsPreview(
      BuildContext context,
      List<String> skills,
      bool isDarkMode,
      ) {
    if (skills.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayedSkills = skills.take(4).toList();

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? AppColors.darkSurface.withOpacity(0.5)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isDarkMode
              ? AppColors.darkSurface
              : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.secondaryColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.work_outline_rounded,
                    size: 18.w,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.translate('skills'),
                    style: TextStyle(
                      color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Tajawal',
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                if (skills.length > 4)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '+${skills.length - 4}',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: displayedSkills.asMap().entries.map((entry) {
                final index = entry.key;
                final skill = entry.value;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryColor,
                        AppColors.secondaryColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    skill.length > 16 ? '${skill.substring(0, 16)}...' : skill,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Tajawal',
                      letterSpacing: 0.2,
                    ),
                  ),
                ).animate().scale(
                  delay: (index * 120).ms,
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumActionButton({
    required BuildContext context,
    required String textKey,
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onPressed,
    bool isOutlined = false,
    required bool isDarkMode,
    required bool isHovered,
  }) {
    final text = AppLocalizations.of(context)!.translate(textKey);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: isHovered && !isOutlined && backgroundColor != Colors.transparent
            ? [
          BoxShadow(
            color: backgroundColor.withOpacity(0.5),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ]
            : [],
      ),
      child: isOutlined
          ? OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: BorderSide(
            color: textColor,
            width: isHovered ? 2.5.w : 2.w,
          ),
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          backgroundColor: isHovered
              ? textColor.withOpacity(0.05)
              : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24.w),
            SizedBox(width: 12.w),
            Text(
              text,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                fontFamily: 'Tajawal',
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      )
          : ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24.w),
            SizedBox(width: 12.w),
            Text(
              text,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                fontFamily: 'Tajawal',
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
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
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.9),
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  strokeWidth: 4,
                ),
                SizedBox(height: 24.h),
                Text(
                  AppLocalizations.of(context)!.translate('accepting_request'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await FriendRequestRepository().acceptFriendRequest(
        requestId,
        senderId,
        currentUserId,
      );

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!
                      .translate('friend_requests.request_accepted'),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          duration: const Duration(seconds: 3),
          margin: EdgeInsets.all(24.w),
          elevation: 10,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 1800));

      final roomId = await context.read<ChatCubit>().startChat(senderId);
      if (context.mounted) {
        Navigator.pushNamed(context, '/chat-room', arguments: roomId);
      }
    } catch (e) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 20.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  '${AppLocalizations.of(context)!.translate('error_accepting')}: $e',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          duration: const Duration(seconds: 4),
          margin: EdgeInsets.all(24.w),
          elevation: 10,
        ),
      );
    }
  }

  Future<void> _declineFriendRequest(BuildContext context, String requestId) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: Provider.of<AppThemeProvider>(context).isDarkMode
                  ? AppColors.darkCard
                  : Colors.white,
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.red.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                    size: 40.w,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  AppLocalizations.of(context)!.translate('decline_request'),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: Provider.of<AppThemeProvider>(context).isDarkMode
                        ? AppColors.darkText
                        : AppColors.darkBlue,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  AppLocalizations.of(context)!.translate('confirm_decline'),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 16.sp,
                    color: Provider.of<AppThemeProvider>(context).isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32.h),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          backgroundColor: Colors.grey.shade100,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.translate('cancel'),
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          elevation: 5,
                          shadowColor: Colors.red.withOpacity(0.4),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.translate('decline'),
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      if (confirmed != true) return;

      await FirebaseFirestore.instance
          .collection('friend_requests')
          .doc(requestId)
          .update({'status': 'rejected'});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.orange,
                  size: 20.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.translate('request_declined'),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          duration: const Duration(seconds: 3),
          margin: EdgeInsets.all(24.w),
          elevation: 10,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 20.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  '${AppLocalizations.of(context)!.translate('error_declining')}: $e',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          duration: const Duration(seconds: 4),
          margin: EdgeInsets.all(24.w),
          elevation: 10,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final currentUserId = (context.read<AuthCubit>().state as AuthAuthenticated).user.id;

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [
              AppColors.darkSurface.withOpacity(0.9),
              AppColors.darkBackground,
            ]
                : [
              AppColors.primaryColor.withOpacity(0.9),
              AppColors.secondaryColor.withOpacity(0.7),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.4],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Premium App Bar
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDarkMode
                        ? [
                      AppColors.darkSurface.withOpacity(0.98),
                      AppColors.darkCard.withOpacity(0.85),
                    ]
                        : [
                      AppColors.primaryColor.withOpacity(0.98),
                      AppColors.secondaryColor.withOpacity(0.85),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDarkMode
                          ? AppColors.darkSurface
                          : AppColors.primaryColor)
                          .withOpacity(0.4),
                      blurRadius: 25,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 20.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(22.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Colors.white,
                            size: 26.w,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )
                          .animate()
                          .scale(
                        duration: 400.ms,
                        curve: Curves.elasticOut,
                      )
                          .fadeIn(duration: 400.ms),
                      SizedBox(width: 20.w),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.translate('friend_requests'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Tajawal',
                            letterSpacing: 0.8,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3, end: 0),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('friend_requests')
                            .where('receiverId', isEqualTo: currentUserId)
                            .where('status', isEqualTo: 'pending')
                            .snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          if (count == 0) return SizedBox();
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.red,
                                  Colors.red.shade700,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.5),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              count > 99 ? '99+' : count.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Enhanced Requests List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('friend_requests')
                      .where('receiverId', isEqualTo: currentUserId)
                      .where('status', isEqualTo: 'pending')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildEnhancedLoadingState(context);
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return _buildEnhancedEmptyState(context);
                    }

                    final requests = snapshot.data!.docs;

                    return RefreshIndicator(
                      onRefresh: () async {
                        // Force refresh
                      },
                      backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
                      color: AppColors.primaryColor,
                      displacement: 50.h,
                      strokeWidth: 3,
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(vertical: 24.h),
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final request = requests[index];
                          final senderId = request['senderId'];

                          return FutureBuilder<UserModel>(
                            future: FriendRequestRepository().getUserById(senderId),
                            builder: (context, userSnapshot) {
                              if (userSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return _buildPremiumRequestSkeleton(isDarkMode);
                              }

                              if (!userSnapshot.hasData) {
                                return const SizedBox();
                              }

                              final user = userSnapshot.data!;
                              return _buildEnhancedRequestCard(request, user, context)
                                  .animate()
                                  .fadeIn(
                                delay: (index * 150).ms,
                                duration: 500.ms,
                              )
                                  .slideY(
                                begin: 0.15,
                                end: 0,
                                duration: 500.ms,
                              );
                            },
                          );
                        },
                      ),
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

  Widget _buildPremiumRequestSkeleton(bool isDarkMode) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Row(
          children: [
            Container(
              width: 65.w,
              height: 65.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [
                    AppColors.darkSurface,
                    AppColors.darkCard,
                  ]
                      : [
                    Colors.grey.shade300,
                    Colors.grey.shade200,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            SizedBox(width: 22.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 140.w,
                    height: 22.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDarkMode
                            ? [
                          AppColors.darkSurface,
                          AppColors.darkCard,
                        ]
                            : [
                          Colors.grey.shade300,
                          Colors.grey.shade200,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: 100.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDarkMode
                            ? [
                          AppColors.darkSurface.withOpacity(0.8),
                          AppColors.darkCard.withOpacity(0.8),
                        ]
                            : [
                          Colors.grey.shade300,
                          Colors.grey.shade200,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    width: 160.w,
                    height: 14.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDarkMode
                            ? [
                          AppColors.darkSurface.withOpacity(0.6),
                          AppColors.darkCard.withOpacity(0.6),
                        ]
                            : [
                          Colors.grey.shade300.withOpacity(0.8),
                          Colors.grey.shade200.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate(
      onPlay: (controller) => controller.repeat(reverse: true),
    )
        .shimmer(
      duration: 1800.ms,
      color: isDarkMode
          ? Colors.white.withOpacity(0.08)
          : Colors.grey.shade300,
    );
  }
}