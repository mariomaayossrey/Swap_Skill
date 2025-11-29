import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/features/home/cubit/home_cubit.dart';
import 'package:swapskill/features/home/cubit/home_state.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/cubit/auth_state.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/screens/explore_screen.dart' as explore;
import 'package:swapskill/features/profile/screens/settings_screen.dart' as setting;
import 'package:swapskill/features/chat/screens/chat_list_screen.dart' as chat_list;
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/profile/screens/profile_screen.dart' as profile;

import '../widgets/bottom_nav_bar.dart';



class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  double _getMobileWidth(BuildContext context, {double percentage = 1.0}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  double _getMobileHeight(BuildContext context, {double percentage = 0.1}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  double _getMobileFontSize(BuildContext context, {double baseSize = 14}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    // Scale font size based on screen width
    if (screenWidth < 360) return baseSize * 0.9; // Small phones
    if (screenWidth < 400) return baseSize * 0.95; // Medium phones
    return baseSize; // Normal phones
  }

  double _getMobileIconSize(BuildContext context, {double baseSize = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobilePadding(BuildContext context, {double basePadding = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return basePadding * 0.8;
    if (screenWidth < 400) return basePadding * 0.9;
    return basePadding;
  }

  // Get screen dimensions for mobile
  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;

  // Check if it's a small mobile device
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) =>
      MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                height: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.rocket_launch_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: isSmallMobile ? screenWidth * 0.12 : screenWidth * 0.15,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              SizedBox(height: screenHeight * 0.04),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _getMobilePadding(context)),
                child: Text(
                  AppLocalizations.of(context)!.translate('preparing_experience'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: _getMobileFontSize(context, baseSize: 20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              SizedBox(
                width: _getMobileWidth(context, percentage: 0.6),
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (context) =>
            HomeCubit(
              userService: FirebaseUserService(),
              userId: authState.user.id,
            )
              ..fetchUserData(),
            child: const _HomeScreenContent(),
          );
        } else if (authState is AuthUnauthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/login');
          });
        }
        return _buildEnhancedLoadingState(context);
      },
    );
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent();

  @override
  State<_HomeScreenContent> createState() => __HomeScreenContentState();
}

class __HomeScreenContentState extends State<_HomeScreenContent> {
  int _currentIndex = 1;
  final PageController _pageController = PageController(initialPage: 1);
  double _bottomNavOpacity = 1.0;

