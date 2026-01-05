

import '../../data/models/ChatUser.dart';
import '../repositories/ChatRepositoryInterface.dart';

class GetConnectedPeopleUseCase {
  final ChatRepositoryInterface _repository;

  GetConnectedPeopleUseCase(this._repository);

  Future<List<ChatUser>> call() {
    return _repository.getConnectedPeople();
  }
}