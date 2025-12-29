import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/chat_room.dart';
import '../models/message.dart';
import '../models/chat_user.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUserId => _auth.currentUser!.uid;

  // =========================
  // Create or get chat room
  // =========================
  Future<String> getOrCreateChatRoom(String otherUserId) async {
    final participants = [currentUserId, otherUserId]..sort();
    final roomId = participants.join('_');

    final roomRef = _firestore.collection('chatRooms').doc(roomId);
    final roomDoc = await roomRef.get();

    if (!roomDoc.exists) {
      await roomRef.set({
        'participants': participants,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'lastMessage': null,
        'unreadCount': {
          currentUserId: 0,
          otherUserId: 0,
        },
        'deletedFor': {
          currentUserId: false,
          otherUserId: false,
        },
      });
    }

    return roomId;
  }

  // =========================
  // Chat rooms stream
  // =========================
  Stream<List<ChatRoom>> getChatRoomsStream() {
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: currentUserId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
          snapshot.docs.map((e) => ChatRoom.fromFirestore(e)).toList(),
    );
  }

  // =========================
  // Messages stream
  // =========================
  Stream<List<Message>> getMessagesStream(String roomId) {
    return _firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map(
          (snapshot) =>
          snapshot.docs.map((e) => Message.fromFirestore(e)).toList(),
    );
  }

  // =========================
  // Send message
  // =========================
  Future<void> sendMessage({
    required String roomId,
    required String text,
  }) async {
    final roomRef = _firestore.collection('chatRooms').doc(roomId);

    final message = Message(
      id: '',
      senderId: currentUserId,
      text: text,
      timestamp: DateTime.now(),
    );

    // add message
    await roomRef.collection('messages').add(message.toFirestore());

    // get room data
    final roomSnap = await roomRef.get();
    final data = roomSnap.data()!;

    final participants = List<String>.from(data['participants']);
    final receiverId =
    participants.firstWhere((id) => id != currentUserId);

    final unreadCount =
    Map<String, dynamic>.from(data['unreadCount'] ?? {});
    final currentUnread = unreadCount[receiverId] ?? 0;

    // update room
    await roomRef.update({
      'updatedAt': Timestamp.now(),
      'lastMessage': {
        'text': text,
        'senderId': currentUserId,
        'timestamp': Timestamp.fromDate(message.timestamp),
      },
      'unreadCount.$receiverId': currentUnread + 1,
      'deletedFor.$currentUserId': false,
      'deletedFor.$receiverId': false,
    });
  }

  // =========================
  // Mark as read
  // =========================
  Future<void> markMessagesAsRead(String roomId) async {
    await _firestore.collection('chatRooms').doc(roomId).update({
      'unreadCount.$currentUserId': 0,
    });
  }

  // =========================
  // Delete chat (for me only)
  // =========================
  Future<void> deleteChatForMe(String chatId) async {
    await _firestore.collection('chatRooms').doc(chatId).update({
      'deletedFor.$currentUserId': true,
    });
  }

  // =========================
  // Get user
  // =========================
  Future<ChatUser?> getUserById(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return ChatUser.fromFirestore(doc.data()!, userId);
  }

  Future<ChatRoom?> getChatRoom(String roomId) async {
    final doc = await _firestore.collection('chatRooms').doc(roomId).get();
    if (doc.exists) {
      return ChatRoom.fromFirestore(doc);
    }
    return null;
  }

  Future<List<ChatUser>> getConnectedPeople() async {
    // لو مش محتاج، ممكن تحذف references في Cubit
    return []; // مؤقتًا لتجنب الأخطاء
  }

  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

}
