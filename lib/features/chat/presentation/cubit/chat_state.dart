

import '../../data/models/ChatRoom.dart';
import '../../data/models/Message.dart';

abstract class ChatState {
  const ChatState();
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatRoomsLoaded extends ChatState {
  final List<ChatRoom> chatRooms;

  const ChatRoomsLoaded(this.chatRooms);
}

class MessagesLoaded extends ChatState {
  final List<Message> messages;
  final String roomId;

  const MessagesLoaded(this.messages, this.roomId);
}

class MessageSending extends ChatState {}

class MessageError extends ChatState {
  final String message;

  const MessageError(this.message);
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);
}