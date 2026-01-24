// lib/features/auth/presentation/views/widgets/AnimationWidgets.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Reusable Animation Widgets for all auth screens

class SlideInWidget extends StatelessWidget {
  final Widget child;
  final int delay;

  const SlideInWidget({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, 20.h * (1 - value)),
          child: Opacity(
            opacity: safeValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class FadeInWidget extends StatelessWidget {
  final Widget child;
  final int delay;

  const FadeInWidget({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeIn,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: safeValue,
          child: child,
        );
      },
      child: child,
    );
  }
}

class SlideInRowWidget extends StatelessWidget {
  final Widget child;
  final int delay;

  const SlideInRowWidget({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(30.w * (1 - value), 0),
          child: Opacity(
            opacity: safeValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}