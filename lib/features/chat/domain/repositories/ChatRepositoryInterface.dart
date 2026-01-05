import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/models/ChatRoom.dart';
import '../../data/models/ChatUser.dart';
import '../../data/models/Message.dart';


abstract class ChatRepositoryInterface {
  String? get currentUserId;

  Future<String> getOrCreateChatRoom(String otherUserId);
  Stream<List<ChatRoom>> getChatRoomsStream();
  Stream<List<Message>> getMessagesStream(String roomId);
  Stream<QuerySnapshot> getChatStream(String groupChatId, int limit);
  Future<void> sendMessage({required String roomId, required String text});
  Future<void> markMessagesAsRead(String roomId);
  Future<void> deleteChatForMe(String chatId);
  Future<ChatUser?> getUserById(String userId);
  Future<ChatRoom?> getChatRoom(String roomId);
  Future<List<ChatUser>> getConnectedPeople();
  String? getCurrentUserId();
}