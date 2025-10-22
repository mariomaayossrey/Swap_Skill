import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String? username;
  final String? bio;
  final String? skills;
  final String? profileImage;
  final DateTime createdAt;
  final bool isOnline;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.username,
    this.bio,
    this.skills,
    this.profileImage,
    required this.createdAt,
    this.isOnline = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      username: map['username'],
      bio: map['bio'],
      skills: map['skills'],
      profileImage: map['profileImage'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isOnline: map['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'username': username,
      'bio': bio,
      'skills': skills,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'isOnline': isOnline,
    };
  }

  UserModel copyWith({
    String? username,
    String? bio,
    String? skills,
    String? profileImage,
    bool? isOnline,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}