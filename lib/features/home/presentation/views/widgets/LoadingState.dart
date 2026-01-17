import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';

class HomeLoadingWidget extends StatefulWidget {
  final bool isDarkMode;
  final LoadingType loadingType;

  const HomeLoadingWidget({
    super.key,
    required this.isDarkMode,
    this.loadingType = LoadingType.normal,
  });

  @override
  State<HomeLoadingWidget> createState() => _HomeLoadingWidgetState();
}

class _HomeLoadingWidgetState extends State<HomeLoadingWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _rotationAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loadingMessages = [
      AppLocalizations.of(context)!.translate('preparing_experience'),
      AppLocalizations.of(context)!.translate('loading_content'),
      AppLocalizations.of(context)!.translate('almost_there'),
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: widget.isDarkMode
              ? LinearGradient(
            colors: [
              AppColors.darkBackground,
              AppColors.darkSurface,
              AppColors.darkCard,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.5, 1.0],
          )
              : LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.secondaryColor,
              Colors.blue.shade50,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background elements
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _LoadingBackgroundPainter(
                      progress: _controller.value,
                      isDarkMode: widget.isDarkMode,
                    ),
                  );
                },
              ),
            ),

            Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Main loading animation
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Transform.rotate(
                            angle: _rotationAnimation.value,
                            child: Container(
                              width: 0.35.sw,
                              height: 0.35.sw,
                              decoration: BoxDecoration(
                                gradient: SweepGradient(
                                  colors: [
                                    widget.isDarkMode
                                        ? AppColors.darkPrimaryColor
                                        : Colors.white,
                                    widget.isDarkMode
                                        ? AppColors.darkSecondaryColor
                                        : AppColors.primaryColor,
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.7, 1.0],
                                ),
                                borderRadius: BorderRadius.circular(40.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: (widget.isDarkMode ? Colors.white : AppColors.primaryColor)
                                        .withOpacity(0.2),
                                    blurRadius: 30.r,
                                    spreadRadius: 5.w,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: 0.2.sw,
                                  height: 0.2.sw,
                                  decoration: BoxDecoration(
                                    color: widget.isDarkMode
                                        ? AppColors.darkCard
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30.r),
                                  ),
                                  child: Icon(
                                    Icons.rocket_launch_rounded,
                                    color: widget.isDarkMode
                                        ? Colors.white
                                        : AppColors.primaryColor,
                                    size: 0.12.sw,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 40.h),

                    // Loading text with typing effect simulation
                    SizedBox(
                      height: 32.h,
                      child: AnimatedSwitcher(
                        duration: 500.ms,
                        child: Text(
                          loadingMessages[
                          (_controller.value * loadingMessages.length).floor() %
                              loadingMessages.length],
                          key: ValueKey(_controller.value),
                          style: TextStyle(
                            color: widget.isDarkMode
                                ? Colors.white
                                : Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Animated progress bar
                    SizedBox(
                      width: 0.7.sw,
                      child: Stack(
                        children: [
                          Container(
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: widget.isDarkMode
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              return Container(
                                height: 6.h,
                                width: 0.7.sw *
                                    (0.3 + 0.7 * _controller.value),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      widget.isDarkMode
                                          ? AppColors.darkPrimaryColor
                                          : Colors.white,
                                      widget.isDarkMode
                                          ? AppColors.darkSecondaryColor
                                          : AppColors.primaryColor,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Percentage indicator
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final percent = (30 + 70 * _controller.value).toInt();
                        return Text(
                          '$percent%',
                          style: TextStyle(
                            color: widget.isDarkMode
                                ? Colors.white.withOpacity(0.7)
                                : Colors.white.withOpacity(0.8),
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDarkMode;

  _LoadingBackgroundPainter({
    required this.progress,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = isDarkMode
          ? Colors.white.withOpacity(0.03)
          : Colors.white.withOpacity(0.05);

    // Draw floating circles
    for (int i = 0; i < 6; i++) {
      final radius = 20 + i * 15;
      final offset = Offset(
        size.width * (0.2 + 0.6 * (progress + i * 0.1) % 1),
        size.height * (0.3 + 0.4 * sin(progress * 2 * pi + i * 0.5)),
      );

      canvas.drawCircle(offset, radius.toDouble(), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

enum LoadingType { normal, refresh, initial }