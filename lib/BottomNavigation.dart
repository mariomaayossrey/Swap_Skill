import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/colors.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/theme_provider.dart';

import 'features/home/presentation/screens/HomeScreen.dart';
import 'features/explore/screens/explore_screen.dart';
import 'features/chat/presentation/views/ChatListScreen.dart';
import 'features/profile/screens/profile_screen.dart';

class BottomNavigation extends StatefulWidget {
  final int initialIndex;
  const BottomNavigation({super.key, required this.initialIndex});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  late int _currentIndex;
  late PageController _pageController;
  bool _isFirstTime = false;


  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _exploreKey = GlobalKey();
  final GlobalKey _chatKey = GlobalKey();
  final GlobalKey _profileKey = GlobalKey();

  late TutorialCoachMark _tutorialCoachMark;

  final List<Widget> _pages = const [
    HomeScreen(),
    ExploreScreen(),
    ChatListScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);

    _checkFirstTime();
  }

  void _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    _isFirstTime = prefs.getBool('first_time') ?? true;

    if (_isFirstTime) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTutorial();
      });

      await prefs.setBool('first_time', false);
    }
  }


  void _showTutorial() {
    final tr = AppLocalizations.of(context)!;

    _tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(),
      colorShadow: Colors.black,
      textSkip: tr.translate('tutorial_skip'),
      paddingFocus: 10,
      opacityShadow: 0.8,
      onFinish: () => _goToTab(0),
      onSkip: () {
        _goToTab(0);
        return true;
      },
    )..show(context: context);
  }

  List<TargetFocus> _createTargets() {
    final tr = AppLocalizations.of(context)!;

    return [
      TargetFocus(
        identify: "home",
        keyTarget: _homeKey,
        shape: ShapeLightFocus.Circle,
        contents: [
          _content(
            text: tr.translate('tutorial_home'),
            onNext: () => _goToTab(1),
          ),
        ],
      ),
      TargetFocus(
        identify: "explore",
        keyTarget: _exploreKey,
        shape: ShapeLightFocus.Circle,
        contents: [
          _content(
            text: tr.translate('tutorial_explore'),
            onNext: () => _goToTab(2),
          ),
        ],
      ),
      TargetFocus(
        identify: "chat",
        keyTarget: _chatKey,
        shape: ShapeLightFocus.Circle,
        contents: [
          _content(
            text: tr.translate('tutorial_chat'),
            onNext: () => _goToTab(3),
          ),
        ],
      ),
      TargetFocus(
        identify: "profile",
        keyTarget: _profileKey,
        shape: ShapeLightFocus.Circle,
        contents: [
          _content(
            text: tr.translate('tutorial_profile'),
            onNext: () {},
            isLast: true,
          ),
        ],
      ),
    ];
  }

  TargetContent _content({
    required String text,
    required VoidCallback onNext,
    bool isLast = false,
  }) {
    final tr = AppLocalizations.of(context)!;

    return TargetContent(
      align: ContentAlign.top,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  onNext();
                  _tutorialCoachMark.next();
                },
                child: Text(
                  isLast
                      ? tr.translate('tutorial_done')
                      : tr.translate('tutorial_next'),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
          setState(() => _currentIndex = index);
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
            onTap: _goToTab,
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: Colors.grey.shade600,
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            itemPadding:
            EdgeInsets.symmetric(horizontal: 17.w, vertical: 10.h),
            curve: Curves.easeInOut,
            items: [
              SalomonBottomBarItem(
                icon: Icon(Icons.home, size: 24.sp, key: _homeKey),
                title: Text(
                  AppLocalizations.of(context)!.translate('home'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.explore, size: 24.sp, key: _exploreKey),
                title: Text(
                  AppLocalizations.of(context)!.translate('explore'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.chat, size: 24.sp, key: _chatKey),
                title: Text(
                  AppLocalizations.of(context)!.translate('chat'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              SalomonBottomBarItem(
                icon: Icon(Icons.person, size: 24.sp, key: _profileKey),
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
