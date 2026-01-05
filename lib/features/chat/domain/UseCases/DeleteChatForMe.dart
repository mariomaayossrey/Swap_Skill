import '../repositories/ChatRepositoryInterface.dart';

class DeleteChatForMeUseCase {
  final ChatRepositoryInterface _repository;

  DeleteChatForMeUseCase(this._repository);

  Future<void> call(String chatId) {
    return _repository.deleteChatForMe(chatId);
  }
}