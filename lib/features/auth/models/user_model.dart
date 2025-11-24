import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String? username;
  final String? bio;
  final List<String>? skillsList;
  final List<String>? skillsWantToLearn;
  final String? profileImageUrl;
  final String? profileImageBase64;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> connections;

  UserModel({
    required this.id,
    required this.email,
    this.username,
    this.bio,
    this.skillsList,
    this.skillsWantToLearn,
    this.profileImageUrl,
    this.profileImageBase64,
    required this.createdAt,
    required this.updatedAt,
    this.connections = const [],
  });

  // Backward compatibility for old field
  String? get skills => skillsList?.join(', ');

  // New Getter: desiredSkills (fix for your error)
  List<String>? get desiredSkills => skillsWantToLearn;

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'bio': bio,
      'skills': skillsList,
      'skillsWantToLearn': skillsWantToLearn,
      'profileImageUrl': profileImageUrl,
      'profileImageBase64': profileImageBase64,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'connections': connections,
    };
  }

  // Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    List<String>? skillsList;
    List<String>? skillsWantToLearn;
    List<String> connections = [];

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

    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      username: map['username'],
      bio: map['bio'],
      skillsList: skillsList,
      skillsWantToLearn: skillsWantToLearn,
      profileImageUrl: map['profileImageUrl'],
      profileImageBase64: map['profileImageBase64'],
      createdAt:
      (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:
      (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      connections: connections,
    );
  }

  // Factory constructor for Firestore DocumentSnapshot
  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap({
      'id': doc.id,
      ...data,
    });
  }

  // Copy with method for updates
  UserModel copyWith({
    String? username,
    String? bio,
    List<String>? skillsList,
    List<String>? skillsWantToLearn,
    String? profileImageUrl,
    String? profileImageBase64,
    DateTime? updatedAt,
    List<String>? connections,
  }) {
    return UserModel(
      id: id,
      email: email,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      skillsList: skillsList ?? this.skillsList,
      skillsWantToLearn: skillsWantToLearn ?? this.skillsWantToLearn,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      connections: connections ?? this.connections,
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() => toMap();
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel.fromMap(json);

  // Helper methods for connections
  bool isConnectedWith(String userId) {
    return connections.contains(userId);
  }

  UserModel addConnection(String userId) {
    if (connections.contains(userId)) return this;
    return copyWith(
      connections: [...connections, userId],
      updatedAt: DateTime.now(),
    );
  }

  UserModel removeConnection(String userId) {
    if (!connections.contains(userId)) return this;
    return copyWith(
      connections:
      connections.where((id) => id != userId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  // Get number of connections
  int get connectionCount => connections.length;

  bool get hasConnections => connections.isNotEmpty;

  bool get hasProfileImage =>
      (profileImageBase64 != null && profileImageBase64!.isNotEmpty) ||
          (profileImageUrl != null && profileImageUrl!.isNotEmpty);

  @override
  String toString() {
    return 'UserModel(id: $id, username: $username, email: $email, connections: ${connections.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
