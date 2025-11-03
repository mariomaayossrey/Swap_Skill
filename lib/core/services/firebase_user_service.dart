import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/features/explore/models/explore_user_model.dart';

class FirebaseUserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersCollection => _firestore.collection('users');

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      print('Fetching user from Firestore with ID: $userId');
      final doc = await _usersCollection.doc(userId).get();
      print('Firestore document exists: ${doc.exists}');
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        print('User data from Firestore: $userData');
        return UserModel.fromMap(userData);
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
      await _usersCollection.doc(user.id).set(user.toMap());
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
      await _usersCollection.doc(user.id).update(user.toMap());
      print('✅ User updated successfully in Firestore');
    } catch (e) {
      print('❌ Error updating user: $e');
      rethrow;
    }
  }

  // Explore Feature Methods
  Future<List<ExploreUser>> getAllUsers({String? currentUserId}) async {
    try {
      final querySnapshot = await _usersCollection.get();
      final users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ExploreUser.fromMap(data, doc.id);
      }).toList();

      // Filter out current user if provided
      if (currentUserId != null) {
        return users.where((user) => user.id != currentUserId).toList();
      }

      return users;
    } catch (e) {
      print('Error fetching all users: $e');
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<List<String>> getAvailableCities() async {
    try {
      final users = await getAllUsers();
      final cities = users
          .map((user) => user.city)
          .where((city) => city.isNotEmpty)
          .toSet()
          .toList();
      return cities..sort();
    } catch (e) {
      print('Error fetching cities: $e');
      return [];
    }
  }

  Future<List<String>> getAvailableSkills() async {
    try {
      final users = await getAllUsers();
      final allSkills = <String>[];
      for (final user in users) {
        allSkills.addAll(user.skills);
        allSkills.addAll(user.desiredSkills);
      }
      return allSkills.where((skill) => skill.isNotEmpty).toSet().toList()
        ..sort();
    } catch (e) {
      print('Error fetching skills: $e');
      return [];
    }
  }

  // Get users by skill match
  Future<List<ExploreUser>> getUsersBySkillMatch(List<String> mySkills,
      {String? currentUserId}) async {
    try {
      final allUsers = await getAllUsers(currentUserId: currentUserId);
      return allUsers.where((user) {
        // Check if user has skills I want OR I have skills user wants
        final hasMatchingSkills = user.skills.any((skill) =>
            mySkills.contains(skill)) ||
            mySkills.any((skill) => user.desiredSkills.contains(skill));
        return hasMatchingSkills;
      }).toList();
    } catch (e) {
      print('Error fetching users by skill match: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getUsersBySkill(String skill,
      {String excludeUserId = ''}) async {
    try {
      print('🔥 Starting Firebase query for skill: $skill');

      // Normalize the skill for search
      final normalizedSkill = skill.toLowerCase().trim();
      print('🔍 Normalized skill for query: "$normalizedSkill"');

      // Get all users and filter locally for more flexible matching
      final querySnapshot = await _firestore.collection('users').get();

      print('📊 Total users in database: ${querySnapshot.docs.length}');

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unknown User',
          'email': data['email'] ?? '',
          'profileImageUrl': data['profileImageUrl'] ?? '',
          'skillsList': data['skills'] ?? [], // Using 'skills' field
        };
      }).toList();

      // Flexible filtering - match skills that contain the search term
      final matchingUsers = users.where((user) {
        final skills = (user['skillsList'] as List<dynamic>).cast<String>();

        // Check if any skill contains the search term (case insensitive)
        final hasMatchingSkill = skills.any((userSkill) =>
            userSkill.toLowerCase().contains(normalizedSkill));

        if (hasMatchingSkill) {
          print('🎯 User ${user['name']} matches! Skills: $skills');
        }

        return hasMatchingSkill;
      }).toList();

      // Filter out current user
      if (excludeUserId.isNotEmpty) {
        final filteredUsers = matchingUsers.where((user) =>
        user['id'] != excludeUserId).toList();
        print('🚫 Filtered out current user. Remaining users: ${filteredUsers
            .length}');
        return filteredUsers;
      }

      print('✅ Final matching users: ${matchingUsers.length}');
      return matchingUsers;
    } catch (e) {
      print('❌ Error in getUsersBySkill: $e');
      print('📋 Stack trace: ${e.toString()}');
      return [];
    }
  }




}