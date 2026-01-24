import '../../../../core/entities/UserEntity.dart';
import '../repositories/HomeRepositoryInterface.dart';

class FetchUserDataUseCase {
  final HomeRepository repository;

  FetchUserDataUseCase(this.repository);

  Future<UserEntity?> execute(String userId, {bool forceRefresh = false}) async {
    try {
      return await repository.getUser(userId);
    } catch (e) {
      throw Exception('Failed to fetch user data: $e');
    }
  }
}