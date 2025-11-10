import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/widgets/user_card.dart';
import 'package:swapskill/features/explore/widgets/search_filter_section.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import '../../../core/providers/theme_provider.dart';
import 'friendrequestsscreen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExploreCubit>().loadUsers();
    });
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    print('🔄 Refreshing explore data...');
    await context.read<ExploreCubit>().loadUsers();

    setState(() {
      _isRefreshing = false;
    });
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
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
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (themeProvider.isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.3)),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.search_rounded,
                  color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                AppLocalizations.of(context)!.translate('discovering_people'),
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.8) : Colors.white.withOpacity(0.8)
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
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.1) : Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2),
                        width: 2
                    ),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                    size: 50,
                  ),
                ).animate().shake(duration: 600.ms),
                const SizedBox(height: 30),
                Text(
                  AppLocalizations.of(context)!.translate('connection_issue'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70,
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
                        context.read<ExploreCubit>().loadUsers();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                        foregroundColor: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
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

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.1) : Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                  color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2),
                  width: 2
              ),
            ),
            child: Icon(
              Icons.people_outline_rounded,
              color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
              size: 60,
            ),
          ).animate().scale(duration: 800.ms),
          const SizedBox(height: 30),
          Text(
            AppLocalizations.of(context)!.translate('no_users_found'),
            style: TextStyle(
              color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            AppLocalizations.of(context)!.translate('adjust_search_message'),
            style: TextStyle(
              color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70,
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              context.read<ExploreCubit>().clearFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
              foregroundColor: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
            ),
            child: Text(
              AppLocalizations.of(context)!.translate('clear_filters'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final parallaxOffset = _scrollOffset * 0.5;

    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface.withOpacity(0.9), AppColors.darkBackground.withOpacity(0.7)],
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
              color: (themeProvider.isDarkMode ? AppColors.darkSurface.withOpacity(0.3) : AppColors.primaryColor.withOpacity(0.3)),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.translate('explore'),
                      style: TextStyle(
                        color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 500.ms),
                    Container(
                      decoration: BoxDecoration(
                        color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                            color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.3) : Colors.white.withOpacity(0.3)
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.person_add_alt_1, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
                        tooltip: AppLocalizations.of(context)!.translate('friend_requests'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FriendRequestsScreen(),
                            ),
                          ).then((_) => _refreshData());
                        },
                      ),
                    ).animate().scale(duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context)!.translate('discover_amazing_people'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.9) : Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.translate('connect_with_skilled'),
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),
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

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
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
            if (state is ExploreLoading && !_isRefreshing) {
              return _buildEnhancedLoadingState(context);
            }

            if (state is ExploreError) {
              return _buildEnhancedErrorState(context, state.message);
            }

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Enhanced Header with Parallax
                SliverAppBar(
                  expandedHeight: 180,
                  floating: false,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: _buildEnhancedHeader(context),
                  ),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                ),

                // Search and Filters Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(25),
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
                          context.read<ExploreCubit>().searchUsers(query);
                        },
                        onCitySelected: (city) {
                          context.read<ExploreCubit>().filterByCity(city);
                        },
                        onSkillSelected: (skill) {
                          context.read<ExploreCubit>().filterBySkill(skill);
                        },
                        onClearFilters: () {
                          _searchController.clear();
                          context.read<ExploreCubit>().clearFilters();
                        },
                        onLoadSkillMatches: (skills) {
                          context.read<ExploreCubit>().loadSkillMatches(skills);
                        },
                      ),
                    ).animate().scale(duration: 600.ms).fadeIn(),
                  ),
                ),

                // Users List
                if (state is ExploreLoaded)
                  _buildUsersList(context, state)
                else
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, ExploreLoaded state) {
    final exploreCubit = context.read<ExploreCubit>();
    final users = exploreCubit.filteredUsers;

    if (users.isEmpty) {
      return SliverFillRemaining(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 100),
          child: _buildEnhancedEmptyState(context),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: EnhancedUserCard(user: users[index]),
            ).animate().scale(
              delay: (index * 100).ms,
              duration: 500.ms,
            );
          },
          childCount: users.length,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

class EnhancedUserCard extends StatefulWidget {
  final dynamic user;

  const EnhancedUserCard({Key? key, required this.user}) : super(key: key);

