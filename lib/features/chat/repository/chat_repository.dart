import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_room.dart';
import '../models/message.dart';
import '../models/chat_user.dart';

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

  // Get chat room by ID
  Future<ChatRoom?> getChatRoom(String roomId) async {
    try {
      final doc = await _firestore.collection('chatRooms').doc(roomId).get();
      if (doc.exists) {
        return ChatRoom.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get chat room: $e');
    }
  }

  // Get all connected people (friends who accepted friend requests)
  Future<List<ChatUser>> getConnectedPeople() async {
    final currentUserId = _auth.currentUser!.uid;

    try {
      // Get all friend requests where current user is involved and status is 'accepted'
      final sentRequestsQuery = await _firestore
          .collection('friend_requests')
          .where('senderId', isEqualTo: currentUserId)
          .where('status', isEqualTo: 'accepted')
          .get();

      final receivedRequestsQuery = await _firestore
          .collection('friend_requests')
          .where('receiverId', isEqualTo: currentUserId)
          .where('status', isEqualTo: 'accepted')
          .get();

      final connectedUserIds = <String>{};

      // Process sent requests (you sent and they accepted)
      for (final doc in sentRequestsQuery.docs) {
        final data = doc.data();
        final receiverId = data['receiverId'];
        if (receiverId != null && receiverId != currentUserId) {
          connectedUserIds.add(receiverId);
        }
      }

      // Process received requests (they sent and you accepted)
      for (final doc in receivedRequestsQuery.docs) {
        final data = doc.data();
        final senderId = data['senderId'];
        if (senderId != null && senderId != currentUserId) {
          connectedUserIds.add(senderId);
        }
      }

      print('🔍 Found ${connectedUserIds.length} connected users: $connectedUserIds');

      // If no connected users found via friend requests, fallback to chat rooms
      if (connectedUserIds.isEmpty) {
        print('🔄 No friend requests found, falling back to chat rooms...');
        final chatRoomsQuery = await _firestore
            .collection('chatRooms')
            .where('participants', arrayContains: currentUserId)
            .get();

        for (final doc in chatRoomsQuery.docs) {
          final data = doc.data();
          final participants = List<String>.from(data['participants'] ?? []);
          final otherUserId = participants.firstWhere(
                (id) => id != currentUserId,
            orElse: () => '',
          );

          if (otherUserId.isNotEmpty) {
            connectedUserIds.add(otherUserId);
          }
        }
        print('🔄 Found ${connectedUserIds.length} users from chat rooms');
      }

      // Get user data for all connected users
      final connectedPeople = <ChatUser>[];
      for (final userId in connectedUserIds) {
        try {
          final userData = await _getUserData(userId);
          final chatUser = ChatUser.fromFirestore(userData, userId);
          connectedPeople.add(chatUser);
          print('✅ Loaded user: ${chatUser.name} ($userId) - Online: ${chatUser.isOnline} - Last Seen: ${chatUser.lastSeen}');
        } catch (e) {
          print('❌ Error loading user data for $userId: $e');
        }
      }

      // Sort by online status and name
      connectedPeople.sort((a, b) {
        if (a.isOnline != b.isOnline) {
          return a.isOnline ? -1 : 1;
        }
        return a.name.compareTo(b.name);
      });

      print('🎯 Total connected people loaded: ${connectedPeople.length}');
      return connectedPeople;
    } catch (e) {
      print('❌ Error in getConnectedPeople: $e');
      throw Exception('Failed to load connected people: $e');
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

  // Helper: get user data with proper lastSeen handling
  Future<Map<String, dynamic>> _getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data() ?? {};

        // Handle lastSeen properly - it could be Timestamp, DateTime, or null
        dynamic lastSeenData = data['lastSeen'];
        Timestamp? lastSeenTimestamp;

        if (lastSeenData is Timestamp) {
          lastSeenTimestamp = lastSeenData;
        } else if (lastSeenData is DateTime) {
          lastSeenTimestamp = Timestamp.fromDate(lastSeenData);
        } else if (lastSeenData != null) {
          // Try to parse if it's a string or other format
          try {
            lastSeenTimestamp = Timestamp.now();
          } catch (e) {
            print('Error parsing lastSeen for user $userId: $e');
            lastSeenTimestamp = null;
          }
        }

        return {
          'name': data['name'] ?? 'Unknown User',
          'email': data['email'] ?? '',
          'photoUrl': data['profileImage'] ?? data['photoUrl'],
          'skillsToTeach': data['skills'] ?? [],
          'skillsToLearn': data['desiredSkills'] ?? [],
          'city': data['city'] ?? '',
          'isOnline': data['isOnline'] ?? false,
          'lastSeen': lastSeenTimestamp,
        };
      }
    } catch (e) {
      print('Error getting user data: $e');
    }

    // Return default data if user not found or error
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