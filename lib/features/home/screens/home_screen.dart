import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/features/home/cubit/home_cubit.dart';
import 'package:swapskill/features/home/cubit/home_state.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/cubit/auth_state.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/profile/screens/settings_screen.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';

import '../../../app/routes.dart';
import '../../explore/screens/explore_screen.dart';
import '../../profile/screens/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (context) => HomeCubit(
              userService: FirebaseUserService(),
              userId: authState.user.id,
            )..fetchUserData(),
            child: const _HomeScreenContent(),
          );
        } else if (authState is AuthUnauthenticated) {
          // Redirect to login if not authenticated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/login');
          });
        }
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSearchingByCategory = false;
  String _currentCategory = '';
  List<Map<String, dynamic>> _categoryUsers = [];

  @override
  void initState() {
    super.initState();
    print('🏠 HomeScreen initialized');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set current user for ExploreCubit when home screen loads
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<ExploreCubit>().setCurrentUser(authState.user.id);
    }
  }

  // Helper method to get profile image - same as profile screen
  ImageProvider? _getProfileImage(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      // Check if it's a local file path (contains /) or a network URL
      if (profileImageUrl.contains('/') && !profileImageUrl.startsWith('http')) {
        // It's a local file path
        try {
          final file = File(profileImageUrl);
          if (file.existsSync()) {
            return FileImage(file);
          } else {
            print('Local profile image file not found: $profileImageUrl');
            // Fallback to a colored container with icon
            return null;
          }
        } catch (e) {
          print('Error loading local profile image: $e');
          // Fallback to a colored container with icon
          return null;
        }
      } else {
        // It's a network URL
        return NetworkImage(profileImageUrl);
      }
    }
    // Fallback to a colored container with icon
    return null;
  }

  // Build profile image widget - same as profile screen but smaller
  Widget _buildProfileImage(String? profileImageUrl, {double size = 20}) {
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
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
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
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryColor, Colors.blue],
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

  // Build drawer/side menu
  Widget _buildDrawer(String userName, String? profileImageUrl, String userEmail) {
    return Drawer(
      backgroundColor: Colors.white,
      width: MediaQuery.of(context).size.width * 0.8,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with profile info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  _buildProfileImage(profileImageUrl, size: 40),
                  const SizedBox(height: 15),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userEmail,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Menu items
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    // Profile Menu Item
                    _buildDrawerItem(
                      icon: Icons.person,
                      title: 'Profile',
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        _navigateToProfile();
                      },
                    ),

                    // Settings Menu Item
                    _buildDrawerItem(
                      icon: Icons.settings,
                      title: 'Settings',
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        _navigateToSettings();
                      },
                    ),

                    const Spacer(),

                    // Logout Menu Item
                    _buildDrawerItem(
                      icon: Icons.logout,
                      title: 'Log Out',
                      color: Colors.red,
                      onTap: () {
                        Navigator.pop(context); // Close drawer
                        _showLogoutDialog();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build individual drawer item
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = AppColors.darkBlue,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  // Show logout confirmation dialog using AwesomeDialog
  void _showLogoutDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: 'Log Out',
      desc: 'Are you sure you want to log out?',
      btnCancelText: 'Cancel',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {
        print('❌ Logout cancelled');
      },
      btnOkText: 'Log Out',
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        print('✅ User confirmed logout');
        context.read<AuthCubit>().signOut();
      },
    ).show();
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.darkBlue, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppStyles.bodySmall.copyWith(
                color: AppColors.darkBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'expert':
        return Colors.green;
      case 'advanced':
        return Colors.blue;
      case 'intermediate':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Navigation Methods
  void _navigateToSearch() {
    print('Navigate to Search');
    Navigator.pushNamed(context, AppRoutes.explore);
  }

  void _navigateToChat() {
    print('Navigate to Chat Hehehehehehee');
    Navigator.pushNamed(context, AppRoutes.chat);
  }

  void _navigateToProfile() {
    print('🔄 Navigating to Profile Screen');
    // Navigate to profile screen and refresh when returning
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    ).then((_) {
      // This callback runs when returning from profile screen
      print('🔄 Returned from Profile Screen - Refreshing home data...');
      _refreshHomeData();
    });
  }

  void _navigateToSettings() {
    print('Navigate to Settings');
    Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
  }

  void _navigateToExplore() {
    print('Navigate to Explore People');
    Navigator.pushNamed(context, AppRoutes.explore);
  }

  // Search by category - fetch users with specific skill
  void _searchByCategory(String category) async {
    print('🔍 Searching for users with skill: $category');

    setState(() {
      _isSearchingByCategory = true;
      _currentCategory = category;
      _categoryUsers = []; // Clear previous results
    });

    try {
      // TODO: Replace with actual Firestore query
      // Example implementation:
      // final users = await FirebaseFirestore.instance
      //     .collection('users')
      //     .where('skillsList', arrayContains: category.toLowerCase())
      //     .get();
      //
      // final userList = users.docs.map((doc) {
      //   final data = doc.data();
      //   return {
      //     'name': data['name'] ?? 'Unknown',
      //     'profileImageUrl': data['profileImageUrl'] ?? '',
      //     'skills': data['skillsList'] ?? [],
      //     'email': data['email'] ?? '',
      //   };
      // }).toList();

      // Mock data for demonstration
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call

      final mockUsers = [
        {
          'name': 'John Developer',
          'profileImageUrl': '',
          'skills': ['Development', 'Flutter', 'Dart'],
          'email': 'john@example.com',
        },
        {
          'name': 'Sarah Coder',
          'profileImageUrl': '',
          'skills': ['Development', 'React', 'JavaScript'],
          'email': 'sarah@example.com',
        },
        {
          'name': 'Mike Programmer',
          'profileImageUrl': '',
          'skills': ['Development', 'Python', 'Django'],
          'email': 'mike@example.com',
        },
      ];

      setState(() {
        _categoryUsers = mockUsers;
      });

      print('✅ Found ${_categoryUsers.length} users with $category skills');

    } catch (e) {
      print('❌ Error searching by category: $e');
      setState(() {
        _isSearchingByCategory = false;
      });
    }
  }

  void _connectWithPerson(SkillPerson person) {
    print('Connect with ${person.name}');
  }

  // Refresh home data
  void _refreshHomeData() {
    print('🔄 Manually refreshing home data...');
    context.read<HomeCubit>().fetchUserData();
  }

  // Build user card for category search results
  Widget _buildCategoryUserCard(Map<String, dynamic> user, int index) {
    final name = user['name'] ?? 'Unknown';
    final profileImageUrl = user['profileImageUrl'] ?? '';
    final skills = (user['skills'] as List<dynamic>?)?.cast<String>() ?? [];
    final email = user['email'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Profile Image
          _buildProfileImage(profileImageUrl, size: 30),

          const SizedBox(width: 12),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Text(
                  email,
                  style: AppStyles.bodySmall.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                // Skills
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: skills.take(3).map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        skill,
                        style: AppStyles.bodySmall.copyWith(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Connect Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Connect',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    ).animate().slideX(
      begin: 0.3,
      duration: (300 + (index * 100)).ms,
    ).fadeIn();
  }

  // Build category search results section
  Widget _buildCategoryResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button and title
        Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _isSearchingByCategory = false;
                  _currentCategory = '';
                  _categoryUsers = [];
                });
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'People with $_currentCategory Skills',
                style: AppStyles.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Results count
        Text(
          'Found ${_categoryUsers.length} people',
          style: AppStyles.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),

        const SizedBox(height: 15),

        // Users list
        if (_categoryUsers.isEmpty && !_isSearchingByCategory)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                'No users found with $_currentCategory skills',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ..._categoryUsers
              .asMap()
              .entries
              .map((entry) => _buildCategoryUserCard(entry.value, entry.key))
              .toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        // Build loading state
        Widget _buildLoadingState() {
          return Scaffold(
            key: _scaffoldKey,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Loading your profile...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Build error state
        Widget _buildErrorState(String message) {
          return Scaffold(
            key: _scaffoldKey,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Unable to load home data',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _refreshHomeData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Build home content
        Widget _buildHomeContent(String userName, String? profileImageUrl, String userEmail) {
          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: Colors.white,
            drawer: _buildDrawer(userName, profileImageUrl, userEmail),
            body: Stack(
              children: [
                // Background with same gradient as login page
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.secondaryColor],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

                SafeArea(
                  child: Column(
                    children: [
                      // Header Section
                      _buildHeader(profileImageUrl),

                      // Main Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Welcome Section
                              _buildWelcomeSection(userName),

                              const SizedBox(height: 30),

                              // Show either category results or normal content
                              if (_isSearchingByCategory)
                                _buildCategoryResults()
                              else
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Quick Actions
                                    _buildQuickActions(),

                                    const SizedBox(height: 30),

                                    // Skill Categories
                                    _buildSkillCategories(),

                                    const SizedBox(height: 30),

                                    // Explore People Section
                                    _buildExplorePeople(),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Main state handling
        if (state is HomeLoaded) {
          final userName = state.user.name;
          final profileImageUrl = state.user.profileImageUrl;
          final userEmail = state.user.email;
          print('✅ Building HomeLoaded with user: $userName');
          print('🖼️ Profile image URL: $profileImageUrl');
          return _buildHomeContent(userName, profileImageUrl, userEmail);

        } else if (state is HomeError) {
          print('❌ Building HomeError: ${state.message}');
          return _buildErrorState(state.message);

        } else if (state is HomeLoading) {
          print('🔄 Building HomeLoading');
          return _buildLoadingState();
        }

        // Default loading state (HomeInitial, etc.)
        print('🔄 Building default loading state');
        return _buildLoadingState();
      },
    );
  }

  Widget _buildHeader(String? profileImageUrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App Logo/Name
          Row(
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryColor, Colors.blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/Logo_removeback.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'SwapSkill',
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms),

          // User Profile with Notification Badge and Profile Picture
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                child: _buildProfileImage(profileImageUrl),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ).animate().scale(duration: 500.ms),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(String userName) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryColor, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $userName! 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

                const SizedBox(height: 8),

                Text(
                  'Ready to learn new skills and share your expertise?',
                  style: AppStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.rocket_launch, color: Colors.white, size: 35),
          ).animate().scale(duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Access',
          style: AppStyles.bodyLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(duration: 400.ms),

        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.search,
                title: 'Discover',
                subtitle: 'Find Skills',
                color: Colors.blue.shade100,
                onTap: _navigateToSearch,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: _buildActionCard(
                icon: Icons.people,
                title: 'Connect',
                subtitle: 'Meet People',
                color: Colors.purple.shade100,
                onTap: _navigateToExplore,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: _buildActionCard(
                icon: Icons.chat,
                title: 'Messages',
                subtitle: 'Chat Now',
                color: Colors.green.shade100,
                onTap: _navigateToChat,
              ),
            ),
            const SizedBox(width: 15),

          ],
        ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
      ],
    );
  }

  Widget _buildSkillCategories() {
    final List<SkillCategory> _skillCategories = [
      SkillCategory(name: 'Development', icon: Icons.code, color: Colors.blue),
      SkillCategory(name: 'Design', icon: Icons.design_services, color: Colors.purple),
      SkillCategory(name: 'Marketing', icon: Icons.trending_up, color: Colors.green),
      SkillCategory(name: 'Music', icon: Icons.music_note, color: Colors.orange),
      SkillCategory(name: 'Language', icon: Icons.language, color: Colors.red),
      SkillCategory(name: 'Business', icon: Icons.business_center, color: Colors.teal),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Skill Categories',
          style: AppStyles.bodyLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(duration: 400.ms),

        const SizedBox(height: 15),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: _skillCategories.length,
          itemBuilder: (context, index) {
            return _buildSkillCategory(_skillCategories[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildSkillCategory(SkillCategory category, int index) {
    return GestureDetector(
      onTap: () {
        _searchByCategory(category.name);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(category.icon, color: category.color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              style: TextStyle(
                color: AppColors.darkBlue,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    ).animate().scale(duration: (500 + (index * 100)).ms).fadeIn();
  }

  Widget _buildExplorePeople() {
    final List<SkillPerson> _featuredPeople = [
      SkillPerson(
        name: 'Sarah Smith',
        skill: 'UI/UX Design',
        level: 'Expert',
        rating: 4.8,
        imageUrl: '',
        isOnline: true,
      ),
      SkillPerson(
        name: 'Mike Johnson',
        skill: 'Flutter Development',
        level: 'Advanced',
        rating: 4.6,
        imageUrl: '',
        isOnline: false,
      ),
      SkillPerson(
        name: 'Emily Davis',
        skill: 'Digital Marketing',
        level: 'Expert',
        rating: 4.9,
        imageUrl: '',
        isOnline: true,
      ),
      SkillPerson(
        name: 'Alex Wilson',
        skill: 'Web Development',
        level: 'Intermediate',
        rating: 4.3,
        imageUrl: '',
        isOnline: true,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Featured Experts',
              style: AppStyles.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: _navigateToExplore,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  'View All',
                  style: AppStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ).animate().fadeIn(duration: 400.ms),

        const SizedBox(height: 15),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _featuredPeople
                .asMap()
                .entries
                .map((entry) => _buildPersonCard(entry.value, entry.key))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonCard(SkillPerson person, int index) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Image Section
          Container(
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade100, Colors.blue.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor.withOpacity(0.2),
                      border: Border.all(color: AppColors.primaryColor, width: 2),
                    ),
                    child: const Icon(Icons.person, color: AppColors.primaryColor),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: person.isOnline ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Info Section
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Text(
                  person.skill,
                  style: AppStyles.bodySmall.copyWith(
                    color: Colors.blue.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                // FIXED: Wrap the rating and level in a Column to prevent overflow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          person.rating.toString(),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getLevelColor(person.level).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        person.level,
                        style: TextStyle(
                          color: _getLevelColor(person.level),
                          fontWeight: FontWeight.w500,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                GestureDetector(
                  onTap: () => _connectWithPerson(person),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'Connect',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(
      begin: 0.3,
      duration: (400 + (index * 100)).ms,
    ).fadeIn();
  }
}

class SkillPerson {
  final String name;
  final String skill;
  final String level;
  final double rating;
  final String imageUrl;
  final bool isOnline;

  SkillPerson({
    required this.name,
    required this.skill,
    required this.level,
    required this.rating,
    required this.imageUrl,
    required this.isOnline,
  });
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