  @override
  State<EnhancedUserCard> createState() => _EnhancedUserCardState();
}

class _EnhancedUserCardState extends State<EnhancedUserCard> {
  late Future<Map<String, bool>> _connectionStatusFuture;

  @override
  void initState() {
    super.initState();
    // Load connection status immediately when card is created
    _connectionStatusFuture = _loadConnectionStatus();
  }

  Future<Map<String, bool>> _loadConnectionStatus() async {
    final exploreCubit = context.read<ExploreCubit>();
    final isConnected = await exploreCubit.isConnected(widget.user.id);
    final isPending = await exploreCubit.isRequestPending(widget.user.id);

    return {
      'isConnected': isConnected,
      'isPending': isPending,
    };
  }

  void _updateConnectionStatusAfterRequest() {
    setState(() {
      _connectionStatusFuture = Future.value({
        'isConnected': false,
        'isPending': true,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Row
            Row(
              children: [
                _buildEnhancedProfileImage(widget.user.profileImage, size: 50),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.name,
                        style: TextStyle(
                          color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ).animate().slideX(begin: 0.5, duration: 300.ms).fadeIn(),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: AppColors.accentColor),
                          const SizedBox(width: 4),
                          Text(
                            widget.user.city ?? AppLocalizations.of(context)!.translate('unknown_location'),
                            style: TextStyle(
                              color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ).animate().slideX(begin: 0.5, duration: 400.ms).fadeIn(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Skills Section
            _buildEnhancedSkillsSection(
                context,
                AppLocalizations.of(context)!.translate('skills_i_have'),
                _getSkillsList(widget.user.skills)
            ),
            const SizedBox(height: 16),
            _buildEnhancedSkillsSection(
                context,
                AppLocalizations.of(context)!.translate('skills_i_want'),
                _getSkillsList(widget.user.desiredSkills ?? widget.user.skillsWantToLearn)
            ),
            const SizedBox(height: 20),

            // Action Button with pre-loaded data
            FutureBuilder<Map<String, bool>>(
              future: _connectionStatusFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingButton();
                }

                if (snapshot.hasError) {
                  return _buildStatusButton(
                      context,
                      AppLocalizations.of(context)!.translate('error'),
                      Colors.red
                  );
                }

                final data = snapshot.data!;
                final isConnected = data['isConnected']!;
                final isPending = data['isPending']!;

                if (isConnected) {
                  return _buildStatusButton(
                      context,
                      AppLocalizations.of(context)!.translate('friends'),
                      Colors.green
                  );
                }

                if (isPending) {
                  return _buildStatusButton(
                      context,
                      AppLocalizations.of(context)!.translate('pending'),
                      Colors.orange
                  );
                }

                return ElevatedButton(
                  onPressed: () {
                    context.read<ExploreCubit>().sendFriendRequest(widget.user.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!.translate('friend_request_sent')),
                        backgroundColor: AppColors.primaryColor,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    );

                    // Update the status after sending request
                    _updateConnectionStatusAfterRequest();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                    shadowColor: AppColors.primaryColor.withOpacity(0.4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_add_alt_1, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)!.translate('connect'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ).animate().scale(duration: 500.ms);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedProfileImage(String? profileImageUrl, {double size = 50}) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final imageProvider = _getProfileImage(profileImageUrl);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.3),
          width: 3,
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
        backgroundColor: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
        child: imageProvider != null
            ? CircleAvatar(
          radius: size - 2,
          backgroundColor: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade300,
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
          child: Icon(Icons.person, color: Colors.white, size: size * 0.6),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      if (profileImageUrl.startsWith('http')) {
        return NetworkImage(profileImageUrl);
      }
    }
    return null;
  }

  Widget _buildEnhancedSkillsSection(BuildContext context, String title, List<String> skills) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    if (skills.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ).animate().slideX(begin: 0.3, duration: 300.ms).fadeIn(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: skills.take(4).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final skill = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                skill,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ).animate().scale(
              delay: (index * 100).ms,
              duration: 400.ms,
            );
          }).toList(),
        ),
        if (skills.length > 4)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${AppLocalizations.of(context)!.translate('more_skills').replaceAll('{count}', (skills.length - 4).toString())}',              style: TextStyle(
              color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.grey,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingButton() {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildStatusButton(BuildContext context, String text, Color color) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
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
}