import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/utils/notifications.dart';
import '../../domain/repositories/ChatRepositoryInterface.dart';
import '../models/ChatRoom.dart';
import '../models/ChatUser.dart';
import '../models/Message.dart';

class ChatRepository implements ChatRepositoryInterface {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  String _requireUserId() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('No current user. Make sure user is signed in.');
    return uid;
  }

  @override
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
          'deletedFor': {
            currentUserId: false,
            otherUserId: false
          },
        });
      } else {
        // Room already exists - reactivate if it was deleted
        final roomData = roomDoc.data();
        final wasDeleted = roomData?['deletedFor']?[currentUserId] == true;

        final currentUserData = await _getUserData(currentUserId);
        final otherUserData = await _getUserData(otherUserId);

        final updateData = {
          'participantData.$currentUserId': currentUserData,
          'participantData.$otherUserId': otherUserData,
          'deletedFor.$currentUserId': false,
          'unreadCount.$currentUserId': 0,
          'updatedAt': Timestamp.now(),
        };

        if (wasDeleted) {
          updateData['lastMessage'] = null;
        }

        await _firestore.collection('chatRooms').doc(roomId).update(updateData);
      }

      return roomId;
    } catch (e) {
      throw Exception('Failed to create chat room: $e');
    }
  }

  @override
  Stream<List<ChatRoom>> getChatRoomsStream() {
    final uid = _requireUserId();

    return _firestore
        .collection('chatRooms')
        .where('participants', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final rooms = <ChatRoom>[];
      for (final doc in snapshot.docs) {
        try {
          final room = ChatRoom.fromFirestore(doc);
          // Do not filter out rooms at repository level. Let higher layers (Cubit/UI)
          // decide how to present rooms when deletedFor[userId] is set. This allows
          // the client to keep a locally-visible copy and merge transient fields
          // (unreadCount, lastMessage, updatedAt) when another device sets deletedFor.
          rooms.add(room);
        } catch (e) {
          print('Warning: failed to parse chat room ${doc.id}: $e');
        }
      }
      return rooms;
    });
  }

  @override
  Stream<List<Message>> getMessagesStream(String roomId) {
    final uid = _requireUserId();

    return _firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((e) => Message.fromFirestore(e))
          .where((message) => message.deletedFor[uid] != true)
          .toList();
    });
  }

  @override
  Stream<QuerySnapshot> getChatStream(String groupChatId, int limit) {
    return _firestore
        .collection('messages')
        .doc(groupChatId)
        .collection(groupChatId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots();
  }


  @override
  Future<void> sendMessage({
    required String roomId,
    required String text,
  }) async {
    final uid = _requireUserId();
    final roomRef = _firestore.collection('chatRooms').doc(roomId);

    // Get room data
    final roomSnap = await roomRef.get();
    if (!roomSnap.exists) return;

    final data = roomSnap.data()!;
    final participants = List<String>.from(data['participants'] ?? []);
    final receiverId = participants.firstWhere(
          (id) => id != uid,
      orElse: () => '',
    );
    if (receiverId.isEmpty) return;

    // Create message
    final message = Message(
      id: '',
      senderId: uid,
      text: text,
      timestamp: DateTime.now(),
      isRead: false,
      deletedFor: {},
    );

    // Add message to room-specific messages subcollection
    final messageDocRef = await roomRef.collection('messages').add(message.toFirestore());

    // Also write to top-level messages collection (like in old function)
    try {
      await _firestore
          .collection('messages')
          .doc(roomId)
          .collection(roomId)
          .add(message.toFirestore());
    } catch (e) {
      print('Warning: failed to write to top-level messages: $e');
    }

    // Get user data for notification
    final receiverData = await _getUserData(receiverId);
    final senderData = await _getUserData(uid);

    // Store these for notification to avoid affecting main transaction
    String? receiverToken;
    bool receiverIsOnline = false;
    String senderName = 'Someone';

    if (receiverData != null && senderData != null) {
      receiverToken = receiverData['deviceToken'];
      receiverIsOnline = receiverData['isOnline'] ?? false;
      senderName = senderData['name'] ?? 'Someone';
    }

    // Update chat room with all necessary fields (like in old function)
    await roomRef.update({
      'updatedAt': Timestamp.now(),
      'lastMessage': {
        'text': text,
        'senderId': uid,
        'timestamp': Timestamp.now(),
      },
      'unreadCount.$receiverId': FieldValue.increment(1),
      'deletedFor.$uid': false,
      'deletedFor.$receiverId': false,
    });

    // Send notification ONLY if offline (run in separate microtask to avoid blocking)
    if (receiverToken != null && receiverToken.isNotEmpty && !receiverIsOnline) {
      Future.microtask(() async {
        try {
          await FCMServices().sendTokenNotification(
            token: receiverToken!,
            title: senderName,
            body: 'Message: ${text.length > 30 ? '${text.substring(0, 30)}...' : text}',
          );
        } catch (e) {
          print('Notification error: $e');
        }
      });
    }

    print('Message sent successfully to room: $roomId');
  }




  @override
  Future<void> markMessagesAsRead(String roomId) async {
    final uid = _requireUserId();
    try {
      await _firestore.collection('chatRooms').doc(roomId).update({
        'unreadCount.$uid': 0,
      });
    } catch (e) {
      print('Error marking messages as read: $e');
    }
  }

  @override
  Future<void> deleteChatForMe(String chatId) async {
    final uid = _requireUserId();
    final roomRef = _firestore.collection('chatRooms').doc(chatId);

    try {
      // Get room data first to check if it exists
      final roomSnap = await roomRef.get();
      if (!roomSnap.exists) {
        print('❌ ChatRepository: Room $chatId does not exist');
        return;
      }

      // Start a batch for atomic updates
      final batch = _firestore.batch();

      // Update all messages in the room
      final messagesSnapshot = await roomRef.collection('messages').get();
      for (final doc in messagesSnapshot.docs) {
        final messageRef = roomRef.collection('messages').doc(doc.id);
        batch.update(messageRef, {'deletedFor.$uid': true});
      }

      // Update the room document with deletion flag
      // This will trigger the real-time stream update automatically
      batch.update(roomRef, {
        'deletedFor.$uid': true,
        'lastMessage': null,
        'unreadCount.$uid': 0,
        'updatedAt': Timestamp.now(),
      });

      await batch.commit();
      print('✅ ChatRepository: Successfully marked chat $chatId as deleted for user $uid');

      // NOTE: This update will be visible in the real-time stream, but the
      // repository no longer filters out rooms with `deletedFor[uid] == true`.
      // Presentation-level logic (in the Cubit/UI) decides whether to hide or
      // keep a locally-visible copy of the chat when another device sets
      // `deletedFor` — this allows other devices to keep the chat visible and
      // merge transient fields (unread count, lastMessage) without a manual
      // refresh.

      // Also update top-level messages if they exist (non-critical)
      try {
        final topLevelCollectionRef = _firestore
            .collection('messages')
            .doc(chatId)
            .collection(chatId);

        final topMessagesSnapshot = await topLevelCollectionRef.get();
        if (topMessagesSnapshot.docs.isNotEmpty) {
          final topBatch = _firestore.batch();
          for (final doc in topMessagesSnapshot.docs) {
            final messageRef = topLevelCollectionRef.doc(doc.id);
            topBatch.update(messageRef, {'deletedFor.$uid': true});
          }
          await topBatch.commit();
          print('✅ ChatRepository: Updated top-level messages for chat $chatId');
        }
      } catch (e) {
        print('ℹ️ ChatRepository: Top-level messages update failed (non-fatal): $e');
      }
    } catch (e) {
      print('❌ ChatRepository: Error deleting chat $chatId: $e');
      rethrow;
    }
  }

  @override
  Future<ChatUser?> getUserById(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return ChatUser.fromFirestore(doc.data()!, userId);
  }

  @override
  Future<ChatRoom?> getChatRoom(String roomId) async {
    final doc = await _firestore.collection('chatRooms').doc(roomId).get();
    if (doc.exists) {
      return ChatRoom.fromFirestore(doc);
    }
    return null;
  }

  @override
  Future<List<ChatUser>> getConnectedPeople() async {
    final currentUserId = _requireUserId();

    try {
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

      for (final doc in sentRequestsQuery.docs) {
        final data = doc.data();
        final receiverId = data['receiverId'];
        if (receiverId != null && receiverId != currentUserId) {
          connectedUserIds.add(receiverId);
        }
      }

      for (final doc in receivedRequestsQuery.docs) {
        final data = doc.data();
        final senderId = data['senderId'];
        if (senderId != null && senderId != currentUserId) {
          connectedUserIds.add(senderId);
        }
      }

      print('🔍 Found ${connectedUserIds.length} connected users: $connectedUserIds');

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
          print('✅ Loaded user: ${chatUser.name} ($userId)');
        } catch (e) {
          print('❌ Error loading user data for $userId: $e');
        }
      }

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
      // Get user data from 'users' collection
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return null;

      final data = userDoc.data()!;

      // Try to get device token from multiple sources
      String? deviceToken;

      // 1. Check if token is in users collection
      deviceToken = data['deviceToken'];

      // 2. If not in users, check user_devices
      if (deviceToken == null || deviceToken.isEmpty) {
        final deviceDoc = await _firestore.collection('user_devices').doc(userId).get();
        if (deviceDoc.exists) {
          deviceToken = deviceDoc.data()?['deviceToken'];
        }
      }

      // Parse lastSeen
      DateTime? lastSeen;
      if (data['lastSeen'] is Timestamp) {
        lastSeen = (data['lastSeen'] as Timestamp).toDate();
      }

      return {
        'id': userId,
        'name': data['username'] ?? data['name'] ?? 'Unknown',
        'email': data['email'] ?? '',
        'isOnline': data['isOnline'] ?? false,
        'lastSeen': lastSeen,
        'deviceToken': deviceToken, // Include token
        'profileImageBase64': data['profileImageBase64'],
        'skillsToTeach': List<String>.from(data['skillsToTeach'] ?? []),
        'skillsToLearn': List<String>.from(data['skillsToLearn'] ?? []),
      };
    } catch (e) {
      print('❌ Error getting user data: $e');
      return null;
    }
  }


  @override
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // In ChatRepository.dart or create a separate UserRepository
  Future<void> updateDeviceToken(String userId, String deviceToken) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'deviceToken': deviceToken,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating device token: $e');
    }
  }

}