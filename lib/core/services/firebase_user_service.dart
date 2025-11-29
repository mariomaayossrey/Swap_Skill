import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swapskill/features/auth/models/user_model.dart';

class FirebaseUserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersCollection => _firestore.collection('users');

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromDocument(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user from Firestore: $e');
      return null;
    }
  }

  Future<void> createUser(UserModel user) async {
    try {
      await _usersCollection.doc(user.id).set(user.toMap());
    } catch (e) {
      print('Error creating user in Firestore: $e');
      rethrow;
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _usersCollection.doc(user.id).update(user.toMap());
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<List<UserModel>> getAllUsers({String? currentUserId}) async {
    try {
      final querySnapshot = await _usersCollection.get();
      final users = querySnapshot.docs
          .map((doc) => UserModel.fromDocument(doc))
          .toList();

      if (currentUserId != null) {
        return users.where((user) => user.id != currentUserId).toList();
      }
      return users;
    } catch (e) {
      print('Error fetching all users: $e');
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<List<String>> getAvailableSkills() async {
    try {
      final users = await getAllUsers();
      final allSkills = <String>{};
      for (final user in users) {
        if (user.skillsList != null) allSkills.addAll(user.skillsList!);
        if (user.skillsWantToLearn != null) allSkills.addAll(user.skillsWantToLearn!);
      }
      return allSkills.where((skill) => skill.isNotEmpty).toList()..sort();
    } catch (e) {
      print('Error fetching skills: $e');
      return [];
    }
  }

  Future<List<UserModel>> getUsersBySkillMatch(List<String> mySkills,
      {String? currentUserId}) async {
    try {
      final allUsers = await getAllUsers(currentUserId: currentUserId);
      return allUsers.where((user) {
        final skillsHave = user.skillsList ?? [];
        final skillsWant = user.skillsWantToLearn ?? [];
        return skillsHave.any((skill) => mySkills.contains(skill)) ||
            mySkills.any((skill) => skillsWant.contains(skill));
      }).toList();
    } catch (e) {
      print('Error fetching users by skill match: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getUsersBySkill(String skill,
      {String excludeUserId = ''}) async {
    try {
      final normalizedSkill = skill.toLowerCase().trim();
      final querySnapshot = await _usersCollection.get();

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'name': data['username'] ?? 'Unknown User',
          'email': data['email'] ?? '',
          'profileImageUrl': data['profileImageUrl'] ?? '',
          'skillsList': List<String>.from(data['skills'] ?? []),
        };
      }).toList();

      final matchingUsers = users.where((user) {
        final skills = user['skillsList'] as List<String>;
        return skills.any((userSkill) =>
            userSkill.toLowerCase().contains(normalizedSkill));
      }).toList();

      if (excludeUserId.isNotEmpty) {
        return matchingUsers.where((user) => user['id'] != excludeUserId).toList();
      }

      return matchingUsers;
    } catch (e) {
      print('Error in getUsersBySkill: $e');
      return [];
    }
  }
}
