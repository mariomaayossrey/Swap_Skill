// lib/core/entities/UserEntity.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserEntity {
  final String id;
  final String email;
  final String? name;
  final String? bio;
  final String? accountType;
  final List<String>? skillsList;
  final List<String>? skillsWantToLearn;
  final Map<String, double>? skillScores;
  final String? profileImageBase64;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> connections;
  final String? deviceToken;

  final int bonusPoints;
  final List<String> completedChallenges;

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
    this.bonusPoints = 0,
    this.completedChallenges = const [],
    this.accountType,
  });

  factory UserEntity.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserEntity.fromMap({
      'id': doc.id,
      ...data,
    });
  }

  factory UserEntity.fromMap(Map<String, dynamic> map) {
    // Helper function to parse lists
    List<String>? parseList(dynamic value) {
      if (value == null) return null;
      if (value is List) return List<String>.from(value);
      if (value is String) {
        return value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      }
      return null;
    }

    // Parse skillScores
    Map<String, double>? skillScores;
    if (map['skillScores'] != null && map['skillScores'] is Map) {
      skillScores = {};
      map['skillScores'].forEach((key, value) {
        if (key is String) {
          if (value is int) skillScores![key] = value.toDouble();
          if (value is double) skillScores![key] = value;
        }
      });
    }

    return UserEntity(
      id: map['id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      name: map['username']?.toString() ?? map['name']?.toString(),
      bio: map['bio']?.toString(),
      accountType: map['accountType']?.toString(),
      skillsList: parseList(map['skills']),
      skillsWantToLearn: parseList(map['skillsWantToLearn']),
      skillScores: skillScores,
      profileImageBase64: map['profileImageBase64']?.toString(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      connections: parseList(map['connections']) ?? [],
      deviceToken: map['deviceToken']?.toString() ?? map['device_token']?.toString(),
      bonusPoints: (map['bonusPoints'] as int?) ?? 0,
      completedChallenges: parseList(map['completedChallenges']) ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': name,
      'bio': bio,
      'accountType': accountType,
      'skills': skillsList,
      'skillsWantToLearn': skillsWantToLearn,
      'skillScores': skillScores,
      'profileImageBase64': profileImageBase64,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'connections': connections,
      'device_token': deviceToken,
      'bonusPoints': bonusPoints,
      'completedChallenges': completedChallenges,
    };
  }

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? bio,
    String? accountType,
    List<String>? skillsList,
    List<String>? skillsWantToLearn,
    Map<String, double>? skillScores,
    String? profileImageBase64,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? connections,
    String? deviceToken,
    int? bonusPoints,
    List<String>? completedChallenges,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      accountType: accountType ?? this.accountType,
      skillsList: skillsList ?? this.skillsList,
      skillsWantToLearn: skillsWantToLearn ?? this.skillsWantToLearn,
      skillScores: skillScores ?? this.skillScores,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      connections: connections ?? this.connections,
      deviceToken: deviceToken ?? this.deviceToken,
      bonusPoints: bonusPoints ?? this.bonusPoints,
      completedChallenges: completedChallenges ?? this.completedChallenges,
    );
  }

  // Helper methods
  bool isConnectedWith(String userId) => connections.contains(userId);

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

  UserEntity addBonusPoints(int points) {
    return copyWith(
      bonusPoints: bonusPoints + points,
      updatedAt: DateTime.now(),
    );
  }

  bool hasCompletedChallenge(String challengeId) {
    return completedChallenges.contains(challengeId);
  }

  // Getters
  int get connectionCount => connections.length;
  bool get hasConnections => connections.isNotEmpty;
  int get skillsHaveCount => skillsList?.length ?? 0;
  int get skillsWantCount => skillsWantToLearn?.length ?? 0;
  bool get hasProfileImage => profileImageBase64 != null && profileImageBase64!.isNotEmpty;
  int get completedChallengesCount => completedChallenges.length;

  @override
  String toString() {
    return 'UserEntity(id: $id, name: $name, bonusPoints: $bonusPoints)';
  }

  @override
  bool operator ==(Object other) => identical(this, other) || other is UserEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;
}