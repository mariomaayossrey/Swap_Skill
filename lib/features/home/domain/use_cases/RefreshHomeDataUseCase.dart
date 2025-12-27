import '../repositories/HomeRepositoryInterface.dart';

class RefreshHomeDataUseCase {
  final HomeRepository repository;

  RefreshHomeDataUseCase(this.repository);

  Future<void> execute(String userId) async {
    try {
      await repository.refreshUserData(userId);
    } catch (e) {
      throw Exception('Failed to refresh home data: $e');
    }
  }
}