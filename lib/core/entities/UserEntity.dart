// lib/core/entities/UserEntity.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserEntity {
  final String id;
  final String email;
  final String? name;
  final String? bio;
  final List<String>? skillsList;
  final List<String>? skillsWantToLearn;
  final Map<String, double>? skillScores;
  final String? profileImageBase64;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> connections;
  final String? deviceToken;

  // حقول جديدة للتحديات والـ Bonus
  final int bonusPoints; // إجمالي نقاط البونص
  final int totalPoints; // إجمالي النقاط (بما في ذلك البونص)
  final Map<String, dynamic>? challengeProgress; // تقدم التحديات
  final List<String> completedChallenges; // التحديات المكتملة

  const UserEntity({
    required this.id,
    required this.email,
    this.name,
    this.bio,
    this.skillsList,
    this.skillsWantToLearn,
    this.skillScores,
    this.profileImageBase64,
    required this.createdAt,
    required this.updatedAt,
    this.connections = const [],
    this.deviceToken,
    this.bonusPoints = 0, // جديد: إجمالي نقاط البونص
    this.totalPoints = 0, // جديد: إجمالي النقاط
    this.challengeProgress, // جديد: تقدم التحديات
    this.completedChallenges = const [], // جديد: التحديات المكتملة
  });

  factory UserEntity.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserEntity.fromMap({
      'id': doc.id,
      ...data,
    });
  }

  factory UserEntity.fromMap(Map<String, dynamic> map) {
    List<String>? skillsList;
    List<String>? skillsWantToLearn;
    List<String> connections = [];
    Map<String, double>? skillScores;
    Map<String, dynamic>? challengeProgress; // جديد
    List<String> completedChallenges = []; // جديد

    // Parse skillsList
    if (map['skills'] != null) {
      if (map['skills'] is String) {
        skillsList = (map['skills'] as String)
            .split(',')
            .map((s) => s.trim())
            .toList();
      } else if (map['skills'] is List) {
        skillsList = List<String>.from(map['skills']);
      }
    }

    // Parse skillsWantToLearn
    if (map['skillsWantToLearn'] != null) {
      if (map['skillsWantToLearn'] is String) {
        skillsWantToLearn = (map['skillsWantToLearn'] as String)
            .split(',')
            .map((s) => s.trim())
            .toList();
      } else if (map['skillsWantToLearn'] is List) {
        skillsWantToLearn = List<String>.from(map['skillsWantToLearn']);
      }
    }

    // Parse skillScores
    if (map['skillScores'] != null) {
      if (map['skillScores'] is Map) {
        skillScores = {};
        map['skillScores'].forEach((key, value) {
          if (key is String && (value is int || value is double)) {
            skillScores![key] = value.toDouble();
          }
        });
      }
    }

    // Parse challengeProgress
    if (map['challengeProgress'] != null && map['challengeProgress'] is Map) {
      challengeProgress = Map<String, dynamic>.from(map['challengeProgress']);
    }

    // Parse completedChallenges
    if (map['completedChallenges'] != null) {
      if (map['completedChallenges'] is List) {
        completedChallenges = List<String>.from(map['completedChallenges']);
      } else if (map['completedChallenges'] is String) {
        completedChallenges = (map['completedChallenges'] as String)
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }

    // Parse connections
    if (map['connections'] != null) {
      if (map['connections'] is List) {
        connections = List<String>.from(map['connections']);
      } else if (map['connections'] is String) {
        connections = (map['connections'] as String)
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }

    return UserEntity(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      name: map['username'] ?? map['name'],
      bio: map['bio'],
      skillsList: skillsList,
      skillsWantToLearn: skillsWantToLearn,
      skillScores: skillScores,
      profileImageBase64: map['profileImageBase64'],
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:
      (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      connections: connections,
      deviceToken: map['deviceToken']?.toString() ??
          map['device_token']?.toString(),
      bonusPoints: (map['bonusPoints'] as int?) ?? 0, // جديد
      totalPoints: (map['totalPoints'] as int?) ?? 0, // جديد
      challengeProgress: challengeProgress, // جديد
      completedChallenges: completedChallenges, // جديد
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': name,
      'bio': bio,
      'skills': skillsList,
      'skillsWantToLearn': skillsWantToLearn,
      'skillScores': skillScores,
      'profileImageBase64': profileImageBase64,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'connections': connections,
      'device_token': deviceToken,
      'bonusPoints': bonusPoints, // جديد
      'totalPoints': totalPoints, // جديد
      'challengeProgress': challengeProgress, // جديد
      'completedChallenges': completedChallenges, // جديد
    };
  }

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? bio,
    List<String>? skillsList,
    List<String>? skillsWantToLearn,
    Map<String, double>? skillScores,
    String? profileImageBase64,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? connections,
    String? deviceToken,
    int? bonusPoints, // جديد
    int? totalPoints, // جديد
    Map<String, dynamic>? challengeProgress, // جديد
    List<String>? completedChallenges, // جديد
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      skillsList: skillsList ?? this.skillsList,
      skillsWantToLearn: skillsWantToLearn ?? this.skillsWantToLearn,
      skillScores: skillScores ?? this.skillScores,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      connections: connections ?? this.connections,
      deviceToken: deviceToken ?? this.deviceToken,
      bonusPoints: bonusPoints ?? this.bonusPoints, // جديد
      totalPoints: totalPoints ?? this.totalPoints, // جديد
      challengeProgress: challengeProgress ?? this.challengeProgress, // جديد
      completedChallenges: completedChallenges ?? this.completedChallenges, // جديد
    );
  }

  // Helper methods for challenges
  UserEntity addBonusPoints(int points) {
    return copyWith(
      bonusPoints: bonusPoints + points,
      totalPoints: totalPoints + points,
      updatedAt: DateTime.now(),
    );
  }

  UserEntity updateChallengeProgress(String techGroupId, Map<String, dynamic> progress) {
    final newProgress = Map<String, dynamic>.from(challengeProgress ?? {});
    newProgress[techGroupId] = progress;

    final isCompleted = progress['isCompleted'] == true;
    final completedList = List<String>.from(completedChallenges);

    if (isCompleted && !completedList.contains(techGroupId)) {
      completedList.add(techGroupId);
    }

    return copyWith(
      challengeProgress: newProgress,
      completedChallenges: completedList,
      updatedAt: DateTime.now(),
    );
  }

  bool hasCompletedChallenge(String techGroupId) {
    return completedChallenges.contains(techGroupId);
  }

  Map<String, dynamic>? getChallengeProgress(String techGroupId) {
    if (challengeProgress == null) return null;
    return challengeProgress![techGroupId];
  }

  // Helper methods for connections
  bool isConnectedWith(String userId) {
    return connections.contains(userId);
  }

  UserEntity addConnection(String userId) {
    if (connections.contains(userId)) return this;
    return copyWith(
      connections: [...connections, userId],
      updatedAt: DateTime.now(),
    );
  }

  UserEntity removeConnection(String userId) {
    if (!connections.contains(userId)) return this;
    return copyWith(
      connections: connections.where((id) => id != userId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  factory UserEntity.defaultEntity({
    required String id,
    String? email,
    String? username,
  }) {
    return UserEntity(
      id: id,
      email: email ?? 'Unknown',
      name: username ?? 'User',
      bio: null,
      skillsList: const [],
      skillsWantToLearn: const [],
      profileImageBase64: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      bonusPoints: 0,
      totalPoints: 0,
      challengeProgress: {},
      completedChallenges: [],
    );
  }

  int get connectionCount => connections.length;
  bool get hasConnections => connections.isNotEmpty;
  int get skillsHaveCount => skillsList?.length ?? 0;
  int get skillsWantCount => skillsWantToLearn?.length ?? 0;
  bool get hasProfileImage => (profileImageBase64 != null && profileImageBase64!.isNotEmpty);

  // جديد: إحصائيات التحديات
  int get completedChallengesCount => completedChallenges.length;
  double get averageChallengeScore {
    if (challengeProgress == null || challengeProgress!.isEmpty) return 0.0;

    double total = 0;
    int count = 0;

    challengeProgress!.forEach((key, value) {
      if (value is Map && value['totalScore'] != null) {
        total += (value['totalScore'] as num).toDouble();
        count++;
      }
    });

    return count > 0 ? total / count : 0.0;
  }

  @override
  String toString() {
    return 'UserEntity(id: $id, name: $name, email: $email, bonusPoints: $bonusPoints, completedChallenges: $completedChallengesCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}