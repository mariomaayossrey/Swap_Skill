import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatUser {
  final String id;
  final String name;
  final String email;
  final String? profileImageUrl;
  final String? profileImageBase64;
  final List<String> skillsToTeach;
  final List<String> skillsToLearn;
  final String? city;
  final DateTime? lastSeen;
  final bool isOnline;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl,
    this.profileImageBase64,
    this.skillsToTeach = const [],
    this.skillsToLearn = const [],
    this.city,
    this.lastSeen,
    this.isOnline = false,
  });

  factory ChatUser.fromFirestore(Map<String, dynamic> data, String userId ) {
    DateTime? lastSeen;
    dynamic lastSeenData = data['lastSeen'];

    if (lastSeenData is Timestamp) {
      lastSeen = lastSeenData.toDate();
    } else if (lastSeenData is DateTime) {
      lastSeen = lastSeenData;
    } else if (lastSeenData != null) {
      // Try to parse if it's a string or other format
      try {
        if (lastSeenData is String) {
          lastSeen = DateTime.parse(lastSeenData);
        }
      } catch (e) {
        print('Error parsing lastSeen for user $userId: $e');
        lastSeen = null;
      }
    }

    return ChatUser(
      id: userId,
      name: data['name'] ?? 'Unknown User',
      email: data['email'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      profileImageBase64: data['profileImageBase64'],
      skillsToTeach: List<String>.from(data['skillsToTeach'] ?? data['skills'] ?? []),
      skillsToLearn: List<String>.from(data['skillsToLearn'] ?? data['desiredSkills'] ?? []),
      city: data['city'],
      lastSeen: lastSeen,
      isOnline: data['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'profileImageBase64': profileImageBase64,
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

      if (difference.inSeconds < 60) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'min' : 'mins'} ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
      } else if (difference.inDays < 30) {
        final weeks = (difference.inDays / 7).floor();
        return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
      } else {
        final months = (difference.inDays / 30).floor();
        return '$months ${months == 1 ? 'month' : 'months'} ago';
      }
    }

    return 'Offline';
  }

  // Helper method to get current user ID
  static String getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }
}