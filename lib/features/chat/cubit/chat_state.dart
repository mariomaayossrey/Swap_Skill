part of 'chat_cubit.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatRoomsLoaded extends ChatState {
  final List<ChatRoom> chatRooms;

  const ChatRoomsLoaded(this.chatRooms);

  @override
  List<Object> get props => [chatRooms];
}

class MessagesLoaded extends ChatState {
  final List<Message> messages;
  final String roomId;

  const MessagesLoaded(this.messages, this.roomId);

  @override
  List<Object> get props => [messages, roomId];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object> get props => [message];
}

class MessageSending extends ChatState {}

class MessageSent extends ChatState {}

class MessageError extends ChatState {
  final String error;

  const MessageError(this.error);

  @override
  List<Object> get props => [error];
}