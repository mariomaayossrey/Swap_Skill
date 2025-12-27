import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../domain/entities/UserEntity.dart';
import '../../domain/repositories/HomeRepositoryInterface.dart';
import '../mappers/UserMapper.dart';

class HomeRepositoryImpl implements HomeRepository {
  final FirebaseUserService userService;
  DateTime? _lastFetchTime;
  bool _isLoading = false;

  HomeRepositoryImpl({required this.userService});

  @override
  Future<UserEntity?> getUser(String userId) async {
    if (_isLoading) return null;

    _isLoading = true;
    try {
      print('[HomeRepository] Fetching user data for: $userId');

      final userModel = await userService.getUser(userId);
      if (userModel != null) {
        final userEntity = UserMapper.toEntity(userModel);
        _lastFetchTime = DateTime.now();
        return userEntity;
      }

      print('[HomeRepository] User not found in Firestore, trying auth data...');

      final auth = FirebaseAuth.instance;
      final currentUser = auth.currentUser;

      if (currentUser != null && currentUser.uid == userId) {

        final userEntity = UserEntity.defaultEntity(
          id: userId,
          email: currentUser.email,
          username: currentUser.displayName,
        );
        _lastFetchTime = DateTime.now();
        return userEntity;
      }

      return null;
    } catch (e) {
      print('[HomeRepository] Error fetching user: $e');

      final auth = FirebaseAuth.instance;
      final currentUser = auth.currentUser;
      if (currentUser != null && currentUser.uid == userId) {
        return UserEntity.defaultEntity(
          id: userId,
          email: currentUser.email,
          username: currentUser.displayName,
        );
      }

      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  @override
  Future<void> refreshUserData(String userId) async {
    print('[HomeRepository] Force refreshing user data');
    _lastFetchTime = null;
    await getUser(userId);
  }

  @override
  DateTime? getLastFetchTime() => _lastFetchTime;

  @override
  bool shouldRefresh() {
    if (_lastFetchTime == null) return true;
    final now = DateTime.now();
    return now.difference(_lastFetchTime!) > const Duration(seconds: 30);
  }
}