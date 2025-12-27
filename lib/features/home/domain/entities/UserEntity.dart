class UserEntity {
  final String id;
  final String email;
  final String username;
  final String? bio;
  final List<String> skillsList;
  final List<String> skillsWantToLearn;
  final String? profileImageBase64;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserEntity({
    required this.id,
    required this.email,
    required this.username,
    this.bio,
    this.skillsList = const [],
    this.skillsWantToLearn = const [],
    this.profileImageBase64,
    required this.createdAt,
    required this.updatedAt,
  });

  int get skillsHaveCount => skillsList.length;
  int get skillsWantCount => skillsWantToLearn.length;

  factory UserEntity.defaultEntity({
    required String id,
    String? email,
    String? username,
  }) {
    return UserEntity(
      id: id,
      email: email ?? 'Unknown',
      username: username ?? 'User',
      bio: null,
      skillsList: const [],
      skillsWantToLearn: const [],
      profileImageBase64: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}