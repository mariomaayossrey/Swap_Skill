import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:swapskill/features/chat/presentation/views/ChatListScreen.dart';
import 'package:swapskill/features/profile/screens/profile_screen.dart';
import 'core/constants/colors.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/theme_provider.dart';
import 'features/explore/screens/explore_screen.dart';

import 'features/home/presentation/screens/HomeScreen.dart';
import 'features/profile/screens/settings_screen.dart';

class BottomNavigation extends StatefulWidget {
  final int initialIndex;
  const BottomNavigation({super.key,required this.initialIndex,});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  int _currentIndex = 1;
  late PageController _pageController;

  final List<Widget> _pages = [
    const HomeScreen(),
    const ExploreScreen(),
    const ChatListScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);

  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onBottomNavItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<AppThemeProvider>().isDarkMode;

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          FocusScope.of(context).unfocus();
          _onPageChanged(index);
        },
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SalomonBottomBar(
            currentIndex: _currentIndex,
            onTap: _onBottomNavItemTapped,
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: Colors.grey.shade600,
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            itemPadding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 10.h),
            curve: Curves.easeInOut,
            items: [
              SalomonBottomBarItem(
                icon: Icon(Icons.home, size: 24.sp),
                title: Text(
                  AppLocalizations.of(context)!.translate('home'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.explore, size: 24.sp),
                title: Text(
                  AppLocalizations.of(context)!.translate('explore'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.chat, size: 24.sp),
                title: Text(
                  AppLocalizations.of(context)!.translate('chat'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.person, size: 24.sp),
                title: Text(
                  AppLocalizations.of(context)!.translate('profile'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}