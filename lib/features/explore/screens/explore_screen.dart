import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/widgets/search_filter_section.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import 'friendrequestsscreen.dart';
import 'user_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _isRefreshing = false;
  bool _isFirstLoad = true;
  // Keep a local cached pending requests count so the badge doesn't depend on
  // FriendRequestsScreen state. We'll refresh this on init and when returning
  // from the requests screen or when a request is sent/cancelled.
  int _pendingRequestsCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isFirstLoad) {
        try {
          final cubit = context.read<ExploreCubit>();
          // Set current user ID from AuthCubit
          final authState = context.read<AuthCubit>().state;
          if (authState is AuthAuthenticated) {
            cubit.setCurrentUser(authState.user.id);
          }
          cubit.loadUsers();
        } catch (e) {
          print('ExploreCubit not found: $e');
        }
        // load pending requests count on first frame
        _loadPendingRequestsCount();
        _isFirstLoad = false;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      try {
        final cubit = context.read<ExploreCubit>();
        if (cubit.isDataStale) {
          _refreshData(forceRefresh: true);
        }
      } catch (e) {
        print('ExploreCubit not found: $e');
      }
    }
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  Future<void> _refreshData({bool forceRefresh = false}) async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      final cubit = context.read<ExploreCubit>();
      await cubit.loadUsers(forceRefresh: forceRefresh);
    } catch (e) {
      print('Error refreshing: $e');
    }

    setState(() {
      _isRefreshing = false;
    });
  }

  Future<void> _loadPendingRequestsCount() async {
    try {
      final cubit = context.read<ExploreCubit>();
      final count = await cubit.getPendingRequestsCount();
      if (mounted) setState(() => _pendingRequestsCount = count);
    } catch (e) {
      // ignore and keep 0
    }
  }

  // Check for small screens
  bool get _isSmallScreen => 1.sw < 400;

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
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
            padding: EdgeInsets.symmetric(horizontal: screenSize ? 40.w : 80.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: screenSize ? 60.w : 80.w,
                  height: screenSize ? 60.w : 80.w,
                  decoration: BoxDecoration(
                    gradient: themeProvider.isDarkMode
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
                    borderRadius: BorderRadius.circular(screenSize ? 15.r : 20.r),
                    boxShadow: [
                      BoxShadow(
                        color: (themeProvider.isDarkMode
                            ? Colors.white.withOpacity(0.1)
                            : Colors.white.withOpacity(0.3)),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : AppColors.primaryColor,
                    size: screenSize ? 30.w : 40.w,
                  ),
                ).animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                ).scale(duration: 1500.ms, curve: Curves.elasticOut),
                SizedBox(height: screenSize ? 24.h : 32.h),
                Text(
                  AppLocalizations.of(context)!.translate('discovering_people'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: screenSize ? 14.sp : 16.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Tajawal',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenSize ? 12.h : 16.h),
                SizedBox(
                  width: screenSize ? 150.w : 200.w,
                  child: LinearProgressIndicator(
                    backgroundColor: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.8)
                            : Colors.white.withOpacity(0.8)),
                    borderRadius: BorderRadius.circular(screenSize ? 6.r : 8.r),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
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
            padding: EdgeInsets.all(screenSize ? 16.w : 20.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: screenSize ? 80.w : 120.w,
                  height: screenSize ? 80.w : 120.w,
                  decoration: BoxDecoration(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.1)
                        : Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.2)
                          : Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    size: screenSize ? 32.w : 48.w,
                  ),
                ).animate().shake(duration: 600.ms),
                SizedBox(height: screenSize ? 24.h : 32.h),
                Text(
                  AppLocalizations.of(context)!.translate('connection_issue'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: screenSize ? 18.sp : 20.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenSize ? 12.h : 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenSize ? 20.w : 40.w),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white70,
                      fontSize: screenSize ? 12.sp : 14.sp,
                      fontFamily: 'Tajawal',
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenSize ? 24.h : 32.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        try {
                          final cubit = context.read<ExploreCubit>();
                          cubit.loadUsers(forceRefresh: true);
                        } catch (e) {
                          print('ExploreCubit not found: $e');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.isDarkMode
                            ? AppColors.darkCard
                            : Colors.white,
                        foregroundColor: themeProvider.isDarkMode
                            ? AppColors.darkText
                            : AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: screenSize ? 24.w : 32.w,
                          vertical: screenSize ? 12.h : 16.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('try_again'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: screenSize ? 12.sp : 14.sp,
                          fontFamily: 'Tajawal',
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

  Widget _buildEnhancedEmptyState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenSize ? 24.w : 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: screenSize ? 100.w : 160.w,
              height: screenSize ? 100.w : 160.w,
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.1)
                    : Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.2)
                      : Colors.white.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.people_outline_rounded,
                color: themeProvider.isDarkMode
                    ? AppColors.darkText
                    : Colors.white,
                size: screenSize ? 40.w : 60.w,
              ),
            ).animate().scale(duration: 800.ms),
            SizedBox(height: screenSize ? 24.h : 32.h),
            Text(
              AppLocalizations.of(context)!.translate('no_users_found'),
              style: TextStyle(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText
                    : Colors.white,
                fontSize: screenSize ? 18.sp : 20.sp,
                fontWeight: FontWeight.w700,
                fontFamily: 'Tajawal',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenSize ? 12.h : 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenSize ? 8.w : 16.w),
              child: Text(
                AppLocalizations.of(context)!.translate('adjust_search_message'),
                style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.7)
                      : Colors.white70,
                  fontSize: screenSize ? 12.sp : 14.sp,
                  fontFamily: 'Tajawal',
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: screenSize ? 24.h : 32.h),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                try {
                  final cubit = context.read<ExploreCubit>();
                  cubit.clearFilters();
                } catch (e) {
                  print('ExploreCubit not found: $e');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.isDarkMode
                    ? AppColors.darkCard
                    : Colors.white,
                foregroundColor: themeProvider.isDarkMode
                    ? AppColors.darkText
                    : AppColors.primaryColor,
                padding: EdgeInsets.symmetric(
                  horizontal: screenSize ? 24.w : 32.w,
                  vertical: screenSize ? 12.h : 16.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
                ),
                elevation: 5,
              ),
              child: Text(
                AppLocalizations.of(context)!.translate('clear_filters'),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: screenSize ? 12.sp : 14.sp,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final parallaxOffset = _scrollOffset * 0.5;
    final screenSize = _isSmallScreen;

    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [
              AppColors.darkSurface.withOpacity(0.9),
              AppColors.darkBackground.withOpacity(0.7)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.9),
              AppColors.secondaryColor.withOpacity(0.7)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: (themeProvider.isDarkMode
                  ? AppColors.darkSurface.withOpacity(0.3)
                  : AppColors.primaryColor.withOpacity(0.3)),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenSize ? 16.w : 20.w,
              vertical: screenSize ? 12.h : 16.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)!.translate('explore'),
                        style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText
                              : Colors.white,
                          fontSize: screenSize ? 20.sp : 24.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ).animate().fadeIn(duration: 500.ms),
                    ),
                    _buildFriendRequestButtonWithBadge(context),
                  ],
                ),
                SizedBox(height: screenSize ? 16.h : 20.h),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.translate('discover_amazing_people'),
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.9)
                          : Colors.white.withOpacity(0.9),
                      fontSize: screenSize ? 14.sp : 16.sp,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Tajawal',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
                ),
                SizedBox(height: screenSize ? 6.h : 8.h),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.translate('connect_with_skilled'),
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white.withOpacity(0.7),
                      fontSize: screenSize ? 12.sp : 14.sp,
                      fontFamily: 'Tajawal',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFriendRequestButtonWithBadge(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return BlocBuilder<ExploreCubit, ExploreState>(
        builder: (context, state) {
          // Use the locally cached pending count so the badge isn't tightly
          // coupled with the FriendRequestsScreen.
          final pendingCount = _pendingRequestsCount;


          if (pendingCount == 0) {
            return Container(
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.2)
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
                border: Border.all(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.3)
                      : Colors.white.withOpacity(0.3),
                ),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.person_add_alt_1,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : Colors.white,
                ),
                iconSize: screenSize ? 20.w : 24.w,
                tooltip: AppLocalizations.of(context)!.translate(
                    'friend_requests'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FriendRequestsScreen(),
                    ),
                  ).then((_) {
                    // refresh list and the pending count when returning
                    _refreshData(forceRefresh: true);
                    _loadPendingRequestsCount();
                  });
                },
              ).animate().scale(duration: 600.ms),
            );
          }

          else {
            return Badge.count(
              count: pendingCount,
              child: Container(
                decoration: BoxDecoration(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.2)
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
                  border: Border.all(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.3)
                        : Colors.white.withOpacity(0.3),
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.person_add_alt_1,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                  ),
                  iconSize: screenSize ? 20.w : 24.w,
                  tooltip: AppLocalizations.of(context)!.translate(
                      'friend_requests'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FriendRequestsScreen(),
                      ),
                    ).then((_) {
                      // refresh list and the pending count when returning
                      _refreshData(forceRefresh: true);
                      _loadPendingRequestsCount();
                    });
                  },
                ).animate().scale(duration: 600.ms),
              ),);
          }
        }
    );

  }

  Widget _buildRefreshIndicator(Widget child) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return RefreshIndicator(
      onRefresh: () => _refreshData(forceRefresh: true),
      backgroundColor: themeProvider.isDarkMode
          ? AppColors.darkSurface
          : Colors.white,
      color: AppColors.primaryColor,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    // Check if ExploreCubit is available
    try {
      final cubit = BlocProvider.of<ExploreCubit>(context, listen: false);
      if (cubit == null) {
        return _buildCubitNotFoundScreen(context);
      }
    } catch (e) {
      return _buildCubitNotFoundScreen(context);
    }

    return Scaffold(
      backgroundColor:
      themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.8],
          ),
        ),
        child: BlocBuilder<ExploreCubit, ExploreState>(
          builder: (context, state) {
            if (state == null) {
              return _buildEnhancedLoadingState(context);
            }

            if (state is ExploreLoading && !_isRefreshing && _isFirstLoad) {
              return _buildEnhancedLoadingState(context);
            }

            if (state is ExploreError) {
              return _buildEnhancedErrorState(context, state.message);
            }

            return _buildRefreshIndicator(
              CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverAppBar(
                    expandedHeight: _isSmallScreen ? 160.h : 200.h,
                    automaticallyImplyLeading: false,
                    floating: false,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      collapseMode: CollapseMode.pin,
                      background: _buildEnhancedHeader(context),
                    ),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(_isSmallScreen ? 16.w : 20.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkCard
                              : Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(_isSmallScreen ? 20.r : 24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: SearchFilterSection(
                          searchController: _searchController,
                          onSearchChanged: (query) {
                            try {
                              final cubit = context.read<ExploreCubit>();
                              cubit.searchUsers(query);
                            } catch (e) {
                              print('ExploreCubit not found: $e');
                            }
                          },
                          onSkillSelected: (skill) {
                            try {
                              final cubit = context.read<ExploreCubit>();
                              cubit.filterBySkill(skill);
                            } catch (e) {
                              print('ExploreCubit not found: $e');
                            }
                          },
                          onClearFilters: () {
                            _searchController.clear();
                            try {
                              final cubit = context.read<ExploreCubit>();
                              cubit.clearFilters();
                            } catch (e) {
                              print('ExploreCubit not found: $e');
                            }
                          },
                          onLoadSkillMatches: (skills) {
                            try {
                              final cubit = context.read<ExploreCubit>();
                              cubit.loadSkillMatches(skills, forceRefresh: true);
                            } catch (e) {
                              print('ExploreCubit not found: $e');
                            }
                          },
                          onCitySelected: (String p1) {},
                        ),
                      ).animate().scale(duration: 600.ms).fadeIn(),
                    ),
                  ),
                  if (state is ExploreLoaded)
                    _buildUsersList(context, state)
                  else if (state is ExploreLoading && _isRefreshing)
                    const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    const SliverToBoxAdapter(child: SizedBox.shrink()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCubitNotFoundScreen(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: screenSize ? 48.r : 64.r,
                color:
                themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
              ),
              SizedBox(height: screenSize ? 12.h : 16.h),
              Text(
                'ExploreCubit not found',
                style: TextStyle(
                  fontSize: screenSize ? 16.sp : 18.sp,
                  color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  fontFamily: 'Tajawal',
                ),
              ),
              SizedBox(height: screenSize ? 6.h : 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(
                  'Please wrap ExploreScreen with BlocProvider',
                  style: TextStyle(
                    fontSize: screenSize ? 12.sp : 14.sp,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : AppColors.darkBlue.withOpacity(0.7),
                    fontFamily: 'Tajawal',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, ExploreLoaded state) {
    final screenSize = _isSmallScreen;

    try {
      final exploreCubit = context.read<ExploreCubit>();
      final users = exploreCubit.filteredUsers.where((user) =>
      user != null && user.username != null && user.id != null).toList();

      if (users.isEmpty) {
        return SliverFillRemaining(
          child: Padding(
            padding: EdgeInsets.only(bottom: screenSize ? 80.h : 120.h),
            child: _buildEnhancedEmptyState(context),
          ),
        );
      }

      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
          screenSize ? 16.w : 20.w,
          screenSize ? 10.h : 12.h,
          screenSize ? 16.w : 20.w,
          screenSize ? 80.h : 120.h,
        ),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              final user = users[index];
              return Padding(
                padding: EdgeInsets.only(bottom: screenSize ? 12.h : 16.h),
                child: SimplifiedUserCard(user: user),
              ).animate().scale(
                delay: (index * 100).ms,
                duration: 500.ms,
              );
            },
            childCount: users.length,
          ),
        ),
      );
    } catch (e) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
  }
}

