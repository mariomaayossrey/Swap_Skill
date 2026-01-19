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

  List<ChatRoom> _currentRooms = [];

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

  // ==========================
  // CHAT ROOMS (REALTIME)
  // ==========================
  void loadChatRooms() {
    emit(ChatLoading());
    _chatRoomsSub?.cancel();

    final uid = _repository.getCurrentUserId();

    _chatRoomsSub = _getChatRoomsUseCase().listen(
          (rooms) {
        final visibleRooms = rooms.where((room) {
          final deletedFor = room.deletedFor ?? {};
          return deletedFor[uid] != true;
        }).toList();

        _currentRooms = visibleRooms;
        emit(ChatRoomsLoaded(visibleRooms));
      },
      onError: (e) {
        emit(ChatError('Failed to load chats: $e'));
      },
    );
  }

  // ==========================
  // MESSAGES
  // ==========================
  void loadMessages(String roomId) {
    _messagesSub?.cancel();

    _messagesSub = _getMessagesUseCase(roomId).listen(
          (messages) {
        emit(MessagesLoaded(messages, roomId));
        _repository.markMessagesAsRead(roomId);
      },
      onError: (e) {
        emit(ChatError('Failed to load messages: $e'));
      },
    );
  }

  // ==========================
  // SEND MESSAGE
  // ==========================
  Future<void> sendMessage(String roomId, String text) async {
    if (text.trim().isEmpty) return;

    try {
      emit(MessageSending());
      await _sendMessageUseCase(roomId: roomId, text: text.trim());
    } catch (e) {
      emit(MessageError('Failed to send message: $e'));
    }
  }

  // ==========================
  // START CHAT - THIS IS THE METHOD YOU'RE CALLING
  // ==========================
  Future<String> startChat(String otherUserId) async {
    try {
      return await _getOrCreateChatRoomUseCase(otherUserId);
    } catch (e) {
      emit(ChatError('Failed to start chat: $e'));
      rethrow;
    }
  }

  Future<ChatRoom?> getChatRoom(String roomId) async {
    return await _repository.getChatRoom(roomId);
  }

  // ==========================
  // DELETE CHAT FOR ME
  // ==========================
  Future<bool> deleteChatForMe(String chatRoomId) async {
    try {
      // Optimistic UI update
      _currentRooms.removeWhere((room) => room.id == chatRoomId);
      emit(ChatRoomsLoaded(List.from(_currentRooms)));

      // Execute deletion
      await _deleteChatForMeUseCase(chatRoomId);

      // IMPORTANT: Don't reload chat rooms immediately
      // Let the real-time stream handle the update
      return true;
    } catch (e) {
      // On error, reload to restore correct state
      loadChatRooms();
      emit(ChatError('Failed to delete chat: $e'));
      return false;
    }
  }

  // ==========================
  // GET CHAT ROOMS LIST (for UI access)
  // ==========================
  List<ChatRoom> getCurrentRooms() {
    return List.from(_currentRooms);
  }

  // ==========================
  // CONNECTED PEOPLE
  // ==========================
  Future<List<ChatUser>> getConnectedPeople() async {
    try {
      return await _getConnectedPeopleUseCase();
    } catch (e) {
      emit(ChatError('Failed to load connected people: $e'));
      return [];
    }
  }

  // ==========================
  // DISPOSE
  // ==========================
  @override
  Future<void> close() {
    _chatRoomsSub?.cancel();
    _messagesSub?.cancel();
    _currentRooms.clear();
    return super.close();
  }
}