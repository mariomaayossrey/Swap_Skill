import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final FirebaseUserService userService;
  final String userId;
  UserModel? _currentUser;
  bool _isLoading = false;
  DateTime? _lastFetchTime;

  HomeCubit({
    required this.userService,
    required this.userId,
  }) : super(HomeInitial());

  // Load user data for home screen with smart refresh logic
  Future<void> fetchUserData({bool forceRefresh = false}) async {
    // Prevent multiple simultaneous requests
    if (_isLoading) return;

    final now = DateTime.now();

    // Only fetch if forced or if data is older than 30 seconds
    if (!forceRefresh &&
        _lastFetchTime != null &&
        now.difference(_lastFetchTime!) < const Duration(seconds: 30) &&
        state is HomeLoaded) {
      print('📱 Home data is recent, skipping refresh');
      return;
    }

    try {
      _isLoading = true;
      emit(HomeLoading());
      print('🔄 Loading home data for user: $userId');

      final user = await userService.getUser(userId);
      if (user != null) {
        _currentUser = user;
        _lastFetchTime = DateTime.now();

        print('✅ Home data loaded successfully from Firestore');
        print('📊 Home data - Name: ${user.username}, Username: ${user.username}');
        print('📊 Home data - Bio: ${user.bio}, Skills: ${user.skillsList}');
        print('🖼️ Home data - Profile Image: ${user.profileImageUrl}');

        emit(HomeLoaded(user));
      } else {
        print('⚠️ User not found in Firestore, creating local profile for home...');
        // Create a basic user profile from auth data
        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        if (currentUser != null && currentUser.uid == userId) {
          final localUser = UserModel(
            id: userId,
            email: currentUser.email ?? 'Unknown',
            username: currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'User',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          _currentUser = localUser;
          _lastFetchTime = DateTime.now();
          print('✅ Created local user profile for home');
          emit(HomeLoaded(localUser));
        } else {
          print('❌ No auth user found for home');
          emit(HomeError('User data not found'));
        }
      }
    } catch (e) {
      print('❌ Error loading home data: $e');

      // Try to create a basic profile from auth data as fallback
      try {
        final auth = FirebaseAuth.instance;
        final currentUser = auth.currentUser;

        if (currentUser != null && currentUser.uid == userId) {
          final localUser = UserModel(
            id: userId,
            email: currentUser.email ?? 'Unknown',
            username: currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'User',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          _currentUser = localUser;
          _lastFetchTime = DateTime.now();
          print('✅ Created fallback user profile from auth data for home');
          emit(HomeLoaded(localUser));
        } else {
          emit(HomeError('Failed to load home data: ${e.toString()}'));
        }
      } catch (fallbackError) {
        emit(HomeError('Failed to load home data: ${e.toString()}'));
      }
    } finally {
      _isLoading = false;
    }
  }

  // Refresh home data with force option
  Future<void> refreshHomeData({bool force = false}) async {
    print('🔄 Refreshing home data...');
    await fetchUserData(forceRefresh: force);
  }

  // Force refresh home data (use when coming from edit pages)
  Future<void> forceRefreshHomeData() async {
    print('🔄 Force refreshing home data...');
    await fetchUserData(forceRefresh: true);
  }

  // Get current user
  UserModel? get currentUser => _currentUser;

  // Check if data needs refresh
  bool shouldRefresh() {
    if (_lastFetchTime == null) return true;
    final now = DateTime.now();
    return now.difference(_lastFetchTime!) > const Duration(seconds: 30);
  }
}