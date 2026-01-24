import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/entities/UserEntity.dart';
import '../../../../explore/cubit/explore_cubit.dart';
import '../../../../explore/screens/friendrequestsscreen.dart';

class HomeHeader extends StatefulWidget {
  final UserEntity user;
  final bool isDarkMode;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;

  const HomeHeader({
    super.key,
    required this.user,
    required this.isDarkMode,
    this.onNotificationPressed,
    this.onProfilePressed,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _waveAnimation;
  late Animation<double> _pulseAnimation;
  int _pendingRequestsCount = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _waveAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Load pending requests count when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPendingRequestsCount();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPendingRequestsCount() async {
    try {
      final cubit = context.read<ExploreCubit>();
      final count = await cubit.getPendingRequestsCount();
      if (mounted) setState(() => _pendingRequestsCount = count);
    } catch (e) {
      // Handle error
      if (mounted) setState(() => _pendingRequestsCount = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerHeight = 120.h;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          height: headerHeight,
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
              colors: [
                AppColors.darkSurface.withOpacity(0.95),
                AppColors.darkCard.withOpacity(0.95),
                AppColors.darkBackground.withOpacity(0.9),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.5, 1.0],
            )
                : LinearGradient(
              colors: [
                AppColors.primaryColor.withOpacity(0.95),
                AppColors.secondaryColor.withOpacity(0.85),
                Colors.blue.shade50.withOpacity(0.8),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(30.r),
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isDarkMode
                    ? Colors.black.withOpacity(0.4)
                    : AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 25.r,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.05),
                blurRadius: 5.r,
                offset: const Offset(0, -2),
                spreadRadius: -5.r,
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 8.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row with logo and notifications
                  Flexible(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Logo
                        Flexible(
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: 80.w,
                              maxHeight: 80.w,
                            ),
                            child: Image.asset(
                              'assets/images/SwapSkill_Logo-removebg-preview.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),

                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Date and time column
                              Flexible(
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: 80.w),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _getFormattedDate(),
                                          style: TextStyle(
                                            color: widget.isDarkMode
                                                ? Colors.white.withOpacity(0.8)
                                                : Colors.white.withOpacity(0.9),
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Flexible(
                                        child: Text(
                                          _getFormattedTime(),
                                          style: TextStyle(
                                            color: widget.isDarkMode
                                                ? Colors.white
                                                : Colors.white,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(width: 16.w),

                              // Notification bell with badge
                              Flexible(
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: 48.w,
                                    maxHeight: 48.w,
                                  ),
                                  child: _buildNotificationButton(),
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.3),
                        ),
                      ],
                    ),
                  ),

                  // Spacing and wave separator
                  SizedBox(height: 6.h),
                  Container(
                    height: 20.h,
                    child: _buildWaveSeparator(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotificationButton() {
    final iconButton = Transform.scale(
      scale: _pulseAnimation.value,
      child: IconButton(
        padding: EdgeInsets.all(10.w),
        constraints: const BoxConstraints(),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FriendRequestsScreen(),
            ),
          ).then((_) {
            // Refresh the count when returning from the requests screen
            _loadPendingRequestsCount();
          });
        },
        style: IconButton.styleFrom(
          backgroundColor: widget.isDarkMode
              ? Colors.white.withOpacity(0.1)
              : Colors.white.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        icon: Icon(
          Icons.notifications_outlined,
          color: widget.isDarkMode ? Colors.white : Colors.white,
          size: 24.w,
        ),
      ),
    );

    if (_pendingRequestsCount == 0) {
      return Container(
        decoration: BoxDecoration(
          color: widget.isDarkMode
              ? AppColors.darkText.withOpacity(0.15)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: widget.isDarkMode
                ? AppColors.darkText.withOpacity(0.2)
                : Colors.white.withOpacity(0.2),
          ),
        ),
        child: iconButton,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: widget.isDarkMode
            ? AppColors.darkText.withOpacity(0.15)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: widget.isDarkMode
              ? AppColors.darkText.withOpacity(0.2)
              : Colors.white.withOpacity(0.2),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          iconButton,
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                _pendingRequestsCount > 9 ? '9+' : '$_pendingRequestsCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveSeparator() {
    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(MediaQuery.of(context).size.width, 20.h),
          painter: _WavePainter(
            animationValue: _waveAnimation.value,
            isDarkMode: widget.isDarkMode,
          ),
        );
      },
    );
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  String _getFormattedTime() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${formattedHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }
}

class _WavePainter extends CustomPainter {
  final double animationValue;
  final bool isDarkMode;

  _WavePainter({
    required this.animationValue,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = isDarkMode
          ? Colors.white.withOpacity(0.1)
          : Colors.white.withOpacity(0.15);

    final path = Path();
    final waveHeight = 10.0;
    final waveCount = 3;

    path.moveTo(0, size.height);

    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = waveHeight *
          sin((x / size.width * waveCount * 2 * pi) + animationValue);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return animationValue != oldDelegate.animationValue ||
        isDarkMode != oldDelegate.isDarkMode;
  }
}