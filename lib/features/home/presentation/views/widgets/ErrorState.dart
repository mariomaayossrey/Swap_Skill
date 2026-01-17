import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';

class HomeErrorWidget extends StatefulWidget {
  final String message;
  final VoidCallback onRetry;
  final bool isDarkMode;
  final ErrorType? errorType;

  const HomeErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
    required this.isDarkMode,
    this.errorType,
  });

  @override
  State<HomeErrorWidget> createState() => _HomeErrorWidgetState();
}

class _HomeErrorWidgetState extends State<HomeErrorWidget> {
  bool _isRetrying = false;
  late Map<String, dynamic> _errorConfig;

  @override
  void initState() {
    super.initState();
    _errorConfig = _getErrorConfig();
  }

  Map<String, dynamic> _getErrorConfig() {
    switch (widget.errorType) {
      case ErrorType.network:
        return {
          'icon': Icons.wifi_off_rounded,
          'titleKey': 'connection_issue',
          'color': Colors.orange,
          'actionText': 'check_connection',
        };
      case ErrorType.server:
        return {
          'icon': Icons.cloud_off_rounded,
          'titleKey': 'server_error',
          'color': Colors.red,
          'actionText': 'retry',
        };
      case ErrorType.empty:
        return {
          'icon': Icons.search_off_rounded,
          'titleKey': 'no_data',
          'color': Colors.blue,
          'actionText': 'refresh',
        };
      default:
        return {
          'icon': Icons.error_outline_rounded,
          'titleKey': 'something_went_wrong',
          'color': Colors.purple,
          'actionText': 'try_again',
        };
    }
  }

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);
    await Future.delayed(500.ms);
    widget.onRetry();
    setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background
          AnimatedContainer(
            duration: 1000.ms,
            decoration: BoxDecoration(
              gradient: widget.isDarkMode
                  ? LinearGradient(
                colors: [
                  AppColors.darkBackground,
                  AppColors.darkSurface,
                  Colors.grey.shade900,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.secondaryColor,
                  Colors.blue.shade50,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Floating particles
          ...List.generate(8, (index) {
            return Positioned(
              left: Random().nextDouble() * MediaQuery.of(context).size.width,
              top: Random().nextDouble() * MediaQuery.of(context).size.height,
              child: Container(
                width: 2.w,
                height: 2.w,
                decoration: BoxDecoration(
                  color: widget.isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(),
              ).scale(duration: 2000.ms + (index * 300).ms, curve: Curves.easeInOut),
            );
          }),

          // Main content
          Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated error icon
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 0.4.sw,
                        height: 0.4.sw,
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              _errorConfig['color'].withOpacity(0.2),
                              _errorConfig['color'].withOpacity(0.05),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                          .scale(duration: 2000.ms, curve: Curves.easeInOut),

                      Container(
                        width: 0.25.sw,
                        height: 0.25.sw,
                        decoration: BoxDecoration(
                          color: widget.isDarkMode
                              ? Colors.white.withOpacity(0.1)
                              : Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _errorConfig['color'].withOpacity(0.3),
                            width: 2.w,
                          ),
                        ),
                        child: Icon(
                          _errorConfig['icon'],
                          color: _errorConfig['color'],
                          size: 0.12.sw,
                        ),
                      ).animate().shake(
                        duration: 800.ms,
                        hz: 4,
                        curve: Curves.easeInOut,
                      ),
                    ],
                  ),

                  SizedBox(height: 32.h),

                  // Title with typing animation
                  Text(
                    AppLocalizations.of(context)!.translate(_errorConfig['titleKey']),
                    style: TextStyle(
                      color: widget.isDarkMode ? AppColors.darkText : Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                  SizedBox(height: 12.h),

                  // Error message with fade animation
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.w),
                    child: Text(
                      widget.message,
                      style: TextStyle(
                        color: widget.isDarkMode
                            ? AppColors.darkText.withOpacity(0.7)
                            : Colors.white.withOpacity(0.9),
                        fontSize: 15.sp,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms),
                  ),

                  SizedBox(height: 40.h),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Retry button
                      ElevatedButton.icon(
                        onPressed: _isRetrying ? null : _handleRetry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _errorConfig['color'],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 28.w,
                            vertical: 14.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          elevation: 8,
                          shadowColor: _errorConfig['color'].withOpacity(0.4),
                        ),
                        icon: _isRetrying
                            ? SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Icon(Icons.refresh_rounded, size: 18.w),
                        label: Text(
                          AppLocalizations.of(context)!.translate(_errorConfig['actionText']),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),

                      SizedBox(width: 16.w),

                      // Alternative action (if needed)
                      OutlinedButton(
                        onPressed: () {
                          // Navigate to settings or help
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: widget.isDarkMode
                                ? Colors.white.withOpacity(0.3)
                                : Colors.white.withOpacity(0.5),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 14.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.translate('get_help'),
                          style: TextStyle(
                            color: widget.isDarkMode
                                ? Colors.white
                                : Colors.white.withOpacity(0.9),
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),

                  // Additional help text
                  Text(
                    AppLocalizations.of(context)!.translate('error_help_text'),
                    style: TextStyle(
                      color: widget.isDarkMode
                          ? AppColors.darkText.withOpacity(0.5)
                          : Colors.white.withOpacity(0.6),
                      fontSize: 12.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ErrorType { network, server, empty, unknown }