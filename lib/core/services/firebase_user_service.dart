import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swapskill/features/auth/models/user_model.dart';

class FirebaseUserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      print('Fetching user from Firestore with ID: $userId');
      final doc = await _firestore.collection('users').doc(userId).get();
      print('Firestore document exists: ${doc.exists}');
      if (doc.exists) {
        final userData = doc.data();
        print('User data from Firestore: $userData');
        return UserModel.fromMap(userData!);
      }
      print('User document does not exist in Firestore');
      return null;
    } catch (e) {
      print('Error getting user from Firestore: $e');
      return null;
    }
  }

  // Create new user
  Future<void> createUser(UserModel user) async {
    try {
      print('Creating user in Firestore: ${user.toMap()}');
      await _firestore.collection('users').doc(user.id).set(user.toMap());
      print('User created successfully in Firestore');
    } catch (e) {
      print('Error creating user in Firestore: $e');
      rethrow;
    }
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    try {
      print('🔄 Updating user in Firestore: ${user.id}');
      await _firestore.collection('users').doc(user.id).update(user.toMap());
      print('✅ User updated successfully in Firestore');
    } catch (e) {
      print('❌ Error updating user: $e');
      rethrow;
    }
  }
}
