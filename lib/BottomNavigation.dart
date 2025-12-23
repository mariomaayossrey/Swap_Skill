import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:swapskill/features/chat/screens/chat_list_screen.dart';

import 'core/constants/colors.dart';
import 'core/providers/theme_provider.dart';
import 'features/explore/screens/explore_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/profile/screens/settings_screen.dart';

class Bottomnavigation extends StatefulWidget {
  const Bottomnavigation({super.key});

  @override
  State<Bottomnavigation> createState() => _BottomnavigationState();
}

class _BottomnavigationState extends State<Bottomnavigation> {
  int _currentIndex = 1;

  final List<Widget> _pages = const [
    SettingsScreen(),
    HomeScreen(),
    ExploreScreen(),
    ChatListScreen()
  ];

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<AppThemeProvider>().isDarkMode;

    return Scaffold(
      extendBody: true,
      body: _pages[_currentIndex],
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SalomonBottomBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: Colors.grey.shade600,
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            itemPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            curve: Curves.easeInOut,
            items: [
              SalomonBottomBarItem(
                icon: Icon(Icons.settings, size: 24.sp),
                title: Text("Setting", style: TextStyle(fontSize: 12.sp)),
              ),

              SalomonBottomBarItem(
                icon: Icon(Icons.home, size: 24.sp),
                title: const Text("Home"),
              ),

              SalomonBottomBarItem(
                icon: Icon(Icons.explore, size: 24.sp),
                title: Text("Explore", style: TextStyle(fontSize: 12.sp)),
              ),

              SalomonBottomBarItem(
                icon: Icon(Icons.chat, size: 24.sp),
                title: Text("Chat", style: TextStyle(fontSize: 12.sp)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}