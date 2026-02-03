import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../entities/UserEntity.dart';

class FirebaseUserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _usersCollection => _firestore.collection('users');

  // Subcollection for challenges
  CollectionReference _userChallengesCollection(String userId) {
    return _usersCollection.doc(userId).collection('challenges');
  }

  // Basic User Operations
  Future<UserEntity?> getUser(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return UserEntity.fromDocument(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user from Firestore: $e');
      return null;
    }
  }

  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return getUser(user.uid);
  }

  Future<void> createUser(UserEntity user) async {
    try {
      await _usersCollection.doc(user.id).set(user.toMap());
    } catch (e) {
      print('Error creating user in Firestore: $e');
      rethrow;
    }
  }

  Future<void> updateUser(UserEntity user) async {
    try {
      await _usersCollection.doc(user.id).update(user.toMap());
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getChallengeProgress({
    required String userId,
    required String techGroupId,
  }) async {
    try {
      final doc = await _userChallengesCollection(userId).doc(techGroupId).get();
      if (doc.exists) {
        // يجب تحويل البيانات إلى Map<String, dynamic>
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting challenge progress: $e');
      return null;
    }
  }

  Future<void> updateChallengeProgress({
    required String userId,
    required String techGroupId,
    required String techGroupName,
    required Map<String, int> skillsProgress,
    required bool isCompleted,
    required int totalScore,
    required int bonusPoints,
  }) async {
    try {
      final challengeData = {
        'techGroupId': techGroupId,
        'techGroupName': techGroupName,
        'skillsProgress': skillsProgress,
        'isCompleted': isCompleted,
        'totalScore': totalScore,
        'bonusPoints': bonusPoints,
        'lastUpdated': FieldValue.serverTimestamp(),
        if (isCompleted) 'completedAt': FieldValue.serverTimestamp(),
      };

      // Update in challenges subcollection
      await _userChallengesCollection(userId)
          .doc(techGroupId)
          .set(challengeData, SetOptions(merge: true));

      // Update in user's challengeProgress field
      await _usersCollection.doc(userId).update({
        'challengeProgress.$techGroupId': challengeData,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // If challenge is completed, update user's bonus points and completed challenges list
      if (isCompleted) {
        await _usersCollection.doc(userId).update({
          'completedChallenges': FieldValue.arrayUnion([techGroupId]),
          'bonusPoints': FieldValue.increment(bonusPoints),
          'totalPoints': FieldValue.increment(bonusPoints),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error updating challenge progress: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getUserChallenges(String userId) async {
    try {
      final query = await _userChallengesCollection(userId).get();
      return query.docs.map((doc) {
        final data = doc.data()! as Map<String, dynamic>;
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();
    } catch (e) {
      print('Error getting user challenges: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCompletedChallenges(String userId) async {
    try {
      final query = await _userChallengesCollection(userId)
          .where('isCompleted', isEqualTo: true)
          .get();

      return query.docs.map((doc) {
        final data = doc.data()! as Map<String, dynamic>;
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();
    } catch (e) {
      print('Error getting completed challenges: $e');
      return [];
    }
  }

  Future<Map<String, Map<String, int>>?> getAllSkillsProgress(String userId) async {
    try {
      final challenges = await getUserChallenges(userId);
      final skillsProgress = <String, Map<String, int>>{};

      for (final challenge in challenges) {
        final techGroupId = challenge['techGroupId'] as String;
        final progress = Map<String, int>.from(challenge['skillsProgress'] ?? {});
        skillsProgress[techGroupId] = progress;
      }

      return skillsProgress;
    } catch (e) {
      print('Error getting all skills progress: $e');
      return null;
    }
  }

  Future<int> getTotalBonusPoints(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return (data['bonusPoints'] as int?) ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting total bonus points: $e');
      return 0;
    }
  }

  Future<int> getUserRank(String userId) async {
    try {
      final query = await _usersCollection
          .orderBy('totalPoints', descending: true)
          .get();

      final userDocs = query.docs;
      for (int i = 0; i < userDocs.length; i++) {
        if (userDocs[i].id == userId) {
          return i + 1; // الرتبة تبدأ من 1
        }
      }
      return 0;
    } catch (e) {
      print('Error getting user rank: $e');
      return 0;
    }
  }

  // User Search and Matching
  Future<List<UserEntity>> getAllUsers({String? currentUserId}) async {
    try {
      final querySnapshot = await _usersCollection.get();
      final users = querySnapshot.docs
          .map((doc) => UserEntity.fromDocument(doc))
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

  Future<List<UserEntity>> getUsersBySkillMatch(List<String> mySkills,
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
          'skillsList': List<String>.from(data['skills'] ?? []),
          'bonusPoints': (data['bonusPoints'] as int?) ?? 0,
          'totalPoints': (data['totalPoints'] as int?) ?? 0,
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

  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      final user = await getUser(userId);
      if (user == null) throw Exception('User not found');

      final completedChallenges = await getCompletedChallenges(userId);
      final totalScore = completedChallenges.fold(0, (sum, challenge) {
        return sum + (challenge['totalScore'] as int? ?? 0);
      });

      final averageScore = completedChallenges.isNotEmpty
          ? totalScore / completedChallenges.length
          : 0;

      return {
        'totalChallenges': completedChallenges.length,
        'totalBonusPoints': user.bonusPoints,
        'averageScore': averageScore,
        'totalSkillsTested': completedChallenges.fold(0, (sum, challenge) {
          final progress = challenge['skillsProgress'] as Map<String, dynamic>? ?? {};
          return sum + progress.length;
        }),
      };
    } catch (e) {
      print('Error getting user stats: $e');
      return {};
    }
  }

  // Batch Operations for Challenges
  Future<void> initializeUserChallenges(String userId, List<String> techGroupIds) async {
    try {
      final batch = _firestore.batch();

      for (final groupId in techGroupIds) {
        final challengeRef = _userChallengesCollection(userId).doc(groupId);
        batch.set(challengeRef, {
          'techGroupId': groupId,
          'isCompleted': false,
          'skillsProgress': {},
          'totalScore': 0,
          'bonusPoints': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();
    } catch (e) {
      print('Error initializing user challenges: $e');
      rethrow;
    }
  }

  // Skill Score Management
  Future<void> updateSkillScore({
    required String userId,
    required String skillName,
    required double score,
  }) async {
    try {
      final user = await getUser(userId);
      if (user == null) return;

      final currentScores = Map<String, double>.from(user.skillScores ?? {});
      currentScores[skillName] = score;

      await _usersCollection.doc(userId).update({
        'skillScores': currentScores,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating skill score: $e');
      rethrow;
    }
  }

  // Connection Methods
  Future<void> addConnection(String userId, String connectionId) async {
    try {
      await _usersCollection.doc(userId).update({
        'connections': FieldValue.arrayUnion([connectionId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding connection: $e');
      rethrow;
    }
  }

  Future<void> removeConnection(String userId, String connectionId) async {
    try {
      await _usersCollection.doc(userId).update({
        'connections': FieldValue.arrayRemove([connectionId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error removing connection: $e');
      rethrow;
    }
  }
}