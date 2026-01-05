
import '../repositories/ChatRepositoryInterface.dart';

class GetOrCreateChatRoomUseCase {
  final ChatRepositoryInterface _repository;

  GetOrCreateChatRoomUseCase(this._repository);

  Future<String> call(String otherUserId) {
    return _repository.getOrCreateChatRoom(otherUserId);
  }
}