class SimplifiedUserCard extends StatefulWidget {
  final dynamic user;

  const SimplifiedUserCard({Key? key, required this.user}) : super(key: key);

  @override
  State<SimplifiedUserCard> createState() => _SimplifiedUserCardState();
}

class _SimplifiedUserCardState extends State<SimplifiedUserCard> {
  late Future<Map<String, bool>> _connectionStatusFuture;
  ImageProvider? _cachedImageProvider;

  bool get _isSmallScreen => 1.sw < 400;

  @override
  void initState() {
    super.initState();
    _connectionStatusFuture = _loadConnectionStatus();
    _cachedImageProvider = _getCachedImageProvider();
  }

  Future<Map<String, bool>> _loadConnectionStatus() async {
    try {
      final exploreCubit = context.read<ExploreCubit>();
      if (exploreCubit == null || widget.user?.id == null) {
        return {
          'isConnected': false,
          'isPending': false,
        };
      }

      final isConnected = await exploreCubit.isConnected(widget.user.id);
      final isPending = await exploreCubit.isRequestPending(widget.user.id);

      return {
        'isConnected': isConnected,
        'isPending': isPending,
      };
    } catch (e) {
      return {
        'isConnected': false,
        'isPending': false,
      };
    }
  }

  ImageProvider? _getCachedImageProvider() {
    try {
      final exploreCubit = context.read<ExploreCubit>();
      return exploreCubit.getCachedImageProvider(widget.user);
    } catch (e) {
      return null;
    }
  }

