class ExploreUser {
  final String id;
  final String username;
  final String email;
  final String? profileImage;
  final String? profileImageBase64;
  final List<String> skills;
  final List<String> desiredSkills;
  final double rating;
  final int completedSwaps;
  final DateTime joinedDate;

  ExploreUser( {
    required this.id,
    required this.username,
    required this.email,
    this.profileImage,
    this.profileImageBase64,
    required this.skills,
    required this.desiredSkills,
    this.rating = 0.0,
    this.completedSwaps = 0,
    required this.joinedDate,
  });

  factory ExploreUser.fromMap(Map<String, dynamic> map, String id) {
    return ExploreUser(
      id: id,
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
      profileImageBase64: map['profileImageBase64'],
      skills: List<String>.from(map['skills'] ?? []),
      desiredSkills: List<String>.from(map['desiredSkills'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      completedSwaps: map['completedSwaps'] ?? 0,
      joinedDate: DateTime.parse(map['joinedDate'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'profileImage': profileImage,
      'skills': skills,
      'desiredSkills': desiredSkills,
      'rating': rating,
      'completedSwaps': completedSwaps,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }
}