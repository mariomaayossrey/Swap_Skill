import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_room.dart';
import '../models/message.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get or create chat room between two users
  Future<String> getOrCreateChatRoom(String otherUserId) async {
    final currentUserId = _auth.currentUser!.uid;
    final participants = [currentUserId, otherUserId]..sort();
    final roomId = participants.join('_');

    try {
      final roomDoc = await _firestore.collection('chatRooms').doc(roomId).get();

      if (!roomDoc.exists) {
        // Get user data for both participants
        final currentUserData = await _getUserData(currentUserId);
        final otherUserData = await _getUserData(otherUserId);

        // Create new chat room
        await _firestore.collection('chatRooms').doc(roomId).set({
          'participants': participants,
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'participantData': {
            currentUserId: currentUserData,
            otherUserId: otherUserData,
          },
        });
      }

      return roomId;
    } catch (e) {
      throw Exception('Failed to create chat room: $e');
    }
  }

  // Get chat room by ID
  Future<ChatRoom?> getChatRoomById(String roomId) async {
    try {
      final roomDoc = await _firestore.collection('chatRooms').doc(roomId).get();
      if (roomDoc.exists) {
        return ChatRoom.fromFirestore(roomDoc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get chat room: $e');
    }
  }

  // Send message
  Future<void> sendMessage(String roomId, String text) async {
    try {
      final message = Message(
        id: '', // Firestore will generate ID
        senderId: _auth.currentUser!.uid,
        text: text,
        timestamp: DateTime.now(),
      );

      // Add message to subcollection
      await _firestore
          .collection('chatRooms')
          .doc(roomId)
          .collection('messages')
          .add(message.toFirestore());

      // Update last message and timestamp
      await _firestore.collection('chatRooms').doc(roomId).update({
        'updatedAt': Timestamp.now(),
        'lastMessage': {
          'text': text,
          'senderId': message.senderId,
          'timestamp': Timestamp.fromDate(message.timestamp),
        },
      });

    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Stream of messages for a chat room
  Stream<List<Message>> getMessagesStream(String roomId) {
    return _firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Message.fromFirestore(doc))
        .toList());
  }

  // Stream of chat rooms for current user
  Stream<List<ChatRoom>> getChatRoomsStream() {
    final currentUserId = _auth.currentUser!.uid;

    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: currentUserId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ChatRoom.fromFirestore(doc))
        .toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String roomId) async {
    final currentUserId = _auth.currentUser!.uid;

    try {
      final messagesSnapshot = await _firestore
          .collection('chatRooms')
          .doc(roomId)
          .collection('messages')
          .where('senderId', isNotEqualTo: currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();

      for (final doc in messagesSnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  // Helper method to get user data
  Future<Map<String, dynamic>> _getUserData(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data() ?? {};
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
      } else {
        // Return default data if user doesn't exist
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
    } catch (e) {
      print('Error getting user data: $e');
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

  // Get user data by ID
  Future<Map<String, dynamic>> getUserData(String userId) async {
    return await _getUserData(userId);
  }

  // Update user online status
  Future<void> updateUserOnlineStatus(bool isOnline) async {
    final currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore.collection('users').doc(currentUserId).update({
        'isOnline': isOnline,
        'lastSeen': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating online status: $e');
    }
  }
}