import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_detector/focus_detector.dart';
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
        return _buildEnhancedLoadingState();
      },
    );
  }

  Widget _buildEnhancedLoadingState() {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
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
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              const Text(
                'Preparing Your Experience',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8)),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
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

  // Use prefixed imports to avoid conflicts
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
    final authState = context
        .read<AuthCubit>()
        .state;
    if (authState is AuthAuthenticated) {
      context.read<ExploreCubit>().setCurrentUser(authState.user.id);
    }
  }

  Widget _buildEnhancedBottomNav() {
    return AnimatedOpacity(
      opacity: _bottomNavOpacity,
      duration: 300.ms,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth > 600;
          final bottomPadding = MediaQuery
              .of(context)
              .padding
              .bottom;

          return Container(
            margin: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomPadding),
            height: isTablet ? 85 : 75,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.2),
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
                color: Colors.white.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEnhancedNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isActive: _currentIndex == 0,
                  isTablet: isTablet,
                ),
                _buildEnhancedNavItem(
                  index: 1,
                  icon: Icons.explore_rounded,
                  label: 'Explore',
                  isActive: _currentIndex == 1,
                  isTablet: isTablet,
                ),
                _buildEnhancedNavItem(
                  index: 2,
                  icon: Icons.chat_bubble_rounded,
                  label: 'Chat',
                  isActive: _currentIndex == 2,
                  isTablet: isTablet,
                ),

              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isTablet,
  }) {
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
          gradient: isActive ? const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive ? [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: isTablet ? 26 : 22,
              color: isActive ? Colors.white : Colors.grey.shade600,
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

  Widget _buildEnhancedLoadingState() {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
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
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              const Text(
                'Loading Your Profile...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8)),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(String message) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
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
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withOpacity(0.2), width: 2),
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                ).animate().shake(duration: 600.ms),
                const SizedBox(height: 30),
                const Text(
                  'Oops! Something Went Wrong',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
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
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        'Try Again',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 15),
                    TextButton(
                      onPressed: () {
                        // Add support or help functionality
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 25, vertical: 15),
                      ),
                      child: const Text('Get Help'),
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
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoaded) {
          return Scaffold(
            backgroundColor: Colors.white,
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
                  child: _buildEnhancedBottomNav(),
                ),
              ],
            ),
          );
        } else if (state is HomeError) {
          return _buildEnhancedErrorState(state.message);
        } else {
          return _buildEnhancedLoadingState();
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

    // Only refresh if:
    // 1. We're not already refreshing
    // 2. It's been more than 10 seconds since last refresh
    // 3. Or if we don't have a last refresh time (first load)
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final isTablet = screenWidth > 600;
    final isLargeTablet = screenWidth > 900;

    final parallaxOffset = _scrollOffset * 0.5;

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          ),
        ),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Enhanced Header with Parallax - Made smaller
            SliverAppBar(
              expandedHeight: isTablet ? 120 : 100,
              // Reduced height
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildEnhancedHeader(
                    parallaxOffset, isTablet, isLargeTablet),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),

            // Main Content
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
                      // Enhanced Welcome Section
                      _buildEnhancedWelcomeSection(
                          widget.user.name, isTablet, isLargeTablet),

                      SizedBox(height: isTablet ? 40 : 30),

                      // Stats Overview with dynamic connections and skills
                      _buildStatsOverview(isTablet),

                      SizedBox(height: isTablet ? 40 : 30),

                      // Quick Actions
                      _buildEnhancedQuickActions(isTablet, isLargeTablet),

                      SizedBox(height: isTablet ? 40 : 30),

                      // Featured Skills
                      _buildFeaturedSkills(isTablet),

                      // Bottom spacing for navigation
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

  Widget _buildEnhancedHeader(double parallaxOffset, bool isTablet,
      bool isLargeTablet) {
    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.9),
              AppColors.secondaryColor.withOpacity(0.7)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 30 : 20,
              vertical: isTablet ? 12 : 10, // Reduced vertical padding
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Enhanced Logo Section - Made more compact
                Row(
                  children: [
                    Container(
                      width: isTablet ? 50 : 40, // Smaller logo
                      height: isTablet ? 50 : 40, // Smaller logo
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
                    SizedBox(width: isTablet ? 8 : 6), // Reduced spacing
                    Text(
                      'SwapSkill',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 20 : 16, // Smaller font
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

                // Enhanced User Profile with Badges - Made smaller
                GestureDetector(

                  onTap:(){ Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const profile.ProfileScreen()),
                  );},
                  child:
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1.5), // Reduced padding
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
                        child: _buildEnhancedProfileImage(widget.user
                            .profileImageUrl,
                            size: isTablet ? 28 : 20), // Smaller profile image
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: isTablet ? 14 : 10, // Smaller badge
                          height: isTablet ? 14 : 10, // Smaller badge

                        ),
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

  Widget _buildEnhancedWelcomeSection(String userName, bool isTablet,
      bool isLargeTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 35 : 25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isTablet ? 30 : 25),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.4),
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
                color: Colors.white.withOpacity(0.1),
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
                color: Colors.white.withOpacity(0.05),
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
                      'Welcome Back,',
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
                      'Your learning journey continues. Discover new skills and connect with amazing people today!',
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
                  gradient: const LinearGradient(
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
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primaryColor,
                  size: 50,
                ),
              ).animate().scale(duration: 800.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(bool isTablet) {
    // Get dynamic connections count from user data
    final connectionsCount = _getConnectionsCount();
    // Get skills counts using the same logic as profile page
    final skillsHaveCount = _countSkills(_getSkillsList(widget.user.skills));
    final skillsWantCount = _countSkills(
        _getSkillsList(widget.user.skillsWantToLearn));

    final stats = [
      {
        'value': skillsHaveCount.toString(),
        'label': 'Skills Learned',
        'icon': Icons.check_circle_outline,
        'color': Colors.green
      },
      {
        'value': connectionsCount.toString(),
        'label': 'Connections',
        'icon': Icons.people_alt_rounded,
        'color': Colors.blue
      },
      {
        'value': skillsWantCount.toString(),
        'label': 'Skills Want to Learn',
        'icon': Icons.school_outlined,
        'color': Colors.orange
      },
      {
        'value': '95%',
        'label': 'Profile Complete',
        'icon': Icons.star_rounded,
        'color': Colors.purple
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Progress',
          style: TextStyle(
            color: Colors.white,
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
            return _buildStatCard(stats[index], index, isTablet);
          },
        ),
      ],
    );
  }

  // Method to get dynamic connections count
  int _getConnectionsCount() {
    try {
      // Assuming the user data has a 'connections' or 'friends' field
      // You might need to adjust this based on your actual data structure
      if (widget.user.connections != null && widget.user.connections is List) {
        return (widget.user.connections as List).length;
      } else if (widget.user.friends != null && widget.user.friends is List) {
        return (widget.user.friends as List).length;
      } else
      if (widget.user.following != null && widget.user.following is List) {
        return (widget.user.following as List).length;
      }

      // If no connections data is found, return a default value
      // You might want to fetch this from your backend service
      return 0;
    } catch (e) {
      print('Error getting connections count: $e');
      return 0;
    }
  }

  // FIXED: Method to handle both String and List<String> for skills
  List<String> _getSkillsList(dynamic skillsData) {
    if (skillsData == null) {
      return [];
    } else if (skillsData is List<String>) {
      return skillsData;
    } else if (skillsData is String) {
      // If skills is a string, try to parse it as a comma-separated list
      if (skillsData.isNotEmpty) {
        return skillsData.split(',').map((skill) => skill.trim()).toList();
      } else {
        return [];
      }
    } else if (skillsData is List) {
      // Handle generic list case
      return skillsData.map((item) => item.toString()).toList().cast<String>();
    } else {
      return [];
    }
  }

  // Method to count skills - same logic as profile page
  int _countSkills(List<String> skills) {
    if (skills.isEmpty) return 0;
    return skills.length;
  }

  Widget _buildStatCard(Map<String, dynamic> stat, int index, bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
                color: AppColors.darkBlue,
                fontSize: isTablet ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isTablet ? 6 : 4),
            Text(
              stat['label'],
              style: TextStyle(
                color: Colors.grey.shade600,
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

  Widget _buildEnhancedQuickActions(bool isTablet, bool isLargeTablet) {
    final actions = [
      {
        'icon': Icons.people_rounded,
        'title': 'Connect',
        'subtitle': 'Meet People',
        'color': Colors.lightBlue,
        'gradient': [Colors.blue, Colors.lightBlue],
      },
      {
        'icon': Icons.chat_bubble_rounded,
        'title': 'Messages',
        'subtitle': 'Chat Now',
        'color': Colors.green,
        'gradient': [Colors.green, Colors.lightGreen],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            color: Colors.white,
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

  Widget _buildEnhancedActionCard(Map<String, dynamic> action, int index,
      bool isTablet) {
    return GestureDetector(
      onTap: () {
        // Handle action tap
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

  Widget _buildFeaturedSkills(bool isTablet) {
    final featuredSkills = [
      {'name': 'Flutter Development', 'progress': 0.75, 'users': 234},
      {'name': 'UI/UX Design', 'progress': 0.60, 'users': 189},
      {'name': 'Digital Marketing', 'progress': 0.45, 'users': 156},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Featured Skills',
          style: TextStyle(
            color: Colors.white,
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
          return _buildFeaturedSkillCard(skill, index, isTablet);
        }).toList(),
      ],
    );
  }

  Widget _buildFeaturedSkillCard(Map<String, dynamic> skill, int index,
      bool isTablet) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 16 : 12),
      padding: EdgeInsets.all(isTablet ? 25 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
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
              gradient: const LinearGradient(
                colors: [AppColors.primaryColor, AppColors.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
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
                    color: AppColors.darkBlue,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isTablet ? 8 : 6),
                LinearProgressIndicator(
                  value: skill['progress'],
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor),
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 8,
                ),
                SizedBox(height: isTablet ? 8 : 6),
                Text(
                  '${(skill['progress'] * 100)
                      .toInt()}% Complete • ${skill['users']} learners',
                  style: TextStyle(
                    color: Colors.grey.shade600,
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

  Widget _buildEnhancedProfileImage(String? profileImageUrl,
      {double size = 20}) {
    final imageProvider = _getProfileImage(profileImageUrl);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: size,
        backgroundColor: Colors.white,
        child: imageProvider != null
            ? CircleAvatar(
          radius: size - 2,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: imageProvider,
        )
            : Container(
          width: (size - 2) * 2,
          height: (size - 2) * 2,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person, color: Colors.white, size: size),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      if (profileImageUrl.contains('/') &&
          !profileImageUrl.startsWith('http')) {
        try {
          final file = File(profileImageUrl);
          if (file.existsSync() && file
              .statSync()
              .type == FileSystemEntityType.file) {
            return FileImage(file);
          } else {
            print(
                'Local profile image file not found or is directory: $profileImageUrl');
            return null;
          }
        } catch (e) {
          print('Error loading local profile image: $e');
          return null;
        }
      } else if (profileImageUrl.startsWith('http')) {
        return NetworkImage(profileImageUrl);
      }
    }
    return null;
  }

  void _searchByCategory(String category) {
    print('🔍 Searching for users with skill: $category');
    // Implement search functionality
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