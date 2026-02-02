import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/entities/UserEntity.dart';

class UserMapper {
  static UserEntity toEntity(UserEntity authModel) {
    return UserEntity(
      id: authModel.id,
      email: authModel.email ?? 'Unknown',
      name: authModel.name ?? 'User',
      bio: authModel.bio,
      skillsList: authModel.skillsList ?? [],
      skillsWantToLearn: authModel.skillsWantToLearn  ?? [],
      profileImageBase64: authModel.profileImageBase64,
      createdAt: authModel.createdAt,
      updatedAt: authModel.updatedAt,
      deviceToken: authModel.deviceToken
    );
  }

  // Convert from Firestore Map directly
  static UserEntity fromFirestoreMap(Map<String, dynamic> map, String id) {
    return UserEntity(
      id: id,
      email: map['email']?.toString() ?? 'Unknown',
      name: map['username']?.toString() ?? 'User',
      bio: map['bio']?.toString(),
      skillsList: List<String>.from(map['skillsList'] ?? []),
      skillsWantToLearn: List<String>.from(map['skillsWantToLearn'] ?? []),
      profileImageBase64: map['profileImageBase64']?.toString(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deviceToken: map['device_token']
    );
  }
}