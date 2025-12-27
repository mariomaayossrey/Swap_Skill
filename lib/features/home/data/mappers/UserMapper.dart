import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swapskill/features/auth/models/user_model.dart';
import 'package:swapskill/features/home/domain/entities/UserEntity.dart';

class UserMapper {
  static UserEntity toEntity(UserModel authModel) {
    return UserEntity(
      id: authModel.id,
      email: authModel.email ?? 'Unknown',
      username: authModel.username ?? 'User',
      bio: authModel.bio,
      skillsList: authModel.skillsList ?? [],
      skillsWantToLearn: authModel.skillsWantToLearn  ?? [],
      profileImageBase64: authModel.profileImageBase64,
      createdAt: authModel.createdAt ?? DateTime.now(),
      updatedAt: authModel.updatedAt ?? DateTime.now(),
    );
  }

  // Convert from Firestore Map directly
  static UserEntity fromFirestoreMap(Map<String, dynamic> map, String id) {
    return UserEntity(
      id: id,
      email: map['email']?.toString() ?? 'Unknown',
      username: map['username']?.toString() ?? 'User',
      bio: map['bio']?.toString(),
      skillsList: List<String>.from(map['skillsList'] ?? []),
      skillsWantToLearn: List<String>.from(map['skillsWantToLearn'] ?? []),
      profileImageBase64: map['profileImageBase64']?.toString(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}