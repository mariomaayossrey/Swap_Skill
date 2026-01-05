import '../../data/models/Message.dart';
import '../repositories/ChatRepositoryInterface.dart';

class GetMessagesUseCase {
  final ChatRepositoryInterface _repository;

  GetMessagesUseCase(this._repository);

  Stream<List<Message>> call(String roomId) {
    return _repository.getMessagesStream(roomId);
  }
}