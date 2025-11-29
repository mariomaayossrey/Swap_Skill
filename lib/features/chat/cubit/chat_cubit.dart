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

  // Load user's chat rooms
  void loadChatRooms(String userId) {
    emit(ChatLoading());
    _chatRoomsSub?.cancel();

    try {
      _chatRoomsSub = _chatRepository.getChatRoomsStream(userId).listen(
            (chatRooms) {
          emit(ChatRoomsLoaded(chatRooms));
        },
        onError: (error) {
          emit(ChatError('Error loading chat rooms: $error'));
        },
      );
    } catch (e) {
      emit(ChatError('Failed to load chat rooms: $e'));
    }
  }

  // Load messages for a specific chat room
  void loadMessages(String roomId) {
    emit(ChatLoading());
    _messagesSub?.cancel();

    try {
      _messagesSub = _chatRepository.getMessagesStream(roomId).listen(
            (messages) {
          emit(MessagesLoaded(messages, roomId));
          // Mark messages as read when loading them
          final currentUserId = _chatRepository.getCurrentUserId();
          if (currentUserId != null) {
            _chatRepository.markMessagesAsRead(roomId, currentUserId);
          }
        },
        onError: (error) {
          emit(ChatError('Error loading messages: $error'));
        },
      );
    } catch (e) {
      emit(ChatError('Failed to load messages: $e'));
    }
  }

  // Send a message
  Future<void> sendMessage(String roomId, String text) async {
    if (text.trim().isEmpty) return;

    try {
      // Emit sending state for better UX
      emit(MessageSending());
      await _chatRepository.sendMessage(roomId, text.trim());
      // State will be updated via stream listener
    } catch (e) {
      emit(MessageError('Failed to send message: $e'));
      // Reload messages to get back to correct state
      loadMessages(roomId);
    }
  }

  // Start a new chat
  Future<String> startChat(String otherUserId) async {
    try {
      return await _chatRepository.getOrCreateChatRoom(otherUserId);
    } catch (e) {
      emit(ChatError('Failed to start chat: $e'));
      rethrow;
    }
  }

  // Get or create chat room with a person
  Future<ChatRoom?> getOrCreateChatRoom(String otherUserId) async {
    try {
      final roomId = await _chatRepository.getOrCreateChatRoom(otherUserId);
      final roomDoc = await _chatRepository.getChatRoom(roomId);
      return roomDoc;
    } catch (e) {
      emit(ChatError('Failed to get or create chat room: $e'));
      return null;
    }
  }

  // Get all connected people (friends)
  Future<List<ChatUser>> getConnectedPeople() async {
    try {
      return await _chatRepository.getConnectedPeople();
    } catch (e) {
      emit(ChatError('Failed to load connected people: $e'));
      return [];
    }
  }

  // Mark messages as read for a specific user
  void markMessagesAsRead(String chatRoomId, String userId) {
    try {
      _chatRepository.markMessagesAsRead(chatRoomId, userId);
      // Refresh chat rooms to update unread counts
      final currentUserId = _chatRepository.getCurrentUserId();
      if (currentUserId != null) {
        loadChatRooms(currentUserId);
      }
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  // Get current user ID from repository
  String? getCurrentUserId() {
    return _chatRepository.getCurrentUserId();
  }

  // Fixed deleteChatRoom method
  Future<void> deleteChatRoom(String chatRoomId, String currentUserId) async {
    try {
      emit(ChatLoading());

      // Delete the chat room from database
      await _chatRepository.deleteChatRoom(chatRoomId);

      // Option 1: Reload chat rooms using the stream (remove await)
      loadChatRooms(currentUserId);

      // The stream listener will automatically emit ChatRoomsLoaded with updated list

    } catch (e) {
      emit(ChatError('Failed to delete chat: $e'));
    }
  }

  // Alternative delete method if you prefer direct approach:
  Future<void> deleteChatRoomAlternative(String chatRoomId, String currentUserId) async {
    try {
      emit(ChatLoading());

      // Delete the chat room from database
      await _chatRepository.deleteChatRoom(chatRoomId);

      // Get updated chat rooms list directly
      final updatedChatRooms = await _chatRepository.getAllChatRoomsForCurrentUser(currentUserId);
      emit(ChatRoomsLoaded(updatedChatRooms));

    } catch (e) {
      emit(ChatError('Failed to delete chat: $e'));
    }
  }

  @override
  Future<void> close() {
    _chatRoomsSub?.cancel();
    _messagesSub?.cancel();
    return super.close();
  }
}