  // Mobile-optimized responsive methods
  double _getMobileWidth(BuildContext context, {double percentage = 1.0}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  double _getMobileHeight(BuildContext context, {double percentage = 0.1}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  double _getMobileFontSize(BuildContext context, {double baseSize = 14}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobileIconSize(BuildContext context, {double baseSize = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobilePadding(BuildContext context, {double basePadding = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return basePadding * 0.8;
    if (screenWidth < 400) return basePadding * 0.9;
    return basePadding;
  }

  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) =>
      MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
  }

  void _onPageScroll() {
    final page = _pageController.page ?? 1;
    final opacity = 1.0 - (page % 1).abs() * 0.3;
    setState(() {
      _bottomNavOpacity = opacity;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: 400.ms,
      curve: Curves.easeInOutCubic,
    );
  }

  final List<Widget> _pages = [
    const setting.SettingsScreen(),
    const _HomeContent(),
    const explore.ExploreScreen(),
  ];

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<ExploreCubit>().setCurrentUser(authState.user.id);
    }
  }

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                height: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.rocket_launch_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: isSmallMobile ? screenWidth * 0.12 : screenWidth * 0.15,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              SizedBox(height: screenHeight * 0.04),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _getMobilePadding(context)),
                child: Text(
                  AppLocalizations.of(context)!.translate('loading_profile'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: _getMobileFontSize(context, baseSize: 20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              SizedBox(
                width: _getMobileWidth(context, percentage: 0.6),
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(_getMobilePadding(context)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
                  height: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    size: isSmallMobile ? screenWidth * 0.15 : screenWidth * 0.18,
                  ),
                ).animate().shake(duration: 600.ms),
                SizedBox(height: screenHeight * 0.04),
                Text(
                  AppLocalizations.of(context)!.translate('error_title'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: _getMobileFontSize(context, baseSize: 24),
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.02),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: _getMobilePadding(context)),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white70,
                      fontSize: _getMobileFontSize(context, baseSize: 16),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenHeight * 0.04),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        context.read<HomeCubit>().fetchUserData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
                        foregroundColor: isDarkMode ? Colors.white : AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: _getMobilePadding(context, basePadding: 25),
                          vertical: _getMobilePadding(context, basePadding: 14),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('try_again'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: _getMobileFontSize(context, baseSize: 14),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    TextButton(
                      onPressed: () {
                        // Add support or help functionality
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: isDarkMode ? AppColors.darkText : Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: _getMobilePadding(context, basePadding: 20),
                          vertical: _getMobilePadding(context, basePadding: 12),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('get_help'),
                        style: TextStyle(
                          fontSize: _getMobileFontSize(context, baseSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoaded) {
          return Scaffold(
            backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
            body: Stack(
              children: [
                PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _pages,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  // Use the extracted EnhancedBottomNavBar widget
                  child: BottomNavBar(
                    currentIndex: _currentIndex,
                    onItemTapped: _onItemTapped,
                    opacity: _bottomNavOpacity,
                  ),
                ),
              ],
            ),
          );
        } else if (state is HomeError) {
          return _buildEnhancedErrorState(context, state.message);
        } else {
          return _buildEnhancedLoadingState(context);
        }
      },
    );
  }
}


class HomeScreenContent extends StatefulWidget {
  const HomeScreenContent();

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  double _bottomNavOpacity = 1.0;

  // Mobile-optimized responsive methods
  double _getMobileWidth(BuildContext context, {double percentage = 1.0}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  double _getMobileHeight(BuildContext context, {double percentage = 0.1}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  double _getMobileFontSize(BuildContext context, {double baseSize = 14}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobileIconSize(BuildContext context, {double baseSize = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobilePadding(BuildContext context, {double basePadding = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return basePadding * 0.8;
    if (screenWidth < 400) return basePadding * 0.9;
    return basePadding;
  }

  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) =>
      MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
  }

  void _onPageScroll() {
    final page = _pageController.page ?? 0;
    final opacity = 1.0 - (page % 1).abs() * 0.3;
    setState(() {
      _bottomNavOpacity = opacity;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: 400.ms,
      curve: Curves.easeInOutCubic,
    );
  }

  final List<Widget> _pages = [
    const setting.SettingsScreen(),
    const _HomeContent(),
    const explore.ExploreScreen(),
  ];

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<ExploreCubit>().setCurrentUser(authState.user.id);
    }
  }

  Widget _buildEnhancedBottomNav(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return AnimatedOpacity(
      opacity: _bottomNavOpacity,
      duration: 300.ms,
      child: Container(
        margin: EdgeInsets.fromLTRB(
          _getMobilePadding(context, basePadding: 16),
          8,
          _getMobilePadding(context, basePadding: 16),
          16 + MediaQuery.of(context).padding.bottom,
        ),
        height: isSmallMobile ? 65 : 70,
        decoration: BoxDecoration(
          color: isDarkMode
              ? AppColors.darkCard.withOpacity(0.95)
              : Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? AppColors.darkSurface.withOpacity(0.5)
                : Colors.white.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildEnhancedNavItem(
              context: context,
              index: 0,
              icon: Icons.home_rounded,
              labelKey: 'home',
              isActive: _currentIndex == 0,
            ),
            _buildEnhancedNavItem(
              context: context,
              index: 1,
              icon: Icons.explore_rounded,
              labelKey: 'explore',
              isActive: _currentIndex == 1,
            ),
            _buildEnhancedNavItem(
              context: context,
              index: 2,
              icon: Icons.chat_bubble_rounded,
              labelKey: 'chat',
              isActive: _currentIndex == 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String labelKey,
    required bool isActive,
  }) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final isSmallMobile = _isSmallMobile(context);
    final label = AppLocalizations.of(context)!.translate(labelKey);

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSmallMobile ? 14 : 16,
          vertical: isSmallMobile ? 10 : 12,
        ),
        decoration: BoxDecoration(
          gradient: isActive
              ? (isDarkMode
              ? const LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkCard],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ))
              : null,
          borderRadius: BorderRadius.circular(15),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.4)
                  : AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: _getMobileIconSize(context, baseSize: 22),
              color: isActive
                  ? Colors.white
                  : (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey.shade600),
            ),
            if (isActive) ...[
              SizedBox(width: isSmallMobile ? 4 : 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _getMobileFontSize(context, baseSize: 12),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ).animate().scale(
        duration: 300.ms,
        curve: Curves.elasticOut,
      ),
    );
  }

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                height: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.rocket_launch_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: isSmallMobile ? screenWidth * 0.12 : screenWidth * 0.15,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              SizedBox(height: screenHeight * 0.04),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _getMobilePadding(context)),
                child: Text(
                  AppLocalizations.of(context)!.translate('loading_profile'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: _getMobileFontSize(context, baseSize: 20),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              SizedBox(
                width: _getMobileWidth(context, percentage: 0.6),
                child: LinearProgressIndicator(
                  backgroundColor: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDarkMode
                        ? Colors.white.withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(_getMobilePadding(context)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
                  height: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    size: isSmallMobile ? screenWidth * 0.15 : screenWidth * 0.18,
                  ),
                ).animate().shake(duration: 600.ms),
                SizedBox(height: screenHeight * 0.04),
                Text(
                  AppLocalizations.of(context)!.translate('error_title'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: _getMobileFontSize(context, baseSize: 24),
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.02),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: _getMobilePadding(context)),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white70,
                      fontSize: _getMobileFontSize(context, baseSize: 16),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenHeight * 0.04),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        context.read<HomeCubit>().fetchUserData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
                        foregroundColor: isDarkMode ? Colors.white : AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: _getMobilePadding(context, basePadding: 25),
                          vertical: _getMobilePadding(context, basePadding: 14),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('try_again'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: _getMobileFontSize(context, baseSize: 14),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    TextButton(
                      onPressed: () {
                        // Add support or help functionality
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: isDarkMode ? AppColors.darkText : Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: _getMobilePadding(context, basePadding: 20),
                          vertical: _getMobilePadding(context, basePadding: 12),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('get_help'),
                        style: TextStyle(
                          fontSize: _getMobileFontSize(context, baseSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoaded) {
          return Scaffold(
            backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
            body: Stack(
              children: [
                PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _pages,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildEnhancedBottomNav(context),
                ),
              ],
            ),
          );
        } else if (state is HomeError) {
          return _buildEnhancedErrorState(context, state.message);
        } else {
          return _buildEnhancedLoadingState(context);
        }
      },
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => __HomeContentState();
}

class __HomeContentState extends State<_HomeContent> {
  DateTime? _lastRefreshTime;
  bool _isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      onFocusGained: () {
        _refreshDataIfNeeded();
      },
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoaded) {
            return _HomeContentBody(
              user: state.user,
              onRefresh: _refreshData,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _refreshDataIfNeeded() {
    final now = DateTime.now();
    if (!_isRefreshing &&
        (_lastRefreshTime == null ||
            now.difference(_lastRefreshTime!) > const Duration(seconds: 10))) {
      _refreshData();
    }
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    print('🏠 Home page gained focus - refreshing data...');

    try {
      await context.read<HomeCubit>().fetchUserData();
      setState(() {
        _lastRefreshTime = DateTime.now();
      });
      print('✅ Home data refreshed successfully');
    } catch (e) {
      print('❌ Error refreshing home data: $e');
    } finally {
      setState(() {
        _isRefreshing = false;
      });
    }
  }
}

class _HomeContentBody extends StatefulWidget {
  final dynamic user;
  final VoidCallback onRefresh;

  const _HomeContentBody({
    required this.user,
    required this.onRefresh,
  });

  @override
  State<_HomeContentBody> createState() => __HomeContentBodyState();
}

class __HomeContentBodyState extends State<_HomeContentBody> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  // Mobile-optimized responsive methods
  double _getMobileWidth(BuildContext context, {double percentage = 1.0}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  double _getMobileHeight(BuildContext context, {double percentage = 0.1}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  double _getMobileFontSize(BuildContext context, {double baseSize = 14}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobileIconSize(BuildContext context, {double baseSize = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return baseSize * 0.9;
    if (screenWidth < 400) return baseSize * 0.95;
    return baseSize;
  }

  double _getMobilePadding(BuildContext context, {double basePadding = 20}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) return basePadding * 0.8;
    if (screenWidth < 400) return basePadding * 0.9;
    return basePadding;
  }

  double _getScreenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  double _getScreenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) =>
      MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  Future<void> _handleRefresh() async {
    print('🔄 Manual refresh triggered');
    widget.onRefresh();
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ [Home] Error decoding base64 image: $e');
      }
    }

    // Priority 2: URL image (for backward compatibility)
    if (user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty) {
      print('🖼️ [Home] Loading profile image from URL: ${user.profileImageUrl}');
      if (user.profileImageUrl!.contains('/') && !user.profileImageUrl!.startsWith('http')) {
        try {
          final file = File(user.profileImageUrl!);
          if (file.existsSync()) return FileImage(file);
        } catch (_) {
          print('❌ [Home] Error loading local file image');
        }
      } else {
        return NetworkImage(user.profileImageUrl!);
      }
    }
    return null;
  }

  // UPDATED: Profile image widget with base64 support
  Widget _buildEnhancedProfileImage({double? size}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final isSmallMobile = _isSmallMobile(context);

    final radius = size ?? (isSmallMobile ? screenWidth * 0.08 : screenWidth * 0.1);

    final imageProvider = _getProfileImage(widget.user);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          backgroundColor: Colors.white,
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(
            Icons.person,
            size: _getMobileIconSize(context, baseSize: 24),
            color: Colors.grey.shade400,
          )
              : null,
        ),
      ),
    );
  }

  // UPDATED: Profile image with loading state for base64
  Widget _buildEnhancedProfileImageWithLoading({double? size}) {
    final screenWidth = _getScreenWidth(context);
    final isSmallMobile = _isSmallMobile(context);
    final radius = size ?? (isSmallMobile ? screenWidth * 0.08 : screenWidth * 0.1);
    final imageProvider = _getProfileImage(widget.user);

    // If it's a MemoryImage (base64), we can show a loading indicator
    if (imageProvider is MemoryImage) {
      return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    spreadRadius: 1,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: radius,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: radius - 2,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: imageProvider,
                ),
              ),
            ),
          ]
      );
    }

    // For other image types, use the standard widget
    return _buildEnhancedProfileImage(size: size);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);
    final isSmallMobile = _isSmallMobile(context);
    final parallaxOffset = _scrollOffset * 0.5;

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          )
              : LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          ),
        ),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              expandedHeight: isSmallMobile ? 80 : 100,
              floating: false,
              automaticallyImplyLeading: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildEnhancedHeader(parallaxOffset, isSmallMobile, isDarkMode),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(_getMobilePadding(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEnhancedWelcomeSection(widget.user.username, isSmallMobile, isDarkMode),
                    SizedBox(height: _getMobilePadding(context, basePadding: 25)),
                    _buildStatsOverview(isSmallMobile, isDarkMode),
                    SizedBox(height: _getMobilePadding(context, basePadding: 25)),
                    _buildEnhancedQuickActions(isSmallMobile, isDarkMode),
                    SizedBox(height: _getMobilePadding(context, basePadding: 25)),
                    _buildFeaturedSkills(isSmallMobile, isDarkMode),
                    SizedBox(height: _getMobilePadding(context, basePadding: 80)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(double parallaxOffset, bool isSmallMobile, bool isDarkMode) {
    final screenWidth = _getScreenWidth(context);

    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkCard],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [AppColors.primaryColor.withOpacity(0.9), AppColors.secondaryColor.withOpacity(0.7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(25),
          ),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _getMobilePadding(context, basePadding: 16),
              vertical: isSmallMobile ? 8 : 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: isSmallMobile ? screenWidth * 0.1 : screenWidth * 0.12,
                      height: isSmallMobile ? screenWidth * 0.1 : screenWidth * 0.12,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/Logo_removeback.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: isSmallMobile ? 6 : 8),
                    Text(
                      'SwapSkill',
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText : Colors.white,
                        fontSize: _getMobileFontSize(context, baseSize: 16),
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 500.ms),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const profile.ProfileScreen()),
                    );
                  },
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: _buildEnhancedProfileImageWithLoading(
                            size: isSmallMobile ? screenWidth * 0.05 : screenWidth * 0.06),
                      ),
                    ],
                  ).animate().scale(duration: 600.ms),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedWelcomeSection(String userName, bool isSmallMobile, bool isDarkMode) {
    final screenWidth = _getScreenWidth(context);

    return Container(
      width: screenWidth,
      padding: EdgeInsets.all(_getMobilePadding(context, basePadding: 20)),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? const LinearGradient(
          colors: [Color(0xFF2D3748), Color(0xFF4A5568)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.purple.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -15,
            child: Container(
              width: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
              height: isSmallMobile ? screenWidth * 0.3 : screenWidth * 0.35,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.05 : 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -20,
            child: Container(
              width: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
              height: isSmallMobile ? screenWidth * 0.25 : screenWidth * 0.3,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.03 : 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.translate('welcome_back'),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: _getMobileFontSize(context, baseSize: 16),
                  fontWeight: FontWeight.w500,
                ),
              ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
              SizedBox(height: isSmallMobile ? 6 : 8),
              Text(
                '$userName! 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _getMobileFontSize(context, baseSize: 22),
                  fontWeight: FontWeight.bold,
                ),
              ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),
              SizedBox(height: isSmallMobile ? 10 : 12),
              Text(
                AppLocalizations.of(context)!.translate('discover_message'),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: _getMobileFontSize(context, baseSize: 14),
                  height: 1.4,
                ),
              ).animate().slideX(begin: -0.5, duration: 600.ms).fadeIn(),
              SizedBox(height: isSmallMobile ? 15 : 18),
              Container(
                width: screenWidth * 0.25,
                height: screenWidth * 0.25,
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: _getMobileIconSize(context, baseSize: 40),
                ),
              ).animate().scale(duration: 800.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(bool isSmallMobile, bool isDarkMode) {
    final skillsHaveCount = _countSkills(_getSkillsList(widget.user.skillsList));
    final skillsWantCount = _countSkills(_getSkillsList(widget.user.skillsWantToLearn));

    final stats = [
      {
        'value': skillsHaveCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_learned'),
        'icon': Icons.check_circle_outline,
        'color': Colors.green
      },

      {
        'value': skillsWantCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_want_to_learn'),
        'icon': Icons.school_outlined,
        'color': Colors.orange
      },

    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('your_progress'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: _getMobileFontSize(context, baseSize: 18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _getMobilePadding(context, basePadding: 15)),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: _getMobilePadding(context, basePadding: 12),
            mainAxisSpacing: _getMobilePadding(context, basePadding: 12),
            childAspectRatio: isSmallMobile ? 1.1 : 1.2,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            return _buildStatCard(stats[index], index, isSmallMobile, isDarkMode);
          },
        ),
      ],
    );
  }



  List<String> _getSkillsList(dynamic skillsData) {
    if (skillsData == null) {
      return [];
    } else if (skillsData is List<String>) {
      return skillsData;
    } else if (skillsData is String) {
      if (skillsData.isNotEmpty) {
        return skillsData.split(',').map((skill) => skill.trim()).toList();
      } else {
        return [];
      }
    } else if (skillsData is List) {
      return skillsData.map((item) => item.toString()).toList().cast<String>();
    } else {
      return [];
    }
  }

  int _countSkills(List<String> skills) {
    if (skills.isEmpty) return 0;
    return skills.length;
  }

  Widget _buildStatCard(Map<String, dynamic> stat, int index, bool isSmallMobile, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(_getMobilePadding(context, basePadding: 12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: isSmallMobile ? 30 : 35,
              height: isSmallMobile ? 30 : 35,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    stat['color'].withOpacity(0.2),
                    stat['color'].withOpacity(0.4)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                stat['icon'],
                color: stat['color'],
                size: _getMobileIconSize(context, baseSize: 16),
              ),
            ),
            SizedBox(height: isSmallMobile ? 4 : 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat['value'],
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  fontSize: _getMobileFontSize(context, baseSize: 16),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: isSmallMobile ? 2 : 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat['label'],
                style: TextStyle(
                  color: isDarkMode
                      ? AppColors.darkText.withOpacity(0.7)
                      : Colors.grey.shade600,
                  fontSize: _getMobileFontSize(context, baseSize: 10),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(delay: (index * 100).ms).fadeIn();
  }

  // Update the _buildEnhancedQuickActions method
  Widget _buildEnhancedQuickActions(bool isSmallMobile, bool isDarkMode) {
    final screenWidth = _getScreenWidth(context);
    final screenHeight = _getScreenHeight(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('quick_actions'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: _getMobileFontSize(context, baseSize: 18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _getMobilePadding(context, basePadding: 15)),

        // Row with two containers side by side
        Row(
          children: [

            Expanded(
              child: _buildQuickActionContainer(
                context: context,
                title: AppLocalizations.of(context)!.translate('messages'),
                subtitle: AppLocalizations.of(context)!.translate('chat_now'),
                icon: Icons.chat_bubble_rounded,
                color: Colors.green,
                gradient: isDarkMode
                    ? [Color(0xFF276749), Color(0xFF38A169)]
                    : [Colors.green, Colors.lightGreen],
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => chat_list.ChatListScreen(),));
                },
                isSmallMobile: isSmallMobile,
                isDarkMode: isDarkMode,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionContainer({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<Color> gradient,
    required VoidCallback onTap,
    required bool isSmallMobile,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isSmallMobile ? 100 : 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(_getMobilePadding(context, basePadding: 16)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: isSmallMobile ? 40 : 45,
                height: isSmallMobile ? 40 : 45,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: _getMobileIconSize(context, baseSize: 20),
                ),
              ),
              SizedBox(height: _getMobilePadding(context, basePadding: 8)),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _getMobileFontSize(context, baseSize: 14),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: _getMobileFontSize(context, baseSize: 10),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ).animate().scale(duration: 300.ms).fadeIn(),
    );
  }


  Widget _buildFeaturedSkills(bool isSmallMobile, bool isDarkMode) {
    final featuredSkills = [
      {'name': 'Flutter Development', 'progress': 0.75, 'users': 234},
      {'name': 'UI/UX Design', 'progress': 0.60, 'users': 189},
      {'name': 'Digital Marketing', 'progress': 0.45, 'users': 156},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('featured_skills'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: _getMobileFontSize(context, baseSize: 18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _getMobilePadding(context, basePadding: 15)),
        ...featuredSkills
            .asMap()
            .entries
            .map((entry) {
          final index = entry.key;
          final skill = entry.value;
          return _buildFeaturedSkillCard(skill, index, isSmallMobile, isDarkMode);
        }).toList(),
      ],
    );
  }

  Widget _buildFeaturedSkillCard(Map<String, dynamic> skill, int index, bool isSmallMobile, bool isDarkMode) {
    return Container(
      margin: EdgeInsets.only(bottom: _getMobilePadding(context, basePadding: 12)),
      padding: EdgeInsets.all(_getMobilePadding(context, basePadding: 16)),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: isSmallMobile ? 45 : 50,
            height: isSmallMobile ? 45 : 50,
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? const LinearGradient(
                colors: [AppColors.darkSurface, AppColors.darkCard],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : const LinearGradient(
                colors: [AppColors.primaryColor, AppColors.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.psychology_rounded,
              color: Colors.white,
              size: _getMobileIconSize(context, baseSize: 24),
            ),
          ),
          SizedBox(width: _getMobilePadding(context, basePadding: 12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill['name'],
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontSize: _getMobileFontSize(context, baseSize: 16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: skill['progress'],
                  backgroundColor: isDarkMode
                      ? AppColors.darkSurface
                      : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor),
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 6,
                ),
                SizedBox(height: 6),
                Text(
                  '${(skill['progress'] * 100).toInt()}% ${AppLocalizations.of(context)!.translate('complete')} • ${skill['users']} ${AppLocalizations.of(context)!.translate('learners')}',
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.grey.shade600,
                    fontSize: _getMobileFontSize(context, baseSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(
      begin: 0.5,
      delay: (index * 200).ms,
    ).fadeIn();
  }

  void _searchByCategory(String category) {
    print('🔍 ${AppLocalizations.of(context)?.translate('search_users')}: $category');
  }
}

class SkillCategory {
  final String name;
  final IconData icon;
  final Color color;

  SkillCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}