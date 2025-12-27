import '../entities/UserEntity.dart';
abstract class HomeRepository {
  Future<UserEntity?> getUser(String userId);
  Future<void> refreshUserData(String userId);
  DateTime? getLastFetchTime();
  bool shouldRefresh();
}