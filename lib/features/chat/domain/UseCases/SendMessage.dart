
import '../repositories/ChatRepositoryInterface.dart';

class SendMessageUseCase {
  final ChatRepositoryInterface _repository;

  SendMessageUseCase(this._repository);

  Future<void> call({required String roomId, required String text}) {
    return _repository.sendMessage(roomId: roomId, text: text);
  }
}