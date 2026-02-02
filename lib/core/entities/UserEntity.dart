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
  });

  // Factory constructor for Firestore DocumentSnapshot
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
    Map<String, double>? skillScores; // جديد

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
        // تحويل Map<dynamic, dynamic> إلى Map<String, double>
        skillScores = {};
        map['skillScores'].forEach((key, value) {
          if (key is String && (value is int || value is double)) {
            skillScores![key] = value.toDouble();
          }
        });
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
      skillScores: skillScores, // جديد
      profileImageBase64: map['profileImageBase64'],
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:
      (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      connections: connections,
      deviceToken: map['deviceToken']?.toString() ??
          map['device_token']?.toString(),
    );
  }

  // Convert to Map for Firestore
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
    };
  }

  // Copy with method for updates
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
    );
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
    );
  }




  // Get number of connections
  int get connectionCount => connections.length;

  bool get hasConnections => connections.isNotEmpty;

  int get skillsHaveCount => skillsList?.length ?? 0;
  int get skillsWantCount => skillsWantToLearn?.length ?? 0;
  bool get hasProfileImage =>
      (profileImageBase64 != null && profileImageBase64!.isNotEmpty);

  @override
  String toString() {
    return 'UserEntity(id: $id, name: $name, email: $email, connections: ${connections.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}