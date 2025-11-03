import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_room.dart';
import '../models/message.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Create or get existing chat room between two users
  Future<String> getOrCreateChatRoom(String otherUserId) async {
    final currentUserId = _auth.currentUser!.uid;
    final participants = [currentUserId, otherUserId]..sort();
    final roomId = participants.join('_');

    try {
      final roomDoc = await _firestore.collection('chatRooms').doc(roomId).get();

      if (!roomDoc.exists) {
        final currentUserData = await _getUserData(currentUserId);
        final otherUserData = await _getUserData(otherUserId);

        await _firestore.collection('chatRooms').doc(roomId).set({
          'participants': participants,
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'participantData': {
            currentUserId: currentUserData,
            otherUserId: otherUserData,
          },
          'unreadCount': {
            currentUserId: 0,
            otherUserId: 0,
          },
          'lastMessage': null,
        });
      }

      return roomId;
    } catch (e) {
      throw Exception('Failed to create chat room: $e');
    }
  }

  // Stream of chat rooms for a specific user
  Stream<List<ChatRoom>> getChatRoomsStream(String userId) {
    try {
      return _firestore
          .collection('chatRooms')
          .where('participants', arrayContains: userId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) =>
          snapshot.docs.map((doc) => ChatRoom.fromFirestore(doc)).toList());
    } catch (e) {
      print('⚠️ Firestore stream error: $e');
      return const Stream.empty();
    }
  }

  // Stream of messages
  Stream<List<Message>> getMessagesStream(String roomId) {
    return _firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList());
  }

  // Send message
  Future<void> sendMessage(String roomId, String text) async {
    try {
      final currentUserId = _auth.currentUser!.uid;
      final message = Message(
        id: '',
        senderId: currentUserId,
        text: text,
        timestamp: DateTime.now(),
      );

      final messageRef = _firestore
          .collection('chatRooms')
          .doc(roomId)
          .collection('messages')
          .doc();

      await messageRef.set(message.toFirestore());

      // Get chat room to find other participant and update unread count
      final chatRoomDoc = await _firestore.collection('chatRooms').doc(roomId).get();
      final chatRoomData = chatRoomDoc.data();

      if (chatRoomData != null) {
        final participants = List<String>.from(chatRoomData['participants'] ?? []);
        final otherUserId = participants.firstWhere((id) => id != currentUserId);

        // Get current unread count for the other user
        final unreadCount = Map<String, dynamic>.from(chatRoomData['unreadCount'] ?? {});
        final currentCount = (unreadCount[otherUserId] as int?) ?? 0;

        // Update chat room with last message and increment unread count
        await _firestore.collection('chatRooms').doc(roomId).update({
          'updatedAt': Timestamp.now(),
          'lastMessage': {
            'text': text,
            'senderId': message.senderId,
            'timestamp': Timestamp.fromDate(message.timestamp),
          },
          'unreadCount.$otherUserId': currentCount + 1,
        });
      }
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Mark messages as read for a specific user
  Future<void> markMessagesAsRead(String roomId, String userId) async {
    try {
      await _firestore.collection('chatRooms').doc(roomId).update({
        'unreadCount.$userId': 0,
      });
    } catch (e) {
      print('Error marking messages as read: $e');
      rethrow;
    }
  }

  // Helper: get user data
  Future<Map<String, dynamic>> _getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        return {
          'name': data['name'] ?? 'Unknown User',
          'email': data['email'] ?? '',
          'photoUrl': data['profileImage'] ?? data['photoUrl'],
          'skillsToTeach': data['skills'] ?? [],
          'skillsToLearn': data['desiredSkills'] ?? [],
          'city': data['city'] ?? '',
          'isOnline': data['isOnline'] ?? false,
          'lastSeen': data['lastSeen'] ?? Timestamp.now(),
        };
      }
    } catch (e) {
      print('Error getting user data: $e');
    }
    return {
      'name': 'Unknown User',
      'email': '',
      'photoUrl': null,
      'skillsToTeach': [],
      'skillsToLearn': [],
      'city': '',
      'isOnline': false,
      'lastSeen': Timestamp.now(),
    };
  }
}