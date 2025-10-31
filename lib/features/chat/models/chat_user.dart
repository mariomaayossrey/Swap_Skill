import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatUser {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final List<String> skillsToTeach;
  final List<String> skillsToLearn;
  final String? city;
  final DateTime? lastSeen;
  final bool isOnline;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.skillsToTeach = const [],
    this.skillsToLearn = const [],
    this.city,
    this.lastSeen,
    this.isOnline = false,
  });

  factory ChatUser.fromFirestore(Map<String, dynamic> data, String userId) {
    return ChatUser(
      id: userId,
      name: data['name'] ?? 'Unknown User',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'] ?? data['profileImage'],
      skillsToTeach: List<String>.from(data['skillsToTeach'] ?? data['skills'] ?? []),
      skillsToLearn: List<String>.from(data['skillsToLearn'] ?? data['desiredSkills'] ?? []),
      city: data['city'],
      lastSeen: data['lastSeen'] != null
          ? (data['lastSeen'] as Timestamp).toDate()
          : null,
      isOnline: data['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'skillsToTeach': skillsToTeach,
      'skillsToLearn': skillsToLearn,
      'city': city,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'isOnline': isOnline,
    };
  }

  String get displaySkills {
    final teaching = skillsToTeach.isNotEmpty
        ? skillsToTeach.take(2).join(', ')
        : 'No skills to teach';
    final learning = skillsToLearn.isNotEmpty
        ? skillsToLearn.take(2).join(', ')
        : 'No skills to learn';
    return 'Teach: $teaching | Learn: $learning';
  }

  String get statusText {
    if (isOnline) return 'Online';
    if (lastSeen != null) {
      final now = DateTime.now();
      final difference = now.difference(lastSeen!);
      if (difference.inMinutes < 1) return 'Just now';
      if (difference.inHours < 1) return '${difference.inMinutes}m ago';
      if (difference.inDays < 1) return '${difference.inHours}h ago';
      return '${difference.inDays}d ago';
    }
    return 'Offline';
  }

  // Helper method to get current user ID
  static String getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }
}