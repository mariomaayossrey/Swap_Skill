import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../AnimationWidgets.dart';
import 'LanguageToggleButton.dart';
import 'PremiumLogoContainer.dart';
import 'ThemeToggleButton.dart';



class LoginHeader extends StatelessWidget {
  final AnimationController animationController;
  final Animation<double> headerAnimation;
  final Animation<double> backgroundFadeAnimation;
  final Animation<double> logoGlowAnimation;
  final bool isKeyboardVisible;
  final double logoSize;
  final double minLogoSize;
  final double maxLogoSize;

  const LoginHeader({
    Key? key,
    required this.animationController,
    required this.headerAnimation,
    required this.backgroundFadeAnimation,
    required this.logoGlowAnimation,
    required this.isKeyboardVisible,
    required this.logoSize,
    required this.minLogoSize,
    required this.maxLogoSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final headerValue = headerAnimation.value;
        final fadeValue = backgroundFadeAnimation.value;
        final glowValue = logoGlowAnimation.value;

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);
        final safeGlowValue = glowValue.clamp(0.0, 1.0);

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
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SlideInRowWidget(
                            delay: 100,
                            child: ThemeToggleButton(),
                          ),
                          SlideInRowWidget(
                            delay: 150,
                            child: LanguageToggleButton(),
                          ),
                        ],
                      ),
                    ),

                    Transform.translate(
                      offset: Offset(0, -10.h * (1 - headerValue)),
                      child: Consumer<AppThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return PremiumLogoContainer(
                            isKeyboardVisible: isKeyboardVisible,
                            logoSize: logoSize,
                            themeProvider: themeProvider,
                            glowIntensity: safeGlowValue,
                          );
                        },
                      ),
                    ),

                    FadeInWidget(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                        child: Column(
                          children: [
                            Consumer<AppThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Text(
                                  AppLocalizations.of(context)!.translate('welcome_back') ?? 'Welcome Back',
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 10.r,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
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