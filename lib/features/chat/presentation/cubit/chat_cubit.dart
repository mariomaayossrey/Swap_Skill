import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/ChatRoom.dart';
import '../../data/models/ChatUser.dart';
import '../../data/models/Message.dart';
import '../../domain/UseCases/DeleteChatForMe.dart';
import '../../domain/UseCases/GetChatRoom.dart';
import '../../domain/UseCases/GetConnectedPeople.dart';
import '../../domain/UseCases/GetMessages.dart';
import '../../domain/UseCases/GetOrCreateChatRoom.dart';
import '../../domain/UseCases/SendMessage.dart';
import '../../domain/repositories/ChatRepositoryInterface.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final GetChatRoomsUseCase _getChatRoomsUseCase;
  final GetMessagesUseCase _getMessagesUseCase;
  final SendMessageUseCase _sendMessageUseCase;
  final GetOrCreateChatRoomUseCase _getOrCreateChatRoomUseCase;
  final GetConnectedPeopleUseCase _getConnectedPeopleUseCase;
  final DeleteChatForMeUseCase _deleteChatForMeUseCase;
  final ChatRepositoryInterface _repository;

  StreamSubscription<List<ChatRoom>>? _chatRoomsSub;
  StreamSubscription<List<Message>>? _messagesSub;

  bool _loadRetryScheduled = false; // prevent runaway retries

  ChatCubit({
    required GetChatRoomsUseCase getChatRoomsUseCase,
    required GetMessagesUseCase getMessagesUseCase,
    required SendMessageUseCase sendMessageUseCase,
    required GetOrCreateChatRoomUseCase getOrCreateChatRoomUseCase,
    required GetConnectedPeopleUseCase getConnectedPeopleUseCase,
    required DeleteChatForMeUseCase deleteChatForMeUseCase,
    required ChatRepositoryInterface repository,
  })  : _getChatRoomsUseCase = getChatRoomsUseCase,
        _getMessagesUseCase = getMessagesUseCase,
        _sendMessageUseCase = sendMessageUseCase,
        _getOrCreateChatRoomUseCase = getOrCreateChatRoomUseCase,
        _getConnectedPeopleUseCase = getConnectedPeopleUseCase,
        _deleteChatForMeUseCase = deleteChatForMeUseCase,
        _repository = repository,
        super(ChatInitial());

  // =========================
  // Load chat rooms (ONCE)
  // =========================
  void loadChatRooms() {
    emit(ChatLoading());
    _chatRoomsSub?.cancel();

    try {
      final stream = _getChatRoomsUseCase();
      _chatRoomsSub = stream.listen(
        (chatRooms) {
          print('🔔 ChatCubit: loadChatRooms emitted ${chatRooms.length} rooms');
          // Reset retry flag on successful emission
          _loadRetryScheduled = false;
          emit(ChatRoomsLoaded(chatRooms));
        },
        onError: (error) {
          print('❌ ChatCubit: error in chat rooms stream: $error');
          emit(ChatError('Error loading chat rooms: $error'));
        },
      );
    } catch (e) {
      print('❌ ChatCubit: failed to start chat rooms stream: $e');
      emit(ChatError('Failed to start chat rooms stream: $e'));

      // Schedule a single retry after a short delay to handle transient auth timing
      if (!_loadRetryScheduled) {
        _loadRetryScheduled = true;
        Future.delayed(const Duration(milliseconds: 600), () {
          try {
            if (!isClosed) loadChatRooms();
          } catch (err) {
            print('⚠️ ChatCubit: retry failed: $err');
          }
        });
      }
    }
  }

  // =========================
  // Load messages (no loading state)
  // =========================
  void loadMessages(String roomId) {
    _messagesSub?.cancel();

    _messagesSub = _getMessagesUseCase(roomId).listen(
          (messages) {
        emit(MessagesLoaded(messages, roomId));
        _repository.markMessagesAsRead(roomId);
      },
      onError: (error) {
        emit(ChatError('Error loading messages: $error'));
      },
    );
  }

  Future<ChatRoom?> getChatRoom(String roomId) async {
    return await _repository.getChatRoom(roomId);
  }

  // =========================
  // Send message
  // =========================
  Future<void> sendMessage(String roomId, String text) async {
    if (text.trim().isEmpty) return;

    try {
      emit(MessageSending());
      await _sendMessageUseCase(
        roomId: roomId,
        text: text.trim(),
      );
    } catch (e) {
      emit(MessageError('Failed to send message: $e'));
    }
  }

  // =========================
  // Start chat
  // =========================
  Future<String> startChat(String otherUserId) async {
    try {
      return await _getOrCreateChatRoomUseCase(otherUserId);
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
      final roomId = await _getOrCreateChatRoomUseCase(otherUserId);
      return await _repository.getChatRoom(roomId);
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
      return await _getConnectedPeopleUseCase();
    } catch (e) {
      emit(ChatError('Failed to load connected people: $e'));
      return [];
    }
  }

  // =========================
  // Delete chat (soft delete - stream handles update)
  // =========================
  Future<void> deleteChatForMe(String chatRoomId) async {
    try {
      await _deleteChatForMeUseCase(chatRoomId);
    } catch (e) {
      emit(ChatError('Failed to delete chat: $e'));
    }
  }

  // =========================
  // Helpers
  // =========================
  String? getCurrentUserId() {
    return _repository.getCurrentUserId();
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
