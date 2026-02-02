import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/entities/UserEntity.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../domain/repositories/HomeRepositoryInterface.dart';
import '../mappers/UserMapper.dart';

class HomeRepositoryImpl implements HomeRepository {
  final FirebaseUserService userService;

  HomeRepositoryImpl({required this.userService});

  @override
  Future<UserEntity?> getUser(String userId) async {
    final userModel;
    try {
      print('[HomeRepository] Fetching user data for: $userId');

       userModel = await userService.getUser(userId);
      if (userModel != null) {
        final userEntity = UserMapper.toEntity(userModel);
        return userEntity;
      }

      print('[HomeRepository] User not found in Firestore, trying auth data...');

      final auth = FirebaseAuth.instance;
      final currentUser = auth.currentUser;



      return null;
    } catch (e) {
      print('[HomeRepository] Error fetching user: $e');

      final auth = FirebaseAuth.instance;

      rethrow;
    }
  }



  @override
  Future<void> refreshUserData(String userId) async {
    print('[HomeRepository] Force refreshing user data');
    await getUser(userId);
  }
}