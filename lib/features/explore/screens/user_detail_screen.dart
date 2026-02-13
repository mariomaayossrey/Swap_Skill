import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';

import '../../../core/entities/UserEntity.dart';



class UserDetailScreen extends StatefulWidget {
  final dynamic user;

  const UserDetailScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<Map<String, bool>> _connectionStatusFuture;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _isHovered = false;

  // Caching fields for profile image to prevent re-creating MemoryImage on every rebuild
  ImageProvider? _cachedProfileImage;
  String? _cachedProfileBase64;

  @override
  void initState() {
    super.initState();
    _connectionStatusFuture = _loadConnectionStatus();
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });

    // Cache profile image initially
    _cacheProfileImageFrom(widget.user?.profileImageBase64 as String?);
  }

  @override
  void didUpdateWidget(covariant UserDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the profile image base64 changed, refresh the cache
    final oldBase64 = oldWidget.user?.profileImageBase64 as String?;
    final newBase64 = widget.user?.profileImageBase64 as String?;
    if (oldBase64 != newBase64) {
      _cacheProfileImageFrom(newBase64);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(() {});
    _scrollController.dispose();
    super.dispose();
  }

  Future<Map<String, bool>> _loadConnectionStatus() async {
    final exploreCubit = context.read<ExploreCubit>();
    final isConnected = await exploreCubit.isConnected(widget.user.id);
    final isPending = await exploreCubit.isRequestPending(widget.user.id);

    return {
      'isConnected': isConnected,
      'isPending': isPending,
    };
  }

  void _updateConnectionStatusAfterRequest() {
    setState(() {
      _connectionStatusFuture = Future.value({
        'isConnected': false,
        'isPending': true,
      });
    });
  }

  /// Decode and cache the base64 image once. Keeps the same ImageProvider across rebuilds.
  void _cacheProfileImageFrom(String? base64Str) {
    if (base64Str != null && base64Str.isNotEmpty) {
      try {
        final bytes = base64Decode(base64Str);
        _cachedProfileImage = MemoryImage(bytes);
        _cachedProfileBase64 = base64Str;
        // Precache so the image is decoded and ready; prevents frame drops/flicker
        if (mounted && _cachedProfileImage != null) {
          precacheImage(_cachedProfileImage!, context);
        }
      } catch (e) {
        _cachedProfileImage = null;
        _cachedProfileBase64 = null;
      }
    } else {
      _cachedProfileImage = null;
      _cachedProfileBase64 = null;
    }
  }

  void _showFullScreenImage(BuildContext context, UserEntity user) {
    final imageProvider = _getProfileImage(user);
    if (imageProvider == null) return;

    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85), // شفافية مع لون أسود
      barrierDismissible: true,
      barrierLabel: 'صورة البروفايل',
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur للخلفية
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: Stack(
                children: [
                  // ========== الصورة مع الزووم ==========
                  Center(
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                        maxHeight: MediaQuery.of(context).size.height * 0.95,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: PhotoView(
                          imageProvider: imageProvider,
                          minScale: PhotoViewComputedScale.contained * 0.8,
                          maxScale: PhotoViewComputedScale.covered * 4,
                          initialScale: PhotoViewComputedScale.contained,
                          backgroundDecoration: BoxDecoration(
                            color: Colors.transparent,
                          ),
                          loadingBuilder: (context, event) => Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ========== زر الإغلاق ==========
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10.h,
                    right: 10.w,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.w,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedProfileImage({double? size}) {
    // themeProvider not needed here
    // Use cached image provider to avoid re-creating MemoryImage on each build
    final imageProvider = _getProfileImage(widget.user);

    final radius = size ?? 100.w;
    final parallaxOffset = _scrollOffset * 0.3;

    return Transform.translate(
      offset: Offset(0, parallaxOffset),
      child: RepaintBoundary(
        child: GestureDetector(
          onTap: imageProvider != null
              ? () => _showFullScreenImage(context, widget.user)
              : null,
          child: Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: Colors.white.withOpacity(0.9), width: 3.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 20.w,
                  spreadRadius: 1.w,
                  offset: const Offset(0, 8),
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
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage(dynamic user) {
    // If cached value matches current user's base64, return it
    final currentBase64 = user?.profileImageBase64 as String?;
    if (_cachedProfileBase64 != null && _cachedProfileBase64 == currentBase64) {
      return _cachedProfileImage;
    }

    // Otherwise, attempt to cache & return
    _cacheProfileImageFrom(currentBase64);
    return _cachedProfileImage;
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

  Widget _buildEnhancedSkillsSection(String title, List<String> skills, IconData icon, {Map<String, double>? skillScores}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    if (skills.isEmpty) {
      return const SizedBox.shrink();
    }

    // Calculate statistics if skill scores are available
    int passedSkillsCount = 0;
    if (skillScores != null && title.contains('skills_i_have')) {
      passedSkillsCount = skillScores.values.where((score) => score >= 50).length;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryColor,
                    size: 22.w,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Tajawal',
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      if (skillScores != null && title.contains('skills_i_have'))
                        _buildScoreSummary(skillScores, context)
                      else
                        Text(
                          '${skills.length} ${AppLocalizations.of(context)!.translate('skills')}',
                          style: TextStyle(
                            color: isDarkMode
                                ? AppColors.darkText.withOpacity(0.6)
                                : Colors.grey.shade600,
                            fontSize: 14.sp,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ).animate().slideX(begin: 0.3, duration: 400.ms).fadeIn(),
            SizedBox(height: 20.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: skills.asMap().entries.map((entry) {
                final index = entry.key;
                final skill = entry.value;
                final skillScore = skillScores?[skill];
                final hasScore = skillScore != null;
                final passedQuiz = hasScore && skillScore >= 50.0;

                // Determine color based on score
                Color scoreColor = AppColors.primaryColor;
                if (hasScore) {
                  if (skillScore >= 80) {
                    scoreColor = Colors.green;
                  } else if (skillScore >= 50) {
                    scoreColor = Colors.orange;
                  } else {
                    scoreColor = Colors.red;
                  }
                }

                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: passedQuiz
                          ? [Colors.green, Colors.green.shade600]
                          : [AppColors.primaryColor, AppColors.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: (passedQuiz ? Colors.green : AppColors.primaryColor).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: passedQuiz ? Colors.green : Colors.transparent,
                      width: passedQuiz ? 2 : 0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Skill icon
                      Icon(
                        passedQuiz
                            ? Icons.check_circle
                            : hasScore
                            ? Icons.error_outline
                            : Icons.circle,
                        size: 16.w,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8.w),

                      // Skill text
                      Text(
                        skill,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Tajawal',
                        ),
                      ),

                      // Score badge if available
                      if (hasScore) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '${skillScore.toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10.sp,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ).animate().scale(
                  delay: (index * 80).ms,
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

// Helper function to build score summary (similar to profile screen)
  Widget _buildScoreSummary(Map<String, double> scores, BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    final totalSkills = scores.length;
    final passedSkills = scores.values.where((score) => score >= 50).length;
    final averageScore = scores.values.reduce((a, b) => a + b) / totalSkills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$totalSkills ${AppLocalizations.of(context)!.translate('skills')}',
          style: TextStyle(
            color: isDarkMode ? Colors.white.withOpacity(0.6) : Colors.grey.shade600,
            fontSize: 14.sp,
            fontFamily: 'Tajawal',
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          '${passedSkills} passed | ${averageScore.toStringAsFixed(1)}% average',
          style: TextStyle(
            color: isDarkMode ? Colors.white.withOpacity(0.6) : Colors.grey.shade600,
            fontSize: 12.sp,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  Widget _buildBioSection() {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final bio = widget.user?.bio?.toString() ?? '';

    if (bio.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.15 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.description_rounded,
                    color: Colors.deepPurple,
                    size: 22.w,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.translate('bio'),
                    style: TextStyle(
                      color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Tajawal',
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ).animate().slideX(begin: 0.3, duration: 400.ms).fadeIn(),
            SizedBox(height: 16.h),
            Text(
              bio,
              style: TextStyle(
                color: isDarkMode
                    ? AppColors.darkText.withOpacity(0.8)
                    : Colors.grey.shade700,
                fontSize: 16.sp,
                fontFamily: 'Tajawal',
                height: 1.6,
                letterSpacing: 0.2,
              ),
            ).animate().slideX(begin: 0.2, duration: 500.ms).fadeIn(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Provider.of<AppThemeProvider>(context).isDarkMode
            ? AppColors.darkCard
            : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: FutureBuilder<Map<String, bool>>(
          future: _connectionStatusFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildEnhancedLoadingButton();
            }

            if (snapshot.hasError) {
              return _buildEnhancedStatusButton(
                context,
                AppLocalizations.of(context)!.translate('error'),
                Colors.red,
                Icons.error_outline_rounded,
              );
            }

            final data = snapshot.data!;
            final isConnected = data['isConnected']!;
            final isPending = data['isPending']!;

            if (isConnected) {
              return _buildEnhancedStatusButton(
                context,
                AppLocalizations.of(context)!.translate('friends'),
                Colors.green,
                Icons.check_circle_rounded,
              );
            }

            if (isPending) {
              return Column(
                children: [
                  _buildEnhancedStatusButton(
                    context,
                    AppLocalizations.of(context)!.translate('pending'),
                    Colors.orange,
                    Icons.pending_rounded,
                  ),
                  SizedBox(height: 16.h),
                  MouseRegion(
                    onEnter: (_) => setState(() => _isHovered = true),
                    onExit: (_) => setState(() => _isHovered = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      transform: Matrix4.identity()
                        ..scale(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(_isHovered ? 0.3 : 0.2),
                            blurRadius: _isHovered ? 15 : 10,
                            offset: Offset(0, _isHovered ? 8 : 4),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            try {
                              final cubit = context.read<ExploreCubit>();
                              await cubit.cancelFriendRequest(widget.user.id);

                              setState(() {
                                _connectionStatusFuture = Future.value({
                                  'isConnected': false,
                                  'isPending': false,
                                });
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.white, size: 20.w),
                                      SizedBox(width: 12.w),
                                      Text(
                                        'Request cancelled successfully',
                                        style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.primaryColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                ),
                              );
                            } catch (e) {
                              debugPrint('Failed to cancel friend request: $e');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.error_outline, color: Colors.white, size: 20.w),
                                      SizedBox(width: 12.w),
                                      Text(
                                        'Failed to cancel request',
                                        style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.red, width: 2.w),
                            foregroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 16.h,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.close_rounded, size: 20.w),
                              SizedBox(width: 12.w),
                              Text(
                                AppLocalizations.of(context)!.translate('cancel_request'),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return MouseRegion(
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                transform: Matrix4.identity()
                  ..scale(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(_isHovered ? 0.4 : 0.3),
                      blurRadius: _isHovered ? 20 : 15,
                      offset: Offset(0, _isHovered ? 10 : 6),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await context.read<ExploreCubit>().sendFriendRequest(widget.user.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white, size: 20.w),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      AppLocalizations.of(context)!.translate('friend_request_sent'),
                                      style: TextStyle(
                                        fontFamily: 'Tajawal',
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: AppColors.primaryColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              duration: const Duration(seconds: 2),
                              margin: EdgeInsets.all(20.w),
                            ),
                          );
                        }
                      } catch (e) {
                        print('Error sending friend request: $e');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.error_outline, color: Colors.white, size: 20.w),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      e.toString().replaceAll('Exception: ', ''),
                                      style: TextStyle(
                                        fontFamily: 'Tajawal',
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              duration: const Duration(seconds: 3),
                              margin: EdgeInsets.all(20.w),
                            ),
                          );
                        }
                      }

                      _updateConnectionStatusAfterRequest();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 32.w,
                        vertical: 18.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded, size: 22.w),
                        SizedBox(width: 12.w),
                        Text(
                          AppLocalizations.of(context)!.translate('connect'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEnhancedLoadingButton() {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkSurface : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Center(
        child: SizedBox(
          width: 28.w,
          height: 28.w,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatusButton(
      BuildContext context,
      String text,
      Color color,
      IconData icon,
      ) {
    // No theme provider needed here

    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22.w),
            SizedBox(width: 12.w),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final skillsList = _getSkillsList(widget.user.skillsList);
    final wantToLearnList = _getSkillsList(widget.user.skillsWantToLearn);

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Enhanced App Bar with Parallax
          SliverAppBar(
            automaticallyImplyLeading: false,
            expandedHeight: 320.h,
            floating: false,
            pinned: true,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDarkMode
                        ? [
                      AppColors.darkSurface,
                      AppColors.darkCard,
                    ]
                        : [
                      AppColors.primaryColor,
                      AppColors.secondaryColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    // Background Overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              isDarkMode
                                  ? AppColors.darkBackground.withOpacity(0.8)
                                  : Colors.white.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Profile Image
                    Center(
                      child: _buildEnhancedProfileImage(size: 100.w),
                    ),
                    // Back Button Overlay
                    Positioned(
                      top: 50.h,
                      left: 20.w,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Colors.white,
                            size: 24.w,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )
                          .animate()
                          .scale(duration: 300.ms, curve: Curves.elasticOut)
                          .fadeIn(duration: 300.ms),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Card
                  Container(
                    decoration: BoxDecoration(
                      color: isDarkMode ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.1),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        children: [
                          Text(
                            widget.user.name!,
                            style: TextStyle(
                              color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Tajawal',
                              letterSpacing: 0.5,
                            ),
                          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.email_rounded,
                                size: 18.w,
                                color: isDarkMode
                                    ? AppColors.darkText.withOpacity(0.6)
                                    : Colors.grey.shade600,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                widget.user.email,
                                style: TextStyle(
                                  color: isDarkMode
                                      ? AppColors.darkText.withOpacity(0.7)
                                      : Colors.grey.shade700,
                                  fontSize: 16.sp,
                                  fontFamily: 'Tajawal',
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.school,
                                size: 18.w,
                                color: isDarkMode
                                    ? AppColors.darkText.withOpacity(0.6)
                                    : Colors.grey.shade600,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                widget.user.accountType ?? 'Unknown',
                                style: TextStyle(
                                  color: isDarkMode
                                      ? AppColors.darkText.withOpacity(0.7)
                                      : Colors.grey.shade700,
                                  fontSize: 16.sp,
                                  fontFamily: 'Tajawal',
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

                        ],
                      ),
                    ),
                  )
                      .animate()
                      .scale(
                    delay: 200.ms,
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                  )
                      .fadeIn(duration: 500.ms),

                  SizedBox(height: 24.h),

                  // Bio Section
                  _buildBioSection()
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideX(begin: 0.2, end: 0),

                  SizedBox(height: 24.h),

                  // Skills Sections
                  // In the build method, find these lines and update them:

// Skills Sections
                  if (skillsList.isNotEmpty)
                    _buildEnhancedSkillsSection(
                      AppLocalizations.of(context)!.translate('skills_i_have'),
                      skillsList,
                      Icons.work_rounded,
                      skillScores: widget.user.skillScores, // Add this line
                    )
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .slideX(begin: 0.2, end: 0),

                  if (skillsList.isNotEmpty && wantToLearnList.isNotEmpty)
                    SizedBox(height: 24.h),

                  if (wantToLearnList.isNotEmpty)
                    _buildEnhancedSkillsSection(
                      AppLocalizations.of(context)!.translate('skills_i_want'),
                      wantToLearnList,
                      Icons.school_rounded,
                      // No skill scores for "want to learn" section
                    )
                        .animate()
                        .fadeIn(delay: 500.ms)
                        .slideX(begin: 0.2, end: 0),

                  SizedBox(height: 32.h),

                  // Action Button
                  _buildActionButton(context)
                      .animate()
                      .fadeIn(delay: 600.ms)
                      .slideY(begin: 0.2, end: 0),

                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
