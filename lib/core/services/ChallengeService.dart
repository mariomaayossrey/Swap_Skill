import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChallengeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _challenges => _firestore.collection('challenges');

  DocumentReference _userChallengeDoc(String userId, String challengeId) {
    return _challenges.doc('${userId}_$challengeId');
  }

  Future<void> updateChallengeProgress({
    required String challengeId,
    required String challengeName,
    required Map<String, int> skillsProgress,
    required int totalScore,
    required int challengeScore,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final challengeData = {
        'userId': user.uid,
        'challengeId': challengeId,
        'challengeName': challengeName,
        'skillsProgress': skillsProgress,
        'totalScore': totalScore,
        'challengeScore': challengeScore,
        'isCompleted': true,
        'completedAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      await _userChallengeDoc(user.uid, challengeId).set(challengeData);

      await _users.doc(user.uid).update({
        'bonusPoints': FieldValue.increment(challengeScore),
        'completedChallenges': FieldValue.arrayUnion([challengeId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Challenge saved in separate collection: $challengeScore points added');
    } catch (e) {
      print('❌ Error saving challenge: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getChallengeProgress(String challengeId) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _userChallengeDoc(user.uid, challengeId).get();
      return doc.exists ? doc.data() as Map<String, dynamic> : null;
    } catch (e) {
      print('Error getting challenge: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getUserChallenges() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final query = await _challenges
          .where('userId', isEqualTo: user.uid)
          .where('isCompleted', isEqualTo: true)
          .get();

      return query.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error getting user challenges: $e');
      return [];
    }
  }

  Future<int> getUserBonusPoints() async {
    final user = _auth.currentUser;
    if (user == null) return 0;

    try {
      final query = await _challenges
          .where('userId', isEqualTo: user.uid)
          .where('isCompleted', isEqualTo: true)
          .get();

      return query.docs.fold(0, (sum, doc) {
        final data = doc.data() as Map<String, dynamic>;
        return sum = (data['challengeScore'] as int? ?? 0);
      });
    } catch (e) {
      print('Error calculating bonus points: $e');
      return 0;
    }
  }

  Future<Map<String, dynamic>> getChallengeStats() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    try {
      final challenges = await getUserChallenges();

      if (challenges.isEmpty) {
        return {
          'totalChallenges': 0,
          'totalPoints': 0,
          'averageScore': 0.0,
          'bestScore': 0,
        };
      }

      final totalPoints = challenges.fold(0, (sum, c) => sum + (c['challengeScore'] as int? ?? 0));
      final totalScores = challenges.fold(0, (sum, c) => sum + (c['totalScore'] as int? ?? 0));
      final bestScore = challenges.fold(0, (max, c) {
        final score = c['challengeScore'] as int? ?? 0;
        return score > max ? score : max;
      });

      return {
        'totalChallenges': challenges.length,
        'totalPoints': totalPoints,
        'averageScore': totalPoints / challenges.length,
        'averagePercentage': totalScores / challenges.length,
        'bestScore': bestScore,
      };
    } catch (e) {
      print('Error getting challenge stats: $e');
      return {};
    }
  }
}

