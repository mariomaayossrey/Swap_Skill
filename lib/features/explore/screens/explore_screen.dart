
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/widgets/search_filter_section.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import '../../../core/entities/UserEntity.dart';
import '../../../core/providers/theme_provider.dart';

import '../../auth/presentation/cubit/AuthCubit.dart';
import '../../auth/presentation/cubit/AuthState.dart';
import 'friendrequestsscreen.dart';
import 'user_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _isRefreshing = false;
  bool _isFirstLoad = true;
  int _pendingRequestsCount = 0;
  int _currentPage = 1;
  int _itemsPerPage = 10;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);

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
                ),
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
                ),
                SizedBox(height: 40.h),
                Text(
                  AppLocalizations.of(context)!.translate('connection_issue'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: 23.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal',
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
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
                ),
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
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
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
                ),
              ),
              SizedBox(height: 8.h),
              Flexible(
                child: Text(
                  AppLocalizations.of(context)!.translate('connect_with_skilled'),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFriendRequestButtonWithBadge(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return BlocBuilder<ExploreCubit, ExploreState>(builder: (context, state) {
      final pendingCount = _pendingRequestsCount;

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
            MaterialPageRoute(
              builder: (_) => const FriendRequestsScreen(),
            ),
          ).then((_) {
            _refreshData(forceRefresh: true);
            _loadPendingRequestsCount();
          });
        },
      );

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

    if (_totalPages <= 1) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button
          Container(
            decoration: BoxDecoration(
              color: _currentPage == 1
                  ? (themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.grey.shade200)
                  : AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12.r),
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
          ),
          SizedBox(width: 16.w),

          // Page numbers
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? AppColors.darkCard
                  : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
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
                    return const SizedBox.shrink();
                  }

                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _goToPage(pageNumber);
                    },
                    child: Container(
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
              ).where((widget) => widget != const SizedBox.shrink()).toList(),
            ),
          ),
          SizedBox(width: 16.w),

          // Next button
          Container(
            decoration: BoxDecoration(
              color: _currentPage == _totalPages
                  ? (themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.grey.shade200)
                  : AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12.r),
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
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshIndicator(Widget child) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    return RefreshIndicator(
      onRefresh: () => _refreshData(forceRefresh: true),
      backgroundColor:
      themeProvider.isDarkMode ? AppColors.darkSurface : Colors.white,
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
                      ),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, ExploreLoaded state) {
    try {
      final exploreCubit = context.read<ExploreCubit>();
      final allUsers = exploreCubit.filteredUsers
          .where((user) => user.name != null && user.id != null)
          .toList();
      final paginatedUsers = _getPaginatedUsers(allUsers);

      return SliverList(
        delegate: SliverChildListDelegate([
          ...paginatedUsers
              .map(
                (user) => Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                12.h,
                20.w,
                16.h,
              ),
              child: SimplifiedUserCard(user: user),
            ),
          )
              .toList(),
          _buildPaginationControls(context, allUsers.length),
          SizedBox(height: 100.h,),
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

  void _showFullScreenImage(BuildContext context, UserEntity user) {
    final exploreCubit = context.read<ExploreCubit>();
    final imageProvider = exploreCubit.getCachedImageProvider(user);
    if (imageProvider == null) return;

    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85), // شفافية مع لون أسود
      barrierDismissible: true, // يسمح بالإغلاق بالضغط خارج الصورة
      barrierLabel: 'صورة البروفايل',
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur للخلفية
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: Stack(
                children: [
                  // ========== الصورة مع الزووم ==========
                  Center(
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.95,
                        maxHeight: MediaQuery.of(context).size.height * 0.95,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: PhotoView(
                          imageProvider: imageProvider,
                          minScale: PhotoViewComputedScale.contained * 0.8,
                          maxScale: PhotoViewComputedScale.covered * 4,
                          initialScale: PhotoViewComputedScale.contained,
                          backgroundDecoration: BoxDecoration(
                            color: Colors.transparent, // شفافية كاملة
                          ),
                          loadingBuilder: (context, event) => Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ========== زر الإغلاق ==========
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10.h,
                    right: 10.w,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.w,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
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
      MaterialPageRoute(
        builder: (_) => UserDetailScreen(user: widget.user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final imageProvider = _cachedImageProvider ?? _getCachedImageProvider();
    return GestureDetector(
      onTap: _navigateToUserDetails,
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              Row(
                children: [
                  _buildEnhancedProfileImage(
                    imageProvider: imageProvider,
                    size: 48.w,
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.user?.name ?? 'Unknown User',
                              style: TextStyle(
                                color: themeProvider.isDarkMode
                                    ? AppColors.darkText
                                    : AppColors.darkBlue,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Tajawal',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(width: 12.w),

                            // Account Type and Points Column
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Account Type Badge
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20.r),
                                      border: Border.all(
                                        color: AppColors.primaryColor.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      widget.user.accountType ?? 'Unknown',
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Tajawal',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),

                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20.r),
                                      border: Border.all(
                                        color: Colors.amber.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.star,
                                          color: Colors.amber[700],
                                          size: 16.w,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          '${widget.user.bonusPoints}',
                                          style: TextStyle(
                                            color: Colors.amber[700],
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Tajawal',
                                          ),
                                        ),
                                        Text(
                                          ' pts',
                                          style: TextStyle(
                                            color: Colors.amber[700],
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.normal,
                                            fontFamily: 'Tajawal',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        _buildSkillsWidget(),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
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
                        SizedBox(width: 12.w),
                        Container(
                          child: OutlinedButton(
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              final cubit = context.read<ExploreCubit>();
                              try {
                                await cubit.cancelFriendRequest(widget.user.id);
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
                                        fontSize: 13.sp,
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
                                        fontSize: 13.sp,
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
                              side: BorderSide(color: Colors.red.withOpacity(0.8)),
                              foregroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 10.h,
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .translate('cancel_request'),
                              style: TextStyle(
                                fontSize: 13.sp,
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
    );
  }

  Widget _buildSkillsWidget() {
    dynamic skills;

    if (widget.user is UserEntity) {
      final userModel = widget.user as UserEntity;
      skills = userModel.skillsList;
    } else if (widget.user?.skills != null) {
      skills = widget.user?.skills;
    } else if (widget.user?.skillsList != null) {
      skills = widget.user?.skillsList;
    } else {
      return const SizedBox.shrink();
    }

    if (skills == null || (skills is List && skills.isEmpty)) {
      return const SizedBox.shrink();
    }

    List<String> skillList = [];

    if (skills is List<String>) {
      skillList = skills.take(2).toList();
    } else if (skills is List) {
      skillList = skills.take(2).map((skill) {
        if (skill is String) {
          return skill;
        } else if (skill is Map<String, dynamic>) {
          return skill['name']?.toString() ??
              skill['title']?.toString() ??
              'Skill';
        } else {
          return skill.toString();
        }
      }).where((s) => s.isNotEmpty).toList();
    } else if (skills is String) {
      skillList = skills
          .split(',')
          .take(2)
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    if (skillList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 6.w,
      runSpacing: 4.h,
      children: skillList.map((skill) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10.w,
            vertical: 4.h,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: AppColors.primaryColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Text(
            skill.length > 12 ? '${skill.substring(0, 12)}...' : skill,
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 11.sp,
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
    final radius = size ?? 48.0;

    return GestureDetector(
      onTap: imageProvider != null
          ? () {
        _showFullScreenImage(context, widget.user);
      }
          : null,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.withOpacity(0.9), width: 2.w),
        ),
        child: CircleAvatar(
          radius: radius,
          backgroundColor: Colors.white,
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(
            Icons.person_rounded,
            size: radius * 0.6,
            color: Colors.grey.shade400,
          )
              : null,
        ),
      ),
    );
  }

  Widget _buildLoadingButton(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      width: double.infinity,
      height: 44.h,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? AppColors.darkSurface
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusButton(
      BuildContext context, String text, Color color) {
    return Container(
      width: double.infinity,
      height: 44.h,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3)),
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
              size: 18.w,
            ),
            SizedBox(width: 8.w),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 14.sp,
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
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: () async {
          HapticFeedback.lightImpact();
          try {
            final cubit = context.read<ExploreCubit>();
            if (widget.user?.id != null) {
              await cubit.sendFriendRequest(widget.user);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)!
                          .translate('friend_request_sent'),
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13.sp,
                      ),
                    ),
                    backgroundColor: AppColors.primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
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
                      fontSize: 13.sp,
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
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_alt_1_rounded, size: 18.w),
            SizedBox(width: 8.w),
            Text(
              AppLocalizations.of(context)!.translate('connect'),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }
}