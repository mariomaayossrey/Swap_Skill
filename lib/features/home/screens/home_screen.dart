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
import 'package:swapskill/features/chat/screens/chat_list_screen.dart' as chat;
import 'package:swapskill/features/profile/screens/profile_screen.dart' as profile;
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';

import '../../auth/models/user_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1000;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
                width: 80,
                height: 80,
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
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                AppLocalizations.of(context)!.translate('preparing_experience'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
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
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  double _bottomNavOpacity = 1.0;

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
    const _HomeContent(),
    const explore.ExploreScreen(),
    const chat.ChatListScreen(),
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

    return AnimatedOpacity(
      opacity: _bottomNavOpacity,
      duration: 300.ms,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth > 600;
          final bottomPadding = MediaQuery.of(context).padding.bottom;

          return Container(
            margin: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomPadding),
            height: isTablet ? 85 : 75,
            decoration: BoxDecoration(
              color: isDarkMode
                  ? AppColors.darkCard.withOpacity(0.95)
                  : Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: isDarkMode
                      ? Colors.black.withOpacity(0.3)
                      : AppColors.primaryColor.withOpacity(0.2),
                  blurRadius: 25,
                  spreadRadius: 2,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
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
                  isTablet: isTablet,
                  isDarkMode: isDarkMode,
                ),
                _buildEnhancedNavItem(
                  context: context,
                  index: 1,
                  icon: Icons.explore_rounded,
                  labelKey: 'explore',
                  isActive: _currentIndex == 1,
                  isTablet: isTablet,
                  isDarkMode: isDarkMode,
                ),
                _buildEnhancedNavItem(
                  context: context,
                  index: 2,
                  icon: Icons.chat_bubble_rounded,
                  labelKey: 'chat',
                  isActive: _currentIndex == 2,
                  isTablet: isTablet,
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String labelKey,
    required bool isActive,
    required bool isTablet,
    required bool isDarkMode,
  }) {
    final label = AppLocalizations.of(context)!.translate(labelKey);

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 22 : 18,
          vertical: isTablet ? 14 : 10,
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
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.4)
                  : AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 15,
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
              size: isTablet ? 26 : 22,
              color: isActive
                  ? Colors.white
                  : (isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey.shade600),
            ),
            if (isActive) ...[
              SizedBox(width: isTablet ? 8 : 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 14 : 12,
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

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
                width: 80,
                height: 80,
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
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                AppLocalizations.of(context)!.translate('loading_profile'),
                style: TextStyle(
                  color: isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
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

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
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
                    size: 50,
                  ),
                ).animate().shake(duration: 600.ms),
                const SizedBox(height: 30),
                Text(
                  AppLocalizations.of(context)!.translate('error_title'),
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.white70,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        context.read<HomeCubit>().fetchUserData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? AppColors.darkCard : Colors.white,
                        foregroundColor: isDarkMode ? Colors.white : AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('try_again'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 15),
                    TextButton(
                      onPressed: () {
                        // Add support or help functionality
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: isDarkMode ? AppColors.darkText : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                      ),
                      child: Text(AppLocalizations.of(context)!.translate('get_help')),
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

  bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1000;

  // UPDATED: Get profile image with base64 priority (same as profile screen)
  ImageProvider? _getProfileImage(dynamic user) {
    // Priority 1: Base64 image from database
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        print('🖼️ [Home] Loading profile image from base64 (length: ${user.profileImageBase64!.length})');
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ [Home] Error decoding base64 image: $e');
        // Fall back to URL if base64 fails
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

    // Priority 3: Default asset image
    print('🖼️ [Home] Using default profile image');
    return const AssetImage('assets/images/profile.png');
  }

  // UPDATED: Profile image widget with base64 support
  Widget _buildEnhancedProfileImage({double? size}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final radius = size ?? (isTablet ? 85.0 : 65.0);

    final imageProvider = _getProfileImage(widget.user);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: radius - 5,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: imageProvider,
          child: imageProvider == const AssetImage('assets/images/profile.png')
              ? Icon(Icons.person,
              size: isTablet ? 70 : 50, color: Colors.grey)
              : null,
        ),
      ),
    );
  }

  // UPDATED: Profile image with loading state for base64
  Widget _buildEnhancedProfileImageWithLoading({double? size}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final radius = size ?? (isTablet ? 85.0 : 65.0);
    final imageProvider = _getProfileImage(widget.user);

    // If it's a MemoryImage (base64), we can show a loading indicator
    if (imageProvider is MemoryImage) {
      return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: radius,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: radius - 5,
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isLargeTablet = screenWidth > 900;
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
              expandedHeight: isTablet ? 120 : 100,
              floating: false,
              automaticallyImplyLeading: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildEnhancedHeader(parallaxOffset, isTablet, isLargeTablet, isDarkMode),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 30 : 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isLargeTablet ? 1200 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEnhancedWelcomeSection(widget.user.name, isTablet, isLargeTablet, isDarkMode),
                      SizedBox(height: isTablet ? 40 : 30),
                      _buildStatsOverview(isTablet, isDarkMode),
                      SizedBox(height: isTablet ? 40 : 30),
                      _buildEnhancedQuickActions(isTablet, isLargeTablet, isDarkMode),
                      SizedBox(height: isTablet ? 40 : 30),
                      _buildFeaturedSkills(isTablet, isDarkMode),
                      SizedBox(height: isTablet ? 120 : 90),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(double parallaxOffset, bool isTablet, bool isLargeTablet, bool isDarkMode) {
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
            bottom: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: isDarkMode
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 30 : 20,
              vertical: isTablet ? 12 : 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: isTablet ? 50 : 40,
                      height: isTablet ? 50 : 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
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
                    SizedBox(width: isTablet ? 8 : 6),
                    Text(
                      'SwapSkill',
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkText : Colors.white,
                        fontSize: isTablet ? 20 : 16,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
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
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        // UPDATED: Use the base64-enabled profile image
                        child: _buildEnhancedProfileImageWithLoading(
                            size: isTablet ? 28 : 20),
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

  Widget _buildEnhancedWelcomeSection(String userName, bool isTablet, bool isLargeTablet, bool isDarkMode) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 35 : 25),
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
        borderRadius: BorderRadius.circular(isTablet ? 30 : 25),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.4)
                : Colors.purple.withOpacity(0.4),
            blurRadius: 25,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.05 : 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDarkMode ? 0.03 : 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate('welcome_back'),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: isTablet ? 18 : 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
                    SizedBox(height: isTablet ? 8 : 6),
                    Text(
                      '$userName! 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 28 : 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),
                    SizedBox(height: isTablet ? 15 : 12),
                    Text(
                      AppLocalizations.of(context)!.translate('discover_message'),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: isTablet ? 16 : 14,
                        height: 1.4,
                      ),
                    ).animate().slideX(begin: -0.5, duration: 600.ms).fadeIn(),
                    SizedBox(height: isTablet ? 20 : 16),
                  ],
                ),
              ),
              SizedBox(width: isTablet ? 25 : 20),
              Container(
                width: isTablet ? 140 : 100,
                height: isTablet ? 140 : 100,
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
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: isDarkMode ? Colors.white : AppColors.primaryColor,
                  size: 50,
                ),
              ).animate().scale(duration: 800.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(bool isTablet, bool isDarkMode) {
    final connectionsCount = _getConnectionsCount();
    final skillsHaveCount = _countSkills(_getSkillsList(widget.user.skills));
    final skillsWantCount = _countSkills(_getSkillsList(widget.user.skillsWantToLearn));

    final stats = [
      {
        'value': skillsHaveCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_learned'),
        'icon': Icons.check_circle_outline,
        'color': Colors.green
      },
      {
        'value': connectionsCount.toString(),
        'label': AppLocalizations.of(context)!.translate('connections'),
        'icon': Icons.people_alt_rounded,
        'color': Colors.blue
      },
      {
        'value': skillsWantCount.toString(),
        'label': AppLocalizations.of(context)!.translate('skills_want_to_learn'),
        'icon': Icons.school_outlined,
        'color': Colors.orange
      },
      {
        'value': '95%',
        'label': AppLocalizations.of(context)!.translate('profile_complete'),
        'icon': Icons.star_rounded,
        'color': Colors.purple
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('your_progress'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: isTablet ? 22 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: isTablet ? 20 : 15),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isTablet ? 4 : 2,
            crossAxisSpacing: isTablet ? 20 : 15,
            mainAxisSpacing: isTablet ? 20 : 15,
            childAspectRatio: isTablet ? 1.2 : 1.1,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            return _buildStatCard(stats[index], index, isTablet, isDarkMode);
          },
        ),
      ],
    );
  }

  int _getConnectionsCount() {
    try {
      if (widget.user.connections != null && widget.user.connections is List) {
        return (widget.user.connections as List).length;
      } else if (widget.user.friends != null && widget.user.friends is List) {
        return (widget.user.friends as List).length;
      } else if (widget.user.following != null && widget.user.following is List) {
        return (widget.user.following as List).length;
      }
      return 0;
    } catch (e) {
      print('Error getting connections count: $e');
      return 0;
    }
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

  Widget _buildStatCard(Map<String, dynamic> stat, int index, bool isTablet, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 20 : 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isTablet ? 50 : 40,
              height: isTablet ? 50 : 40,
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
                size: isTablet ? 24 : 20,
              ),
            ),
            SizedBox(height: isTablet ? 12 : 8),
            Text(
              stat['value'],
              style: TextStyle(
                color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isTablet ? 6 : 4),
            Text(
              stat['label'],
              style: TextStyle(
                color: isDarkMode
                    ? AppColors.darkText.withOpacity(0.7)
                    : Colors.grey.shade600,
                fontSize: isTablet ? 14 : 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ).animate().scale(delay: (index * 100).ms).fadeIn();
  }

  Widget _buildEnhancedQuickActions(bool isTablet, bool isLargeTablet, bool isDarkMode) {
    final actions = [
      {
        'icon': Icons.people_rounded,
        'title': AppLocalizations.of(context)!.translate('connect'),
        'subtitle': AppLocalizations.of(context)!.translate('meet_people'),
        'color': Colors.lightBlue,
        'gradient': isDarkMode
            ? [Color(0xFF2B6CB0), Color(0xFF3182CE)]
            : [Colors.blue, Colors.lightBlue],
      },
      {
        'icon': Icons.chat_bubble_rounded,
        'title': AppLocalizations.of(context)!.translate('messages'),
        'subtitle': AppLocalizations.of(context)!.translate('chat_now'),
        'color': Colors.green,
        'gradient': isDarkMode
            ? [Color(0xFF276749), Color(0xFF38A169)]
            : [Colors.green, Colors.lightGreen],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('quick_actions'),
          style: TextStyle(
            color: isDarkMode ? AppColors.darkText : Colors.white,
            fontSize: isTablet ? 22 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isLargeTablet ? 4 : (isTablet ? 2 : 2),
            crossAxisSpacing: isTablet ? 20 : 15,
            mainAxisSpacing: isTablet ? 20 : 15,
            childAspectRatio: isTablet ? 1.3 : 1.2,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            return _buildEnhancedActionCard(actions[index], index, isTablet);
          },
        ),
      ],
    );
  }

  Widget _buildEnhancedActionCard(Map<String, dynamic> action, int index, bool isTablet) {
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          context
              .findAncestorStateOfType<__HomeScreenContentState>()
              ?._onItemTapped(1);
        } else if (index == 1) {
          context
              .findAncestorStateOfType<__HomeScreenContentState>()
              ?._onItemTapped(2);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: action['gradient'].cast<Color>(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: action['color'].withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 25 : 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isTablet ? 50 : 40,
                height: isTablet ? 50 : 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action['icon'],
                  color: Colors.white,
                  size: isTablet ? 24 : 20,
                ),
              ),
              SizedBox(height: isTablet ? 15 : 12),
              Text(
                action['title'],
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 18 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isTablet ? 6 : 4),
              Text(
                action['subtitle'],
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: isTablet ? 14 : 12,
                ),
              ),
            ],
          ),
        ),
      ).animate().scale(delay: (index * 150).ms).fadeIn(),
    );
  }

  Widget _buildFeaturedSkills(bool isTablet, bool isDarkMode) {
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
            fontSize: isTablet ? 22 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: isTablet ? 20 : 15),
        ...featuredSkills
            .asMap()
            .entries
            .map((entry) {
          final index = entry.key;
          final skill = entry.value;
          return _buildFeaturedSkillCard(skill, index, isTablet, isDarkMode);
        }).toList(),
      ],
    );
  }

  Widget _buildFeaturedSkillCard(Map<String, dynamic> skill, int index, bool isTablet, bool isDarkMode) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 16 : 12),
      padding: EdgeInsets.all(isTablet ? 25 : 20),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: isTablet ? 60 : 50,
            height: isTablet ? 60 : 50,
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
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.psychology_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          SizedBox(width: isTablet ? 20 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skill['name'],
                  style: TextStyle(
                    color: isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isTablet ? 8 : 6),
                LinearProgressIndicator(
                  value: skill['progress'],
                  backgroundColor: isDarkMode
                      ? AppColors.darkSurface
                      : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor),
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 8,
                ),
                SizedBox(height: isTablet ? 8 : 6),
                Text(
                  '${(skill['progress'] * 100).toInt()}% ${AppLocalizations.of(context)!.translate('complete')} • ${skill['users']} ${AppLocalizations.of(context)!.translate('learners')}',
                  style: TextStyle(
                    color: isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.grey.shade600,
                    fontSize: isTablet ? 14 : 12,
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