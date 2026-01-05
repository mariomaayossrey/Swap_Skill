import '../../data/models/ChatRoom.dart';
import '../repositories/ChatRepositoryInterface.dart';


class GetChatRoomsUseCase {
  final ChatRepositoryInterface _repository;

  GetChatRoomsUseCase(this._repository);

  Stream<List<ChatRoom>> call() {
    return _repository.getChatRoomsStream();
  }
}