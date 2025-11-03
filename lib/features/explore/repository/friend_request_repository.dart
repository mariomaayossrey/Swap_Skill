import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/models/user_model.dart';

class FriendRequestRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// إرسال طلب صداقة
  Future<void> sendFriendRequest({required String senderId, required String receiverId}) async {
    await firestore.collection('friend_requests').add({
      'senderId': senderId,
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// قبول طلب صداقة وإنشاء connection + chat_room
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

  /// التحقق إذا الاثنين أصدقاء
  Future<bool> isFriend(String userId1, String userId2) async {
    final query = await firestore.collection('connections')
        .where('user1Id', whereIn: [userId1, userId2])
        .where('user2Id', whereIn: [userId1, userId2])
        .get();

    return query.docs.isNotEmpty;
  }

  /// التحقق إذا فيه طلب صداقة معلق
  Future<bool> isRequestPending(String senderId, String receiverId) async {
    final query = await firestore.collection('friend_requests')
        .where('senderId', isEqualTo: senderId)
        .where('receiverId', isEqualTo: receiverId)
        .where('status', isEqualTo: 'pending')
        .get();

    return query.docs.isNotEmpty;
  }

  /// جلب بيانات مستخدم من Firestore
  Future<UserModel> getUserById(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromMap(doc.data()!);
  }
}
