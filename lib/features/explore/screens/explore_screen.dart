// ignore_for_file: deprecated_member_use, unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../auth/models/user_model.dart';
import 'friendrequestsscreen.dart';
import 'user_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final PageController _pageController = PageController();
  double _scrollOffset = 0.0;
  bool _isRefreshing = false;
  bool _isFirstLoad = true;
  int _pendingRequestsCount = 0;
  int _currentPage = 1;
  int _itemsPerPage = 10;
  int _totalPages = 1;
  late AnimationController _headerAnimationController;
  late Animation<double> _headerElevationAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);

    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _headerElevationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _headerAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isFirstLoad) {
        try {
          final cubit = context.read<ExploreCubit>();
          final authState = context.read<AuthCubit>().state;
          if (authState is AuthAuthenticated) {
            cubit.setCurrentUser(authState.user.id);
          }
          cubit.loadUsers();
        } catch (e) {
          print('ExploreCubit not found: $e');
        }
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
    _pageController.dispose();
    _headerAnimationController.dispose();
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

    // Animate header shadow based on scroll
    if (_scrollController.offset > 50 && !_headerAnimationController.isCompleted) {
      _headerAnimationController.forward();
    } else if (_scrollController.offset <= 50 && _headerAnimationController.isDismissed) {
      _headerAnimationController.reverse();
    }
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

  void _goToPage(int page) {
    setState(() {
      _currentPage = page;
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  List<dynamic> _getPaginatedUsers(List<dynamic> allUsers) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;
    return allUsers.sublist(
      startIndex,
      endIndex > allUsers.length ? allUsers.length : endIndex,
    );
  }

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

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
            padding: EdgeInsets.symmetric(horizontal: 80.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100.w,
                  height: 100.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        themeProvider.isDarkMode
                            ? AppColors.darkCard.withOpacity(0.8)
                            : Colors.white.withOpacity(0.8),
                        themeProvider.isDarkMode
                            ? AppColors.darkSurface.withOpacity(0.6)
                            : Colors.white.withOpacity(0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25.r),
                    boxShadow: [
                      BoxShadow(
                        color: (themeProvider.isDarkMode
                            ? Colors.white.withOpacity(0.1)
                            : AppColors.primaryColor.withOpacity(0.2))
                            .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : AppColors.primaryColor,
                    size: 48.w,
                  ),
                )
                    .animate(
                  onPlay: (controller) =>
                      controller.repeat(reverse: true),
                )
                    .scale(
                  duration: 1800.ms,
                  curve: Curves.elasticOut,
                )
                    .shimmer(
                  delay: 500.ms,
                  duration: 2000.ms,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
                ),
                SizedBox(height: 40.h),
                Text(
                  AppLocalizations.of(context)!.translate('discovering_people'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: 0.2, end: 0),
                SizedBox(height: 16.h),
                SizedBox(
                  width: 250.w,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: LinearProgressIndicator(
                      minHeight: 12.h,
                      backgroundColor: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.15)
                          : Colors.white.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.8)
                            : Colors.white.withOpacity(0.8),
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms)
              ]
                  .animate(interval: 100.ms)
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.1, end: 0),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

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
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140.w,
                  height: 140.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.1)
                            : Colors.white.withOpacity(0.1),
                        themeProvider.isDarkMode
                            ? AppColors.darkSurface.withOpacity(0.05)
                            : Colors.white.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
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
                    size: 60.w,
                  ),
                )
                    .animate()
                    .shimmer(
                  delay: 300.ms,
                  duration: 1500.ms,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.1)
                      : Colors.white.withOpacity(0.2),
                )
                    .shake(
                  duration: 800.ms,
                  curve: Curves.elasticOut,
                ),
                SizedBox(height: 40.h),
                Text(
                  AppLocalizations.of(context)!.translate('connection_issue'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal',
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: 0.2, end: 0),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white70,
                      fontSize: 16.sp,
                      fontFamily: 'Tajawal',
                      height: 1.6,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .slideY(begin: 0.1, end: 0),
                SizedBox(height: 40.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: (themeProvider.isDarkMode
                                ? AppColors.darkText
                                : AppColors.primaryColor)
                                .withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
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
                            horizontal: 40.w,
                            vertical: 18.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh_rounded, size: 20.w),
                            SizedBox(width: 12.w),
                            Text(
                              AppLocalizations.of(context)!
                                  .translate('try_again'),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(delay: 600.ms)
              ]
                  .animate(interval: 100.ms)
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.1, end: 0),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final parallaxOffset = _scrollOffset * 0.5;

    return AnimatedBuilder(
      animation: _headerElevationAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, parallaxOffset * 0.3),
          child: Container(
            decoration: BoxDecoration(
              gradient: themeProvider.isDarkMode
                  ? LinearGradient(
                colors: [
                  AppColors.darkSurface.withOpacity(0.95),
                  AppColors.darkBackground.withOpacity(0.8),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
                  : LinearGradient(
                colors: [
                  AppColors.primaryColor.withOpacity(0.95),
                  AppColors.secondaryColor.withOpacity(0.8),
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
                      ? AppColors.darkSurface
                      : AppColors.primaryColor)
                      .withOpacity(0.3 * _headerElevationAnimation.value),
                  blurRadius: 20 * _headerElevationAnimation.value,
                  offset: Offset(0, 10 * _headerElevationAnimation.value),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 20.h,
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
                              fontSize: 28.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                              letterSpacing: 0.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ).animate().fadeIn(duration: 500.ms).slideX(
                              begin: -0.2, end: 0),
                        ),
                        _buildFriendRequestButtonWithBadge(context),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)!
                            .translate('discover_amazing_people'),
                        style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.95)
                              : Colors.white.withOpacity(0.95),
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Tajawal',
                          letterSpacing: 0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),
                    ),
                    SizedBox(height: 8.h),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)!
                            .translate('connect_with_skilled'),
                        style: TextStyle(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.8)
                              : Colors.white.withOpacity(0.8),
                          fontSize: 16.sp,
                          fontFamily: 'Tajawal',
                          letterSpacing: 0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),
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

  Widget _buildFriendRequestButtonWithBadge(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return BlocBuilder<ExploreCubit, ExploreState>(builder: (context, state) {
      final pendingCount = _pendingRequestsCount;

      // Wrap IconButton with badges.Badge.count to show count badge with animation
      final iconButton = IconButton(
        icon: Icon(
          Icons.person_add_alt_1_rounded,
          color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
          size: 26.w,
        ),
        iconSize: 26.w,
        tooltip: AppLocalizations.of(context)!.translate('friend_requests'),
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const FriendRequestsScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
            ),
          ).then((_) {
            _refreshData(forceRefresh: true);
            _loadPendingRequestsCount();
          });
        },
      ).animate().scale(duration: 600.ms, curve: Curves.elasticOut).shimmer(
          delay: 1000.ms,
          duration: 2000.ms,
          color: themeProvider.isDarkMode
              ? AppColors.darkText.withOpacity(0.1)
              : Colors.white.withOpacity(0.2));

      // If no pending requests, return the icon without badge container
      if (pendingCount == 0) {
        return Container(
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode
                ? AppColors.darkText.withOpacity(0.15)
                : Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: themeProvider.isDarkMode
                  ? AppColors.darkText.withOpacity(0.2)
                  : Colors.white.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: iconButton,
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode
              ? AppColors.darkText.withOpacity(0.15)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: themeProvider.isDarkMode
                ? AppColors.darkText.withOpacity(0.2)
                : Colors.white.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            iconButton,
            if (pendingCount > 0)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    pendingCount > 9 ? '9+' : '$pendingCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildPaginationControls(BuildContext context, int totalUsers) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    _totalPages = (totalUsers / _itemsPerPage).ceil();

    if (_totalPages <= 1) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: _currentPage == 1
                  ? (themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.grey.shade200)
                  : AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: _currentPage == 1
                  ? []
                  : [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_rounded,
                size: 20.w,
                color: _currentPage == 1
                    ? (themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.5)
                    : Colors.grey.shade600)
                    : Colors.white,
              ),
              onPressed: _currentPage == 1
                  ? null
                  : () {
                HapticFeedback.lightImpact();
                _goToPage(_currentPage - 1);
              },
            ),
          )
              .animate()
              .scale(duration: 300.ms)
              .fadeIn(duration: 300.ms),

          SizedBox(width: 16.w),

          // Page numbers
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? AppColors.darkCard
                  : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: List.generate(
                _totalPages,
                    (index) {
                  final pageNumber = index + 1;
                  final isCurrentPage = pageNumber == _currentPage;
                  final isNearCurrent =
                      (pageNumber - _currentPage).abs() <= 2;

                  if (!isNearCurrent && pageNumber != 1 && pageNumber != _totalPages) {
                    if (pageNumber == _currentPage - 3 ||
                        pageNumber == _currentPage + 3) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Text(
                          '...',
                          style: TextStyle(
                            color: themeProvider.isDarkMode
                                ? AppColors.darkText.withOpacity(0.5)
                                : Colors.grey.shade600,
                            fontSize: 14.sp,
                          ),
                        ),
                      );
                    }
                    return SizedBox.shrink();
                  }

                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _goToPage(pageNumber);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrentPage
                            ? AppColors.primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isCurrentPage
                              ? AppColors.primaryColor
                              : themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.2)
                              : Colors.grey.shade300,
                          width: 1,
                        ),
                        boxShadow: isCurrentPage
                            ? [
                          BoxShadow(
                            color: AppColors.primaryColor.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                            : [],
                      ),
                      child: Text(
                        pageNumber.toString(),
                        style: TextStyle(
                          color: isCurrentPage
                              ? Colors.white
                              : themeProvider.isDarkMode
                              ? AppColors.darkText
                              : AppColors.darkBlue,
                          fontSize: 14.sp,
                          fontWeight: isCurrentPage
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                  );
                },
              ).where((widget) => widget != SizedBox.shrink()).toList(),
            ),
          )
              .animate()
              .scale(duration: 400.ms)
              .fadeIn(duration: 400.ms),

          SizedBox(width: 16.w),

          // Next button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: _currentPage == _totalPages
                  ? (themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.grey.shade200)
                  : AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: _currentPage == _totalPages
                  ? []
                  : [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 20.w,
                color: _currentPage == _totalPages
                    ? (themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.5)
                    : Colors.grey.shade600)
                    : Colors.white,
              ),
              onPressed: _currentPage == _totalPages
                  ? null
                  : () {
                HapticFeedback.lightImpact();
                _goToPage(_currentPage + 1);
              },
            ),
          )
              .animate()
              .scale(duration: 300.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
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
      displacement: 40.h,
      strokeWidth: 2.5,
      edgeOffset: 20.h,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    try {
      // Ensure ExploreCubit is available; BlocProvider.of will throw if not found
      BlocProvider.of<ExploreCubit>(context, listen: false);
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
            colors: [
              AppColors.darkSurface.withOpacity(0.8),
              AppColors.darkBackground
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.3],
          )
              : LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.8),
              AppColors.secondaryColor.withOpacity(0.6)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.3],
          ),
        ),
        child: BlocBuilder<ExploreCubit, ExploreState>(
          builder: (context, state) {

            if (state is ExploreLoading && !_isRefreshing && _isFirstLoad) {
              return _buildEnhancedLoadingState(context);
            }

            if (state is ExploreError) {
              return _buildEnhancedErrorState(context, state.message);
            }

            return _buildRefreshIndicator(
              CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 220.h,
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
                      padding: EdgeInsets.all(20.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkCard
                              : Colors.white.withOpacity(0.98),
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24.r),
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
                          ),
                        ),
                      )
                          .animate()
                          .scale(
                        duration: 700.ms,
                        curve: Curves.elasticOut,
                      )
                          .fadeIn(duration: 500.ms),
                    ),
                  ),
                  if (state is ExploreLoaded)
                    _buildUsersList(context, state)
                  else if (state is ExploreLoading && _isRefreshing)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: Center(
                          child: SizedBox(
                            width: 40.w,
                            height: 40.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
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

    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120.w,
                height: 120.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.1)
                          : AppColors.primaryColor.withOpacity(0.1),
                      themeProvider.isDarkMode
                          ? AppColors.darkSurface.withOpacity(0.05)
                          : AppColors.secondaryColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : AppColors.primaryColor.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 48.w,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : AppColors.primaryColor,
                ),
              )
                  .animate()
                  .shake(
                duration: 600.ms,
                curve: Curves.elasticOut,
              )
                  .shimmer(
                delay: 300.ms,
                duration: 1500.ms,
                color: themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.1)
                    : AppColors.primaryColor.withOpacity(0.1),
              ),
              SizedBox(height: 32.h),
              Text(
                'ExploreCubit not found',
                style: TextStyle(
                  fontSize: 22.sp,
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText
                      : AppColors.darkBlue,
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  'Please wrap ExploreScreen with BlocProvider',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : AppColors.darkBlue.withOpacity(0.7),
                    fontFamily: 'Tajawal',
                    height: 1.5,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ]
                .animate(interval: 100.ms)
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.1, end: 0),
          ),
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, ExploreLoaded state) {
    try {
      final exploreCubit = context.read<ExploreCubit>();
      final allUsers = exploreCubit.filteredUsers.where((user) =>
      user.username != null && user.id != null).toList();
      final paginatedUsers = _getPaginatedUsers(allUsers);

      return SliverList(
        delegate: SliverChildListDelegate([
          ...paginatedUsers
              .asMap()
              .entries
              .map(
                (entry) => Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                entry.key == 0 ? 12.h : 0,
                20.w,
                16.h,
              ),
              child: SimplifiedUserCard(user: entry.value),
            ).animate().scale(
              delay: (entry.key * 80).ms,
              duration: 600.ms,
              curve: Curves.elasticOut,
            ),
          )
              .toList(),
          _buildPaginationControls(context, allUsers.length),
        ]),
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
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _connectionStatusFuture = _loadConnectionStatus();
    _cachedImageProvider = _getCachedImageProvider();
  }

  Future<Map<String, bool>> _loadConnectionStatus() async {
    try {
      final exploreCubit = context.read<ExploreCubit>();
      if (widget.user?.id == null) {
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
    final parent = context.findAncestorStateOfType<_ExploreScreenState>();
    parent?._loadPendingRequestsCount();
  }

  void _navigateToUserDetails() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => UserDetailScreen(user: widget.user),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final imageProvider = _cachedImageProvider ?? _getCachedImageProvider();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: _navigateToUserDetails,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()
            ..scale(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0),
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16.r), // Smaller radius
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isHovered ? 0.12 : 0.06),
                blurRadius: _isHovered ? 20 : 12,
                offset: Offset(0, _isHovered ? 6 : 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w), // Reduced padding
            child: Column(
              children: [
                Row(
                  children: [
                    _buildEnhancedProfileImage(
                      imageProvider: imageProvider,
                      size: 48.w, // Smaller profile image
                    ),
                    SizedBox(width: 16.w), // Reduced spacing
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user?.username ?? 'Unknown User',
                            style: TextStyle(
                              color: themeProvider.isDarkMode
                                  ? AppColors.darkText
                                  : AppColors.darkBlue,
                              fontSize: 15.sp, // Slightly smaller font
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Tajawal',
                              letterSpacing: 0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h), // Reduced spacing
                          _buildSkillsWidget(),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h), // Reduced spacing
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
                          SizedBox(width: 12.w), // Reduced spacing
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12.r), // Smaller radius
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: OutlinedButton(
                              onPressed: () async {
                                HapticFeedback.lightImpact();
                                final cubit = context.read<ExploreCubit>();
                                try {
                                  await cubit.cancelFriendRequest(
                                      widget.user.id);
                                  setState(() {
                                    _connectionStatusFuture = Future.value({
                                      'isConnected': false,
                                      'isPending': false,
                                    });
                                  });
                                  final parent = context
                                      .findAncestorStateOfType<
                                      _ExploreScreenState>();
                                  parent?._loadPendingRequestsCount();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Request cancelled successfully',
                                        style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 13.sp, // Smaller font
                                        ),
                                      ),
                                      backgroundColor: AppColors.primaryColor,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  debugPrint(
                                      'Failed to cancel friend request: $e');
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Failed to cancel request',
                                        style: TextStyle(
                                          fontFamily: 'Tajawal',
                                          fontSize: 13.sp, // Smaller font
                                        ),
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: Colors.red.withOpacity(0.8)),
                                foregroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r), // Smaller radius
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, // Reduced padding
                                  vertical: 10.h, // Reduced padding
                                ),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.translate('cancel_request'),
                                style: TextStyle(
                                  fontSize: 13.sp, // Smaller font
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
      )
      );
  }

  Widget _buildSkillsWidget() {
    // Try to get skills from different possible property names
    dynamic skills;

    // First try skillsList (from UserModel)
    if (widget.user is UserModel) {
      final userModel = widget.user as UserModel;
      skills = userModel.skillsList;
    }
    // Then try skills property (might be from other data sources)
    else if (widget.user?.skills != null) {
      skills = widget.user?.skills;
    }
    // Then try to access via dynamic properties
    else if (widget.user?.skillsList != null) {
      skills = widget.user?.skillsList;
    }
    // If all else fails, return empty container
    else {
      return const SizedBox.shrink();
    }

    if (skills == null || (skills is List && skills.isEmpty)) {
      return const SizedBox.shrink();
    }

    // Convert to List<String>
    List<String> skillList = [];

    if (skills is List<String>) {
      skillList = skills.take(2).toList(); // Show only 2 skills instead of 3
    } else if (skills is List) {
      // Handle List<dynamic> or other list types
      skillList = skills.take(2).map((skill) { // Show only 2 skills instead of 3
        if (skill is String) {
          return skill;
        } else if (skill is Map<String, dynamic>) {
          return skill['name']?.toString() ?? skill['title']?.toString() ?? 'Skill';
        } else {
          return skill.toString();
        }
      }).where((s) => s.isNotEmpty).toList();
    } else if (skills is String) {
      // Handle comma-separated string
      skillList = skills.split(',').take(2).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }

    if (skillList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 6.w, // Reduced spacing
      runSpacing: 4.h, // Reduced spacing
      children: skillList.map((skill) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10.w, // Reduced padding
            vertical: 4.h, // Reduced padding
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6.r), // Smaller radius
            border: Border.all(
              color: AppColors.primaryColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Text(
            skill.length > 12 ? '${skill.substring(0, 12)}...' : skill, // Truncate long skill names
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 11.sp, // Smaller font
              fontWeight: FontWeight.w500,
              fontFamily: 'Tajawal',
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEnhancedProfileImage(
      {required ImageProvider? imageProvider, double? size}) {
    final radius = size ?? 48.0; // Smaller default size

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 2.w), // Thinner border
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8.w, // Smaller shadow
            spreadRadius: 1.w,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Icon(
          Icons.person_rounded,
          size: radius * 0.6, // Slightly smaller icon
          color: Colors.grey.shade400,
        )
            : null,
      ),
    );
  }

  Widget _buildLoadingButton(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      width: double.infinity,
      height: 44.h, // Reduced height
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? AppColors.darkSurface
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12.r), // Smaller radius
      ),
      child: Center(
        child: SizedBox(
          width: 20.w, // Smaller spinner
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusButton(BuildContext context, String text, Color color) {
    return Container(
      width: double.infinity,
      height: 44.h, // Reduced height
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r), // Smaller radius
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              color == Colors.green
                  ? Icons.check_circle_rounded
                  : color == Colors.orange
                  ? Icons.pending_rounded
                  : Icons.error_rounded,
              color: color,
              size: 18.w, // Smaller icon
            ),
            SizedBox(width: 8.w), // Reduced spacing
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 14.sp, // Smaller font
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r), // Smaller radius
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50.h, // Reduced height
        child: ElevatedButton(
          onPressed: () async {
            HapticFeedback.lightImpact();
            try {
              final cubit = context.read<ExploreCubit>();
              if (widget.user?.id != null) {
                await cubit.sendFriendRequest(widget.user.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!
                            .translate('friend_request_sent'),
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.sp, // Smaller font
                        ),
                      ),
                      backgroundColor: AppColors.primaryColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r), // Smaller radius
                      ),
                    ),
                  );
                }

                _updateConnectionStatusAfterRequest();
                final parent =
                context.findAncestorStateOfType<_ExploreScreenState>();
                parent?._loadPendingRequestsCount();
              }
            } catch (e) {
              print('Error sending friend request: $e');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      e.toString().replaceAll('Exception: ', ''),
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13.sp, // Smaller font
                      ),
                    ),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r), // Smaller radius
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
              borderRadius: BorderRadius.circular(12.r), // Smaller radius
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add_alt_1_rounded, size: 18.w), // Smaller icon
              SizedBox(width: 8.w), // Reduced spacing
              Text(
                AppLocalizations.of(context)!.translate('connect'),
                style: TextStyle(
                  fontSize: 15.sp, // Smaller font
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


