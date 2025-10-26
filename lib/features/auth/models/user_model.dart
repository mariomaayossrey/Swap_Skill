import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String? username;
  final String? bio;
  final List<String>? skillsList;
  final List<String>? skillsWantToLearn; // NEW FIELD
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.username,
    this.bio,
    this.skillsList,
    this.skillsWantToLearn, // NEW FIELD
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  // For backward compatibility
  String? get skills => skillsList?.join(', ');

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'username': username,
      'bio': bio,
      'skills': skillsList,
      'skillsWantToLearn': skillsWantToLearn, // NEW FIELD
      'profileImageUrl': profileImageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    List<String>? skillsList;
    List<String>? skillsWantToLearn;

    // Handle both string and list formats for skills
    if (map['skills'] != null) {
      if (map['skills'] is String) {
        skillsList = (map['skills'] as String).split(',').map((s) => s.trim()).toList();
      } else if (map['skills'] is List) {
        skillsList = List<String>.from(map['skills']);
      }
    }

    // Handle skillsWantToLearn field
    if (map['skillsWantToLearn'] != null) {
      if (map['skillsWantToLearn'] is String) {
        skillsWantToLearn = (map['skillsWantToLearn'] as String).split(',').map((s) => s.trim()).toList();
      } else if (map['skillsWantToLearn'] is List) {
        skillsWantToLearn = List<String>.from(map['skillsWantToLearn']);
      }
    }

    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      username: map['username'],
      bio: map['bio'],
      skillsList: skillsList,
      skillsWantToLearn: skillsWantToLearn, // NEW FIELD
      profileImageUrl: map['profileImageUrl'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Copy with method for updates
  UserModel copyWith({
    String? username,
    String? bio,
    List<String>? skillsList,
    List<String>? skillsWantToLearn, // NEW FIELD
    String? profileImageUrl,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      skillsList: skillsList ?? this.skillsList,
      skillsWantToLearn: skillsWantToLearn ?? this.skillsWantToLearn, // NEW FIELD
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // For JSON serialization (if needed)
  Map<String, dynamic> toJson() => toMap();
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel.fromMap(json);
}