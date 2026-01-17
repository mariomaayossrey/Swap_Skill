import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart'; // تأكد من وجود هذا الملف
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

class _WelcomeSectionState extends State<WelcomeSection> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  ImageProvider? _profileImageProvider;
  String _timeBasedGreeting = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _slideAnimation = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _initProfileImage();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setTimeBasedGreeting();
  }

  void _initProfileImage() {
    final base64 = widget.user.profileImageBase64;
    if (base64 != null && base64.isNotEmpty) {
      try {
        final bytes = base64Decode(base64);
        _profileImageProvider = MemoryImage(bytes);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _profileImageProvider != null) {
            precacheImage(_profileImageProvider!, context);
          }
        });
      } catch (e) {
        debugPrint('[WelcomeSection] Error decoding base64 image: $e');
      }
    }
  }

  void _setTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      _timeBasedGreeting = AppLocalizations.of(context)!.translate('good_morning');
    } else if (hour < 18) {
      _timeBasedGreeting = AppLocalizations.of(context)!.translate('good_afternoon');
    } else {
      _timeBasedGreeting = AppLocalizations.of(context)!.translate('good_evening');
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: _buildWelcomeContent(),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeContent() {
    final backgroundColor = widget.isDarkMode
        ? AppColors.darkCard
        : Colors.white;

    final textColor = widget.isDarkMode
        ? Colors.white
        : AppColors.primaryColor; // أو AppColors.darkText

    final subtitleColor = widget.isDarkMode
        ? Colors.white.withOpacity(0.8)
        : Colors.grey.shade700;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDarkMode
              ? [
            Colors.blueGrey.shade900,
            Colors.grey.shade900,
          ]
              : [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFFf093fb),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: widget.isDarkMode ? const [0.0, 1.0] : const [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: widget.isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.purple.withOpacity(0.15),
            blurRadius: 25.r,
            spreadRadius: 2.w,
            offset: const Offset(0, 10),
          ),
          if (!widget.isDarkMode)
            BoxShadow(
              color: Colors.purple.withOpacity(0.2),
              blurRadius: 30.r,
              spreadRadius: -5.w,
            ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative background elements
          Positioned(
            right: -40.w,
            top: -40.h,
            child: Container(
              width: 0.4.sw,
              height: 0.4.sw,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: widget.isDarkMode
                      ? [
                    Colors.white.withOpacity(0.1),
                    Colors.transparent,
                  ]
                      : [
                    Colors.white.withOpacity(0.15),
                    Colors.transparent,
                  ],
                  stops: const [0.1, 1.0],
                ),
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
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: widget.isDarkMode
                      ? [
                    Colors.white.withOpacity(0.05),
                    Colors.transparent,
                  ]
                      : [
                    Colors.white.withOpacity(0.1),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            ),
          ),

          // Content
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting with emoji animation
                    Row(
                      children: [
                        Text(
                          _timeBasedGreeting,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _buildAnimatedEmoji(),
                      ],
                    ),

                    SizedBox(height: 6.h),

                    // Username with highlight
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: widget.user.username,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              shadows: widget.isDarkMode
                                  ? [
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                                  : [
                                Shadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Motivational message
                    Text(
                      _getMotivationalMessage(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14.sp,
                        height: 1.4,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                  ],
                ),
              ),

              SizedBox(width: 16.w),

              // Profile image with badge
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: widget.isDarkMode
                            ? [
                          Colors.grey.shade700,
                          Colors.grey.shade900,
                        ]
                            : [
                          Colors.white,
                          Colors.yellow.shade300,
                          Colors.orange,
                        ],
                        stops: widget.isDarkMode
                            ? const [0.0, 1.0]
                            : const [0.0, 0.5, 1.0],
                      ),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: widget.isDarkMode
                            ? Colors.grey.shade800
                            : Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: _buildProfileImageWithFallback(),
                    ),
                  ),


                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedEmoji() {
    final emoji = _getTimeBasedEmoji();
    return _AnimatedEmoji(emoji: emoji, size: 18.w);
  }

  Widget _buildProfileImageWithFallback() {
    final radius = 28.w;

    if (_profileImageProvider != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.transparent,
        backgroundImage: _profileImageProvider,
      );
    }

    // Fallback with user initials
    final initials = widget.user.username
        .split(' ')
        .map((word) => word.isNotEmpty ? word[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDarkMode
              ? [
            Colors.blueGrey.shade600,
            Colors.grey.shade800,
          ]
              : [
            Colors.blue.shade400,
            Colors.purple.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    final iconColor = widget.isDarkMode ? Colors.white : color;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: color.withOpacity(widget.isDarkMode ? 0.3 : 0.2),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Center(
            child: Icon(
              icon,
              color: iconColor,
              size: 16.w,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: textColor.withOpacity(0.8),
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  String _getMotivationalMessage() {
    final messages = [
      AppLocalizations.of(context)!.translate('motivation_1'),
      AppLocalizations.of(context)!.translate('motivation_2'),
      AppLocalizations.of(context)!.translate('motivation_3'),
    ];
    return messages[DateTime.now().day % messages.length];
  }

  String _getTimeBasedEmoji() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 17) return '☀️';
    return '🌙';
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

class _AnimatedEmoji extends StatefulWidget {
  final String emoji;
  final double size;

  const _AnimatedEmoji({
    required this.emoji,
    required this.size,
  });

  @override
  State<_AnimatedEmoji> createState() => _AnimatedEmojiState();
}

class _AnimatedEmojiState extends State<_AnimatedEmoji>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 1, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _bounceAnimation.value,
          child: Text(
            widget.emoji,
            style: TextStyle(fontSize: widget.size),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}