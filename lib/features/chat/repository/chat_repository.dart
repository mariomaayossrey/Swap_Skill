import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/chat_room.dart';
import '../models/message.dart';
import '../models/chat_user.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Nullable getter (safer). Use _requireUserId() inside methods that need a signed-in user.
  String? get currentUserId => _auth.currentUser?.uid;

  // Helper that throws a clear error if there is no signed-in user.
  String _requireUserId() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('No current user. Make sure user is signed in.');
    return uid;
  }

  // =========================
  // Create or get chat room
  // =========================
  Future<String> getOrCreateChatRoom(String otherUserId) async {
    final currentUserId = _requireUserId();
    final participants = [currentUserId, otherUserId]..sort();
    final roomId = participants.join('_');

    try {
      final roomDoc = await _firestore.collection('chatRooms').doc(roomId).get();

      if (!roomDoc.exists) {
        // Create new room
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
          'deletedFor':{
            currentUserId: false,
            otherUserId: false
          },
        });
      } else {
        // Room already exists - update participantData to ensure it's current
        final currentUserData = await _getUserData(currentUserId);
        final otherUserData = await _getUserData(otherUserId);

        await _firestore.collection('chatRooms').doc(roomId).update({
          'participantData.$currentUserId': currentUserData,
          'participantData.$otherUserId': otherUserData,
          'deletedFor.$currentUserId': false,
          'deletedFor.$otherUserId': false,
        });
      }

      return roomId;
    } catch (e) {
      throw Exception('Failed to create chat room: $e');
    }
  }

  // =========================
  // Chat rooms stream
  // =========================
  Stream<List<ChatRoom>> getChatRoomsStream() {
    final uid = _requireUserId();
    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((e) => ChatRoom.fromFirestore(e)).toList());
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

  // Alternative stream that reads from the top-level messages collection
  // (messages/{groupChatId}/{groupChatId}). This matches the structure used
  // elsewhere if you prefer a top-level messages collection. Use whichever
  // stream matches your Firestore layout.
  Stream<QuerySnapshot> getChatStream(String groupChatId, int limit) {
    return _firestore
        .collection('messages') // replace with FirestoreConstants.pathMessageCollection if available
        .doc(groupChatId)
        .collection(groupChatId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }

  // =========================
  // Send message
  // =========================
  Future<void> sendMessage({
    required String roomId,
    required String text,
  }) async {
    final uid = _requireUserId();
    final roomRef = _firestore.collection('chatRooms').doc(roomId);

    final message = Message(id: '', senderId: uid, text: text, timestamp: DateTime.now());

    // add message to room-specific messages subcollection
    await roomRef.collection('messages').add(message.toFirestore());

    // Also write to top-level messages/{roomId}/{roomId} to keep both structures in sync
    try {
      await _firestore.collection('messages').doc(roomId).collection(roomId).add(message.toFirestore());
    } catch (e) {
      // Non-fatal: if top-level messages path doesn't exist or permissions differ, continue
      print('Warning: failed to write to top-level messages collection: $e');
    }

    // get room data
    final roomSnap = await roomRef.get();
    final data = roomSnap.data();
    if (data == null) return;

    final participants = List<String>.from(data['participants'] ?? []);
    final receiverId = participants.firstWhere((id) => id != uid, orElse: () => '');
    if (receiverId.isEmpty) return; // malformed room, nothing to update

    // Use atomic increment to avoid race conditions
    await roomRef.update({
      'updatedAt': Timestamp.now(),
      'lastMessage': {
        'text': text,
        'senderId': uid,
        'timestamp': Timestamp.fromDate(message.timestamp),
      },
      'unreadCount.$receiverId': FieldValue.increment(1),
      'deletedFor.$uid': false,
      'deletedFor.$receiverId': false,
    });
  }

  // =========================
  // Mark as read
  // =========================
  Future<void> markMessagesAsRead(String roomId) async {
    final uid = _requireUserId();
    await _firestore.collection('chatRooms').doc(roomId).update({
      'unreadCount.$uid': 0,
    });
  }

  // =========================
  // Delete chat (for me only)
  // =========================
  Future<void> deleteChatForMe(String chatId) async {
    final uid = _requireUserId();
    await _firestore.collection('chatRooms').doc(chatId).update({
      'deletedFor.$uid': true,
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
    final currentUserId = _requireUserId();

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
          if (userData == null) {
            print('⚠️ Skipping user $userId because no profile data found');
            continue;
          }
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

  Future<Map<String, dynamic>?> _getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = Map<String, dynamic>.from(doc.data() ?? {});

        // Handle lastSeen
        DateTime? lastSeenDate;
        final lastSeenData = data['lastSeen'];
        if (lastSeenData is Timestamp) {
          lastSeenDate = lastSeenData.toDate();
        } else if (lastSeenData is DateTime) {
          lastSeenDate = lastSeenData;
        } else {
          lastSeenDate = null;
        }
        return {
          'id': doc.id,
          'email': data['email'] ?? '',
          'name': data['username'] ?? 'Unknown User',
          'bio': data['bio'],
          'skills': List<String>.from(data['skills'] ?? []),
          'skillsWantToLearn': List<String>.from(data['skillsWantToLearn'] ?? []),
          'profileImageBase64': data['profileImageBase64'],
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          'connections': List<String>.from(data['connections'] ?? []),
          'lastSeen': lastSeenDate,
          'isOnline': data['isOnline'] ?? false,
        };

      }
    } catch (e) {
      print('Error getting user data for $userId: $e');
    }

    return null;
  }

  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

}