  void _updateConnectionStatusAfterRequest() {
    setState(() {
      _connectionStatusFuture = Future.value({
        'isConnected': false,
        'isPending': true,
      });
    });
    // also inform the parent ExploreScreen to refresh the pending count
    final parent = context.findAncestorStateOfType<_ExploreScreenState>();
    parent?._loadPendingRequestsCount();
  }

  void _navigateToUserDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailScreen(user: widget.user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final imageProvider = _cachedImageProvider ?? _getCachedImageProvider();
    final screenSize = _isSmallScreen;

    return PopScope(
      canPop: false,
      child: GestureDetector(
        onTap: _navigateToUserDetails,
        child: Container(
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(screenSize ? 12.r : 16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(screenSize ? 12.w : 16.w),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildEnhancedProfileImage(
                      imageProvider: imageProvider,
                      size: screenSize ? 36.w : 48.w,
                    ),
                    SizedBox(width: screenSize ? 12.w : 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user?.username ?? 'Unknown User',
                            style: TextStyle(
                              color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                              fontSize: screenSize ? 13.sp : 14.sp,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Tajawal',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: screenSize ? 2.h : 4.h),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenSize ? 12.h : 16.h),
                FutureBuilder<Map<String, bool>>(
                  future: _connectionStatusFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildLoadingButton(context);
                    }

                    if (snapshot.hasError) {
                      return _buildStatusButton(
                        context,
                        AppLocalizations.of(context)!.translate('error'),
                        Colors.red,
                      );
                    }

                    final data = snapshot.data;
                    if (data == null) {
                      return _buildStatusButton(context, 'Error', Colors.red);
                    }

                    final isConnected = data['isConnected'] ?? false;
                    final isPending = data['isPending'] ?? false;

                    if (isConnected) {
                      return _buildStatusButton(
                        context,
                        AppLocalizations.of(context)!.translate('friends'),
                        Colors.green,
                      );
                    }

                    if (isPending) {
                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatusButton(
                              context,
                              AppLocalizations.of(context)!.translate('pending'),
                              Colors.orange,
                            ),
                          ),
                          SizedBox(width: screenSize ? 8.w : 12.w),
                          SizedBox(
                            height: screenSize ? 40.h : 48.h,
                            child: OutlinedButton(
                              onPressed: () async {
                                final cubit = context.read<ExploreCubit>();
                                try {
                                  await cubit.cancelFriendRequest(widget.user.id);
                                  setState(() {
                                    _connectionStatusFuture = Future.value({
                                      'isConnected': false,
                                      'isPending': false,
                                    });
                                  });
                                  // update parent's pending count as well
                                  final parent = context.findAncestorStateOfType<_ExploreScreenState>();
                                  parent?._loadPendingRequestsCount();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Cancel Order successful'),
                                      backgroundColor: AppColors.primaryColor,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                } catch (e) {
                                  debugPrint('Failed to cancel friend request: $e');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to cancel'),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.red.withOpacity(0.8)),
                                foregroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
                                ),
                              ),
                              child: Text(
                                'Cancel Order',
                                style: TextStyle(
                                  fontSize: screenSize ? 12.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return _buildConnectButton(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedProfileImage(
      {required ImageProvider? imageProvider, double? size}) {
    final radius = size ?? 80.0;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8.w,
            spreadRadius: 1.w,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Icon(
          Icons.person,
          size: radius * 0.6,
          color: Colors.grey.shade400,
        )
            : null,
      ),
    );
  }

  Widget _buildLoadingButton(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenSize = _isSmallScreen;

    return Container(
      width: double.infinity,
      height: screenSize ? 40.h : 48.h,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? AppColors.darkSurface
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
      ),
      child: Center(
        child: SizedBox(
          width: screenSize ? 16.w : 20.w,
          height: screenSize ? 16.w : 20.w,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildStatusButton(BuildContext context, String text, Color color) {
    final screenSize = _isSmallScreen;

    return Container(
      width: double.infinity,
      height: screenSize ? 40.h : 48.h,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: screenSize ? 12.sp : 14.sp,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context) {
    final screenSize = _isSmallScreen;

    return SizedBox(
      width: double.infinity,
      height: screenSize ? 40.h : 48.h,
      child: ElevatedButton(
        onPressed: () async {
          try {
            final cubit = context.read<ExploreCubit>();
            if (cubit != null && widget.user?.id != null) {
              await cubit.sendFriendRequest(widget.user.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        AppLocalizations.of(context)!.translate('friend_request_sent')),
                    backgroundColor: AppColors.primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
                    ),
                  ),
                );
              }

              _updateConnectionStatusAfterRequest();
              // notify the ExploreScreen to refresh its pending count
              final parent = context.findAncestorStateOfType<_ExploreScreenState>();
              parent?._loadPendingRequestsCount();
            }
          } catch (e) {
            print('Error sending friend request: $e');
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    e.toString().replaceAll('Exception: ', ''),
                  ),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
                  ),
                ),
              );
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenSize ? 10.r : 12.r),
          ),
          elevation: 3,
          shadowColor: AppColors.primaryColor.withOpacity(0.3),
        ),
        child: Text(
          AppLocalizations.of(context)!.translate('connect'),
          style: TextStyle(
            fontSize: screenSize ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ),
      ),
    );
  }
}

class NotificationBadge extends StatelessWidget {
  final int count;
  final double size;
  final double? right;
  final double? top;

  const NotificationBadge({
    Key? key,
    required this.count,
    this.size = 16,
    this.right,
    this.top,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: right ?? 0,
      top: top ?? 0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            count > 9 ? '9+' : count.toString(),
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.6,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationDot extends StatelessWidget {
  final double size;
  final double? right;
  final double? top;

  const NotificationDot({
    Key? key,
    this.size = 12,
    this.right,
    this.top,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: right ?? 0,
      top: top ?? 0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}



