import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  // FIXED: Updated method to accept size parameter
  Widget _buildEnhancedProfileImage({double? size}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final imageProvider = _getProfileImage(widget.user);

    // Use the provided size or default to 80.0
    final radius = size ?? 80.0;

    return Container(
      width: radius * 2, // Set container width based on size
      height: radius * 2, // Set container height based on size
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 1,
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
          size: radius * 0.6, // Scale icon based on size
          color: Colors.grey.shade400,
        )
            : null,
      ),
    );
  }

  ImageProvider? _getProfileImage(dynamic user) {
    // Priority 1: Base64 image from database
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        print('🖼️ [UserDetail] Loading profile image from base64 (length: ${user.profileImageBase64!.length})');
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ [UserDetail] Error decoding base64 image: $e');
        // Fall back to URL if base64 fails
      }
    }

    // Priority 2: URL image (for backward compatibility)
    if (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) {
      print('🖼️ [UserDetail] Loading profile image from URL: ${user.profileImageUrl}');
      if (user.profileImageUrl!.contains('/') && !user.profileImageUrl!.startsWith('http')) {
        try {
          final file = File(user.profileImageUrl!);
          if (file.existsSync()) return FileImage(file);
        } catch (_) {
          print('❌ [UserDetail] Error loading local file image');
        }
      } else {
        return NetworkImage(user.profileImageUrl!);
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
    final screenWidth = MediaQuery.of(context).size.width;

    if (skills.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkMode
                ? AppColors.darkText
                : AppColors.darkBlue,
            fontSize: screenWidth * 0.045,
            fontWeight: FontWeight.w600,
          ),
        ).animate().slideX(begin: 0.3, duration: 300.ms).fadeIn(),
        SizedBox(height: screenWidth * 0.03),
        Wrap(
          spacing: screenWidth * 0.025,
          runSpacing: screenWidth * 0.025,
          children: skills.map((skill) {
            return Container(
              padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.035, vertical: screenWidth * 0.018),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(screenWidth * 0.04),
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
                  fontSize: screenWidth * 0.033,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return FutureBuilder<Map<String, bool>>(
      future: _connectionStatusFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingButton(screenWidth);
        }

        if (snapshot.hasError) {
          return _buildStatusButton(
              context,
              AppLocalizations.of(context)!.translate('error'),
              Colors.red,
              screenWidth);
        }

        final data = snapshot.data!;
        final isConnected = data['isConnected']!;
        final isPending = data['isPending']!;

        if (isConnected) {
          return _buildStatusButton(
              context,
              AppLocalizations.of(context)!.translate('friends'),
              Colors.green,
              screenWidth);
        }

        if (isPending) {
          return _buildStatusButton(
              context,
              AppLocalizations.of(context)!.translate('pending'),
              Colors.orange,
              screenWidth);
        }

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              context.read<ExploreCubit>().sendFriendRequest(widget.user.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!
                      .translate('friend_request_sent')),
                  backgroundColor: AppColors.primaryColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
              );

              _updateConnectionStatusAfterRequest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenWidth * 0.035),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              elevation: 3,
              shadowColor: AppColors.primaryColor.withOpacity(0.3),
            ),
            child: Text(
              AppLocalizations.of(context)!.translate('connect'),
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.w500,
              ),
            ),
          ).animate().scale(duration: 500.ms),
        );
      },
    );
  }

  Widget _buildLoadingButton(double screenWidth) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: screenWidth * 0.12,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? AppColors.darkSurface
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Center(
        child: SizedBox(
          width: screenWidth * 0.05,
          height: screenWidth * 0.05,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildStatusButton(
      BuildContext context, String text, Color color, double screenWidth) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: screenWidth * 0.12,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor:
      themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenWidth * 0.5,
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
                  // FIXED: Remove the extra parameter and just pass the size
                  child: _buildEnhancedProfileImage(size: screenWidth * 0.2),
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded,
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info
                  Center(
                    child: Column(
                      children: [
                        Text(
                          widget.user.username!,
                          style: TextStyle(
                            color: themeProvider.isDarkMode
                                ? AppColors.darkText
                                : AppColors.darkBlue,
                            fontSize: screenWidth * 0.06,
                            fontWeight: FontWeight.bold,
                          ),
                        ).animate().fadeIn(duration: 400.ms),
                        SizedBox(height: screenWidth * 0.015),
                        Text(
                          widget.user.email,
                          style: TextStyle(
                            color: themeProvider.isDarkMode
                                ? AppColors.darkText.withOpacity(0.6)
                                : Colors.grey.shade600,
                            fontSize: screenWidth * 0.038,
                          ),
                        ).animate().fadeIn(duration: 500.ms),
                      ],
                    ),
                  ),
                  SizedBox(height: screenWidth * 0.06),

                  // Skills Sections
                  _buildSkillsSection(
                    AppLocalizations.of(context)!.translate('skills_i_have'),
                    _getSkillsList(widget.user.skills),
                  ),
                  SizedBox(height: screenWidth * 0.05),
                  _buildSkillsSection(
                    AppLocalizations.of(context)!.translate('skills_i_want'),
                    _getSkillsList(widget.user.desiredSkills ??
                        widget.user.skillsWantToLearn),
                  ),
                  SizedBox(height: screenWidth * 0.06),

                  // Action Button
                  _buildActionButton(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}