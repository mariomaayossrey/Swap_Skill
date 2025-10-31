import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../repository/chat_repository.dart';
import '../models/chat_room.dart';
import '../models/message.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepository;

  ChatCubit(this._chatRepository) : super(ChatInitial());

  // Load user's chat rooms
  void loadChatRooms() {
    emit(ChatLoading());

    try {
      _chatRepository.getChatRoomsStream().listen((chatRooms) {
        emit(ChatRoomsLoaded(chatRooms));
      });
    } catch (e) {
      emit(ChatError('Failed to load chat rooms: $e'));
    }
  }

  // Load messages for a specific chat room
  void loadMessages(String roomId) {
    emit(ChatLoading());

    try {
      _chatRepository.getMessagesStream(roomId).listen((messages) {
        emit(MessagesLoaded(messages, roomId));

        // Mark messages as read when loaded
        _chatRepository.markMessagesAsRead(roomId);
      });
    } catch (e) {
      emit(ChatError('Failed to load messages: $e'));
    }
  }

  // Send a message
  Future<void> sendMessage(String roomId, String text) async {
    if (text.trim().isEmpty) return;

    emit(MessageSending());

    try {
      await _chatRepository.sendMessage(roomId, text.trim());
      emit(MessageSent());
    } catch (e) {
      emit(MessageError('Failed to send message: $e'));
    }
  }

  // Start a new chat
  Future<String> startChat(String otherUserId) async {
    try {
      final roomId = await _chatRepository.getOrCreateChatRoom(otherUserId);
      return roomId;
    } catch (e) {
      emit(ChatError('Failed to start chat: $e'));
      rethrow;
    }
  }
}