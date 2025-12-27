import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../repository/chat_repository.dart';
import '../models/chat_room.dart';
import '../models/message.dart';
import '../models/chat_user.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepository;

  StreamSubscription<List<ChatRoom>>? _chatRoomsSub;
  StreamSubscription<List<Message>>? _messagesSub;

  ChatCubit(this._chatRepository) : super(ChatInitial());

  // =========================
  // Load chat rooms (stream)
  // =========================
  void loadChatRooms() {
    emit(ChatLoading());
    _chatRoomsSub?.cancel();

    _chatRoomsSub = _chatRepository.getChatRoomsStream().listen(
          (chatRooms) {
        emit(ChatRoomsLoaded(chatRooms));
      },
      onError: (error) {
        emit(ChatError('Error loading chat rooms: $error'));
      },
    );
  }

  // =========================
  // Load messages
  // =========================
  void loadMessages(String roomId) {
    emit(ChatLoading());
    _messagesSub?.cancel();

    _messagesSub = _chatRepository.getMessagesStream(roomId).listen(
          (messages) {
        emit(MessagesLoaded(messages, roomId));
        _chatRepository.markMessagesAsRead(roomId);
      },
      onError: (error) {
        emit(ChatError('Error loading messages: $error'));
      },
    );
  }

  Future<ChatRoom?> getChatRoom(String roomId) async {
    return await _chatRepository.getChatRoom(roomId);
  }
  // =========================
  // Send message
  // =========================
  Future<void> sendMessage(String roomId, String text) async {
    if (text.trim().isEmpty) return;

    try {
      emit(MessageSending());
      await _chatRepository.sendMessage(
        roomId: roomId,
        text: text.trim(),
      );
      // الـ stream هيحدّث الرسائل تلقائي
    } catch (e) {
      emit(MessageError('Failed to send message: $e'));
      loadMessages(roomId);
    }
  }

  // =========================
  // Start chat
  // =========================
  Future<String> startChat(String otherUserId) async {
    try {
      return await _chatRepository.getOrCreateChatRoom(otherUserId);
    } catch (e) {
      emit(ChatError('Failed to start chat: $e'));
      rethrow;
    }
  }

  // =========================
  // Get or create chat room
  // =========================
  Future<ChatRoom?> getOrCreateChatRoom(String otherUserId) async {
    try {
      // Create chat room (or get existing one)
      final roomId = await _chatRepository.getOrCreateChatRoom(otherUserId);

      // Get the chat room details
      final chatRoom = await _chatRepository.getChatRoom(roomId);

      // The stream will automatically update the UI when the room is created/updated
      // No need to manually update state here - let the stream handle it
      return chatRoom;
    } catch (e) {
      emit(ChatError('Failed to get or create chat room: $e'));
      return null;
    }
  }

  // =========================
  // Get connected people
  // =========================
  Future<List<ChatUser>> getConnectedPeople() async {
    try {
      return await _chatRepository.getConnectedPeople();
    } catch (e) {
      emit(ChatError('Failed to load connected people: $e'));
      return [];
    }
  }

  // =========================
  // Delete chat (for me only)
  // =========================
  Future<void> deleteChatForMe(String chatRoomId) async {
    try {
      await _chatRepository.deleteChatForMe(chatRoomId);

    } catch (e) {
      emit(ChatError('Failed to delete chat: $e'));
    }
  }

  // =========================
  // Helpers
  // =========================
  String? getCurrentUserId() {
    return _chatRepository.getCurrentUserId();
  }

  // =========================
  // Dispose
  // =========================
  @override
  Future<void> close() {
    _chatRoomsSub?.cancel();
    _messagesSub?.cancel();
    return super.close();
  }
}
