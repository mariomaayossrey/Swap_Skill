import '../../../../core/entities/UserEntity.dart';

class UserMapper {
  static UserEntity fromMap(Map<String, dynamic> map) {
    return UserEntity.fromMap(map);
  }

  static Map<String, dynamic> toMap(UserEntity entity) {
    return entity.toMap();
  }

  static UserEntity fromDocument(Map<String, dynamic> data, String id) {
    return UserEntity.fromMap({
      'id': id,
      ...data,
    });
  }
}