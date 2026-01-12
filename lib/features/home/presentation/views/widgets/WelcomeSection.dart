import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../domain/entities/UserEntity.dart';

class WelcomeSection extends StatefulWidget {
  final UserEntity user;
  final bool isDarkMode;

  const WelcomeSection({
    super.key,
    required this.user,
    required this.isDarkMode,
  });

  @override
  State<WelcomeSection> createState() => _WelcomeSectionState();
}

class _WelcomeSectionState extends State<WelcomeSection> {
  ImageProvider? _profileImageProvider;

  @override
  void initState() {
    super.initState();
    _initProfileImage();
  }

  void _initProfileImage() {
    final base64 = widget.user.profileImageBase64;
    if (base64 != null && base64.isNotEmpty) {
      try {
        final bytes = base64Decode(base64);
        _profileImageProvider = MemoryImage(bytes);
        // Precache so image is ready and won't flicker on scroll/rebuild
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _profileImageProvider != null) {
            precacheImage(_profileImageProvider!, context);
          }
        });
      } catch (e) {
        // ignore decode errors; provider remains null
        debugPrint('[WelcomeSection] Error decoding base64 image: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = widget.isDarkMode;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? const LinearGradient(
                colors: [Color(0xFF2D3748), Color(0xFF4A5568)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withOpacity(0.4) : Colors.purple.withOpacity(0.4),
            blurRadius: 20.r,
            spreadRadius: 1.w,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15.w,
            top: -15.h,
            child: Container(
              width: 0.35.sw,
              height: 0.35.sw,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.05 : 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -20.w,
            bottom: -20.h,
            child: Container(
              width: 0.3.sw,
              height: 0.3.sw,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.03 : 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate('welcome_back'),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),

                  SizedBox(height: 8.h),


                  Text(
                    '${widget.user.username}! 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),

                  SizedBox(height: 12.h),



                ],
              ),
               SizedBox(width: 40.w,),
               Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.all(1.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4.r,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: _buildProfileImage(),
                    ),
                  ],
                ).animate().scale(duration: 600.ms),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    final radius = 24.w;
    if (_profileImageProvider != null) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8.r,
              spreadRadius: 1.w,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: CircleAvatar(
          radius: radius,
          backgroundColor: Colors.white,
          backgroundImage: _profileImageProvider,
        ),
      );
    }


    return SizedBox();
  }

}