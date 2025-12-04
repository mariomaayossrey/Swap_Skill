import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/widgets/search_filter_section.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';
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

  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) => MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;
  bool _isLargeMobile(BuildContext context) => MediaQuery.of(context).size.width >= 400 && MediaQuery.of(context).size.width < 600;
  bool _isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600;

  double _getScaleFactor(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 0.85;
    if (width < 400) return 0.9;
    if (width < 600) return 1.0;
    return 1.2;
  }

  double _getVerticalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 12.0 * scale;
    if (_isMediumMobile(context)) return 16.0 * scale;
    if (_isLargeMobile(context)) return 20.0 * scale;
    return 24.0 * scale;
  }

  double _getHorizontalSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    if (_isSmallMobile(context)) return 10.0 * scale;
    if (_isMediumMobile(context)) return 12.0 * scale;
    if (_isLargeMobile(context)) return 16.0 * scale;
    return 20.0 * scale;
  }

  EdgeInsets _getScreenPadding(BuildContext context) {
    if (_isSmallMobile(context)) return const EdgeInsets.all(16.0);
    if (_isMediumMobile(context)) return const EdgeInsets.all(18.0);
    if (_isLargeMobile(context)) return const EdgeInsets.all(20.0);
    return const EdgeInsets.all(24.0);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isFirstLoad) {
        try {
          final cubit = context.read<ExploreCubit>();
          cubit.loadUsers();
        } catch (e) {
          print('ExploreCubit not found: $e');
        }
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

  Widget _buildEnhancedLoadingState(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = _getScaleFactor(context);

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
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: screenWidth * 0.2,
                  height: screenWidth * 0.2,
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
                    borderRadius: BorderRadius.circular(screenWidth * 0.05),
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
                    size: screenWidth * 0.1,
                  ),
                ).animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                ).scale(duration: 1500.ms, curve: Curves.elasticOut),
                SizedBox(height: screenWidth * 0.08),
                Text(
                  AppLocalizations.of(context)!.translate('discovering_people'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: screenWidth * 0.05 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenWidth * 0.04),
                SizedBox(
                  width: screenWidth * 0.5,
                  child: LinearProgressIndicator(
                    backgroundColor: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.8)
                            : Colors.white.withOpacity(0.8)),
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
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
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = _getScaleFactor(context);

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
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: screenWidth * 0.3,
                  height: screenWidth * 0.3,
                  decoration: BoxDecoration(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.1)
                        : Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.2)
                            : Colors.white.withOpacity(0.2),
                        width: 2),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    size: screenWidth * 0.12,
                  ),
                ).animate().shake(duration: 600.ms),
                SizedBox(height: screenWidth * 0.08),
                Text(
                  AppLocalizations.of(context)!.translate('connection_issue'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText
                        : Colors.white,
                    fontSize: screenWidth * 0.06 * scale,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenWidth * 0.04),
                Text(
                  message,
                  style: TextStyle(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.7)
                        : Colors.white70,
                    fontSize: screenWidth * 0.04 * scale,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenWidth * 0.08),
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
                            horizontal: screenWidth * 0.08,
                            vertical: screenWidth * 0.04),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(screenWidth * 0.04),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('try_again'),
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: screenWidth * 0.04 * scale),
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
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = _getScaleFactor(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: screenWidth * 0.4,
              height: screenWidth * 0.4,
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.1)
                    : Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                    width: 2),
              ),
              child: Icon(
                Icons.people_outline_rounded,
                color: themeProvider.isDarkMode
                    ? AppColors.darkText
                    : Colors.white,
                size: screenWidth * 0.15,
              ),
            ).animate().scale(duration: 800.ms),
            SizedBox(height: screenWidth * 0.08),
            Text(
              AppLocalizations.of(context)!.translate('no_users_found'),
              style: TextStyle(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText
                    : Colors.white,
                fontSize: screenWidth * 0.06 * scale,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenWidth * 0.04),
            Text(
              AppLocalizations.of(context)!.translate('adjust_search_message'),
              style: TextStyle(
                color: themeProvider.isDarkMode
                    ? AppColors.darkText.withOpacity(0.7)
                    : Colors.white70,
                fontSize: screenWidth * 0.04 * scale,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenWidth * 0.08),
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
                    horizontal: screenWidth * 0.08,
                    vertical: screenWidth * 0.04),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.04),
                ),
                elevation: 5,
              ),
              child: Text(
                AppLocalizations.of(context)!.translate('clear_filters'),
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: screenWidth * 0.04 * scale),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = _getScaleFactor(context);
    final parallaxOffset = _scrollOffset * 0.5;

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
                horizontal: screenWidth * 0.05,
                vertical: screenWidth * 0.04),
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
                          fontSize: screenWidth * 0.07 * scale,
                          fontWeight: FontWeight.bold,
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
                SizedBox(height: screenWidth * 0.05),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!
                        .translate('discover_amazing_people'),
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.9)
                          : Colors.white.withOpacity(0.9),
                      fontSize: screenWidth * 0.045 * scale,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
                ),
                SizedBox(height: screenWidth * 0.02),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.translate('connect_with_skilled'),
                    style: TextStyle(
                      color: themeProvider.isDarkMode
                          ? AppColors.darkText.withOpacity(0.7)
                          : Colors.white.withOpacity(0.7),
                      fontSize: screenWidth * 0.035 * scale,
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
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        return FutureBuilder<int>(
          future: _getPendingRequestsCount(context),
          builder: (context, snapshot) {
            final pendingCount = snapshot.data ?? 0;
            final hasNotifications = pendingCount > 0;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: themeProvider.isDarkMode
                        ? AppColors.darkText.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    border: Border.all(
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.3)
                            : Colors.white.withOpacity(0.3)),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.person_add_alt_1,
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText
                            : Colors.white),
                    iconSize: screenWidth * 0.06,
                    tooltip: AppLocalizations.of(context)!.translate('friend_requests'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FriendRequestsScreen(),
                        ),
                      ).then((_) => _refreshData(forceRefresh: true));
                    },
                  ),
                ).animate().scale(duration: 600.ms),

                if (hasNotifications)
                  NotificationBadge(
                    count: pendingCount,
                    size: screenWidth * 0.04,
                    right: -4,
                    top: -4,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<int> _getPendingRequestsCount(BuildContext context) async {
    try {
      final cubit = context.read<ExploreCubit>();
      return await cubit.getPendingRequestsCount();
    } catch (e) {
      return 0;
    }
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
    final screenWidth = MediaQuery.of(context).size.width;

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
                    expandedHeight: _isSmallMobile(context) ? screenWidth * 0.4 : screenWidth * 0.5,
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
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      child: Container(
                        decoration: BoxDecoration(
                          color: themeProvider.isDarkMode
                              ? AppColors.darkCard
                              : Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(screenWidth * 0.06),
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
                          onCitySelected: (String p1) {  },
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
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
            ),
            SizedBox(height: 16),
            Text(
              'ExploreCubit not found',
              style: TextStyle(
                fontSize: 18,
                color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please wrap ExploreScreen with BlocProvider',
              style: TextStyle(
                fontSize: 14,
                color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : AppColors.darkBlue.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, ExploreLoaded state) {
    final screenWidth = MediaQuery.of(context).size.width;

    try {
      final exploreCubit = context.read<ExploreCubit>();
      final users = exploreCubit.filteredUsers.where((user) =>
      user != null &&
          user.username != null &&
          user.id != null
      ).toList();

      if (users.isEmpty) {
        return SliverFillRemaining(
          child: Padding(
            padding: EdgeInsets.only(bottom: screenWidth * 0.3),
            child: _buildEnhancedEmptyState(context),
          ),
        );
      }

      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
            screenWidth * 0.05,
            screenWidth * 0.03,
            screenWidth * 0.05,
            screenWidth * 0.3),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              final user = users[index];
              return Padding(
                padding: EdgeInsets.only(bottom: screenWidth * 0.04),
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

  bool _isSmallMobile(BuildContext context) => MediaQuery.of(context).size.width < 360;
  bool _isMediumMobile(BuildContext context) => MediaQuery.of(context).size.width >= 360 && MediaQuery.of(context).size.width < 400;
  bool _isLargeMobile(BuildContext context) => MediaQuery.of(context).size.width >= 400 && MediaQuery.of(context).size.width < 600;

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
    final screenWidth = MediaQuery.of(context).size.width;
    final imageProvider = _cachedImageProvider ?? _getCachedImageProvider();

    return GestureDetector(
      onTap: _navigateToUserDetails,
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(screenWidth * 0.04),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            children: [
              Row(
                children: [
                  _buildEnhancedProfileImage(
                      imageProvider: imageProvider,
                      size: _isSmallMobile(context) ? screenWidth * 0.10 :
                      (_isMediumMobile(context) ? screenWidth * 0.11 : screenWidth * 0.12)
                  ),
                  SizedBox(width: screenWidth * 0.04),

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
                            fontSize: _isSmallMobile(context) ? screenWidth * 0.04 :
                            (_isMediumMobile(context) ? screenWidth * 0.042 : screenWidth * 0.045),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: screenWidth * 0.01),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: screenWidth * 0.04),

              FutureBuilder<Map<String, bool>>(
                future: _connectionStatusFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingButton(screenWidth);
                  }

                  if (snapshot.hasError) {
                    return _buildStatusButton(
                        context,
                        AppLocalizations.of(context)!.translate('error'),
                        Colors.red,
                        screenWidth);
                  }

                  final data = snapshot.data;
                  if (data == null) {
                    return _buildStatusButton(
                        context,
                        'Error',
                        Colors.red,
                        screenWidth);
                  }

                  final isConnected = data['isConnected'] ?? false;
                  final isPending = data['isPending'] ?? false;

                  if (isConnected) {
                    return _buildStatusButton(
                        context,
                        AppLocalizations.of(context)!.translate('friends'),
                        Colors.green,
                        screenWidth);
                  }

                  if (isPending) {
                    return _buildStatusButton(
                        context,
                        AppLocalizations.of(context)!.translate('pending'),
                        Colors.orange,
                        screenWidth);
                  }

                  return _buildConnectButton(context, screenWidth);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedProfileImage({required ImageProvider? imageProvider, double? size}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final radius = size ?? 80.0;

    return Container(
      width: radius * 2,
      height: radius * 2,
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

  Widget _buildLoadingButton(double screenWidth) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      width: double.infinity,
      height: _isSmallMobile(context) ? screenWidth * 0.10 : screenWidth * 0.12,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? AppColors.darkSurface
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Center(
        child: SizedBox(
          width: screenWidth * 0.05,
          height: screenWidth * 0.05,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildStatusButton(
      BuildContext context, String text, Color color, double screenWidth) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      width: double.infinity,
      height: _isSmallMobile(context) ? screenWidth * 0.10 : screenWidth * 0.12,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: _isSmallMobile(context) ? screenWidth * 0.035 : screenWidth * 0.04,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildConnectButton(BuildContext context, double screenWidth) {
    return SizedBox(
      width: double.infinity,
      height: _isSmallMobile(context) ? screenWidth * 0.10 : screenWidth * 0.12,
      child: ElevatedButton(
        onPressed: () {
          try {
            final cubit = context.read<ExploreCubit>();
            if (cubit != null && widget.user?.id != null) {
              cubit.sendFriendRequest(widget.user.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.translate('friend_request_sent')),
                  backgroundColor: AppColors.primaryColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  ),
                ),
              );

              _updateConnectionStatusAfterRequest();
            }
          } catch (e) {
            print('ExploreCubit not found: $e');
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
          elevation: 3,
          shadowColor: AppColors.primaryColor.withOpacity(0.3),
        ),
        child: Text(
          AppLocalizations.of(context)!.translate('connect'),
          style: TextStyle(
            fontSize: _isSmallMobile(context) ? screenWidth * 0.04 : screenWidth * 0.045,
            fontWeight: FontWeight.w600,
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