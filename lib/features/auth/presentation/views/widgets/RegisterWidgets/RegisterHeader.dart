import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../ForgotPasswordWidgets.dart';


// ==================== Register Header ====================
class RegisterHeader extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> headerAnimation;
  final Animation<double> backgroundFadeAnimation;

  const RegisterHeader({
    Key? key,
    required this.animationController,
    required this.headerAnimation,
    required this.backgroundFadeAnimation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final headerValue = headerAnimation.value;
        final fadeValue = backgroundFadeAnimation.value;

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 30.h * (1 - headerValue)),
          child: Opacity(
            opacity: safeFadeOpacity,
            child: Transform.scale(
              scale: 0.95 + (headerValue * 0.05),
              child: Opacity(
                opacity: safeHeaderOpacity,
                child: Column(
                  children: [
                    SizedBox(height: 70.h),

                    // Welcome text with premium styling
                    FadeInWidget(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                        child: Column(
                          children: [
                            Consumer<AppThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Column(
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.translate('create_account') ?? 'Create Account',
                                      style: TextStyle(
                                        fontSize: 28.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        fontFamily: 'Tajawal',
                                        letterSpacing: 0.5,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 15.r,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      AppLocalizations.of(context)!.translate('join_our_community') ?? 'Join our community of skilled professionals',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.white.withOpacity(0.85),
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Tajawal',
                                        letterSpacing: 0.3,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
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
            ),
          ),
        );
      },
    );
  }
}