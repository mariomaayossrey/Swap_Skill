import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/entities/UserEntity.dart';


class FriendRequestRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> sendFriendRequest({required String senderId, required String receiverId}) async {
    await firestore.collection('friend_requests').add({
      'senderId': senderId,
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> acceptFriendRequest(String requestId, String senderId, String receiverId) async {
    await firestore.collection('friend_requests').doc(requestId).update({
      'status': 'accepted',
    });

    await firestore.collection('connections').add({
      'user1Id': senderId,
      'user2Id': receiverId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await firestore.collection('chat_rooms').add({
      'users': [senderId, receiverId],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> isFriend(String userId1, String userId2) async {
    // Check both possible combinations since connections can be stored in either order
    final query1 = await firestore.collection('connections')
        .where('user1Id', isEqualTo: userId1)
        .where('user2Id', isEqualTo: userId2)
        .limit(1)
        .get();
    
    if (query1.docs.isNotEmpty) return true;
    
    final query2 = await firestore.collection('connections')
        .where('user1Id', isEqualTo: userId2)
        .where('user2Id', isEqualTo: userId1)
        .limit(1)
        .get();

    return query2.docs.isNotEmpty;
  }

  Future<bool> isRequestPending(String senderId, String receiverId) async {
    final query = await firestore.collection('friend_requests')
        .where('senderId', isEqualTo: senderId)
        .where('receiverId', isEqualTo: receiverId)
        .where('status', isEqualTo: 'pending')
        .get();

    return query.docs.isNotEmpty;
  }

  /// Cancel (delete) any pending friend request documents from [senderId] to [receiverId].
  Future<void> cancelFriendRequest({required String senderId, required String receiverId}) async {
    final query = await firestore.collection('friend_requests')
        .where('senderId', isEqualTo: senderId)
        .where('receiverId', isEqualTo: receiverId)
        .where('status', isEqualTo: 'pending')
        .get();

    for (final doc in query.docs) {
      try {
        await doc.reference.delete();
      } catch (e) {
        // ignore individual delete errors but log
        print('Error deleting friend request ${doc.id}: $e');
      }
    }
  }

  Future<UserEntity> getUserById(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    if (!doc.exists) throw Exception('User not found');
    return UserEntity.fromMap(doc.data()!);
  }
}
