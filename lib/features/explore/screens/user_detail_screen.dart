import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';

class UserDetailScreen extends StatefulWidget {
  final dynamic user;

  const UserDetailScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<Map<String, bool>> _connectionStatusFuture;

  // Check for small screens
  bool get _isSmallScreen => 1.sw < 400;

  @override
  void initState() {
    super.initState();
    _connectionStatusFuture = _loadConnectionStatus();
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

  Widget _buildEnhancedProfileImage({double? size}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenSize = _isSmallScreen;
    final imageProvider = _getProfileImage(widget.user);

    final radius = size ?? (screenSize ? 60.w : 80.w);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8.w,
            spreadRadius: 1.w,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Icon(
          Icons.person,
          size: radius * 0.6,
          color: Colors.grey.shade400,
        )
            : null,
      ),
    );
  }

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        print('🖼️ [UserDetail] Loading profile image from base64 (length: ${user.profileImageBase64!.length})');
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ [UserDetail] Error decoding base64 image: $e');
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

  Widget _buildSkillsSection(String title, List<String> skills) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    if (skills.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontSize: screenSize ? 14.sp : 16.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ).animate().slideX(begin: 0.3, duration: 300.ms).fadeIn(),
        SizedBox(height: screenSize ? 12.h : 16.h),
        Wrap(
          spacing: screenSize ? 8.w : 12.w,
          runSpacing: screenSize ? 8.h : 12.h,
          children: skills.map((skill) {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenSize ? 12.w : 16.w,
                vertical: screenSize ? 6.h : 8.h,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(screenSize ? 16.r : 20.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                skill,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenSize ? 11.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Tajawal',
                ),
              ),
            ).animate().scale(duration: 200.ms);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final screenSize = _isSmallScreen;

    return FutureBuilder<Map<String, bool>>(
      future: _connectionStatusFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingButton(screenSize);
        }

        if (snapshot.hasError) {
          return _buildStatusButton(
            context,
            AppLocalizations.of(context)!.translate('error'),
            Colors.red,
            screenSize,
          );
        }

        final data = snapshot.data!;
        final isConnected = data['isConnected']!;
        final isPending = data['isPending']!;

        if (isConnected) {
          return _buildStatusButton(
            context,
            AppLocalizations.of(context)!.translate('friends'),
            Colors.green,
            screenSize,
          );
        }

        if (isPending) {
          return Row(
            children: [
              Expanded(
                child: _buildStatusButton(
                  context,
                  AppLocalizations.of(context)!.translate('pending'),
                  Colors.orange,
                  screenSize,
                ),
              ),
              SizedBox(width: screenSize ? 8.w : 12.w),
              SizedBox(
                height: screenSize ? 44.h : 48.h,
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
                          content: Text('Cancel Order successful'),
                          backgroundColor: AppColors.primaryColor,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (e) {
                      debugPrint('Failed to cancel friend request: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to cancel'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red.withOpacity(0.8)),
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
                    ),
                  ),
                  child: Text(
                    'Cancel Order',
                    style: TextStyle(
                      fontSize: screenSize ? 14.sp : 16.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              try {
                await context.read<ExploreCubit>().sendFriendRequest(widget.user.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.translate('friend_request_sent'),
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      backgroundColor: AppColors.primaryColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
                      ),
                    ),
                  );
                }
              } catch (e) {
                print('Error sending friend request: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceAll('Exception: ', ''),
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
                      ),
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
                horizontal: screenSize ? 24.w : 32.w,
                vertical: screenSize ? 14.h : 16.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
              ),
              elevation: 3,
              shadowColor: AppColors.primaryColor.withOpacity(0.3),
            ),
            child: Text(
              AppLocalizations.of(context)!.translate('connect'),
              style: TextStyle(
                fontSize: screenSize ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                fontFamily: 'Tajawal',
              ),
            ),
          ).animate().scale(duration: 500.ms),
        );
      },
    );
  }

  Widget _buildLoadingButton(bool screenSize) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: screenSize ? 44.h : 48.h,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
      ),
      child: Center(
        child: SizedBox(
          width: screenSize ? 20.w : 24.w,
          height: screenSize ? 20.w : 24.w,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildStatusButton(
      BuildContext context,
      String text,
      Color color,
      bool screenSize,
      ) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: screenSize ? 44.h : 48.h,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: screenSize ? 14.sp : 16.sp,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenSize ? 180.h : 240.h,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: themeProvider.isDarkMode
                      ? LinearGradient(
                    colors: [AppColors.darkSurface, AppColors.darkCard],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                      : const LinearGradient(
                    colors: [AppColors.primaryColor, AppColors.secondaryColor],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: _buildEnhancedProfileImage(
                    size: screenSize ? 60.w : 80.w,
                  ),
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                size: screenSize ? 24.w : 28.w,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(screenSize ? 16.w : 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Text(
                          widget.user.username!,
                          style: TextStyle(
                            color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                            fontSize: screenSize ? 20.sp : 24.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Tajawal',
                          ),
                        ).animate().fadeIn(duration: 400.ms),
                        SizedBox(height: screenSize ? 8.h : 12.h),
                        Text(
                          widget.user.email,
                          style: TextStyle(
                            color: themeProvider.isDarkMode
                                ? AppColors.darkText.withOpacity(0.6)
                                : Colors.grey.shade600,
                            fontSize: screenSize ? 14.sp : 16.sp,
                            fontFamily: 'Tajawal',
                          ),
                        ).animate().fadeIn(duration: 500.ms),
                      ],
                    ),
                  ),
                  SizedBox(height: screenSize ? 24.h : 32.h),

                  _buildSkillsSection(
                    AppLocalizations.of(context)!.translate('skills_i_have'),
                    _getSkillsList(widget.user.skillsList),
                  ),
                  SizedBox(height: screenSize ? 20.h : 24.h),
                  _buildSkillsSection(
                    AppLocalizations.of(context)!.translate('skills_i_want'),
                    _getSkillsList(widget.user.skillsWantToLearn),
                  ),
                  SizedBox(height: screenSize ? 24.h : 32.h),

                  _buildActionButton(context),

                  SizedBox(height: screenSize ? 16.h : 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

