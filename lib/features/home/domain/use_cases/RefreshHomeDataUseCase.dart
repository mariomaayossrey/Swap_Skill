import '../repositories/HomeRepositoryInterface.dart';

class RefreshHomeDataUseCase {
  final HomeRepository repository;

  RefreshHomeDataUseCase(this.repository);

  Future<void> execute(String userId) async {
    await repository.refreshUserData(userId);
  }
}