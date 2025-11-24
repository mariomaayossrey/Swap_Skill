class ExploreUser {
  final String id;
  final String username;
  final String email;
  final String? profileImage;
  final String city;
  final List<String> skills;
  final List<String> desiredSkills;
  final double rating;
  final int completedSwaps;
  final DateTime joinedDate;

  ExploreUser({
    required this.id,
    required this.username,
    required this.email,
    this.profileImage,
    required this.city,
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
      city: map['city'] ?? '',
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
      'city': city,
      'skills': skills,
      'desiredSkills': desiredSkills,
      'rating': rating,
      'completedSwaps': completedSwaps,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }
}