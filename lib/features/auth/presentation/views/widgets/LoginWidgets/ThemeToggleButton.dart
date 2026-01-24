import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';


import '../../../../../../core/providers/theme_provider.dart';

class ThemeToggleButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 45.w,
          height: 45.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: themeProvider.isDarkMode
                  ? [
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ]
                  : [
                Colors.white.withOpacity(0.2),
                Colors.white.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 3.r,
                offset: const Offset(-1, -1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              borderRadius: BorderRadius.circular(30.r),
              onTap: () => themeProvider.toggleTheme(),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: themeProvider.isDarkMode
                    ? Icon(Icons.light_mode_outlined,
                    key: const ValueKey('light'),
                    size: 20.sp,
                    color: Colors.yellow.shade300)
                    : Icon(Icons.dark_mode_outlined,
                    key: const ValueKey('dark'),
                    size: 20.sp,
                    color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}
