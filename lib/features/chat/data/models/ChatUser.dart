// lib/features/chat/data/models/chat_user.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatUser {
  final String id;
  final String name;
  final String email;
  final String? profileImageBase64;
  final List<String> skillsToTeach;
  final List<String> skillsToLearn;
  final DateTime? lastSeen;
  final bool isOnline;
  final String? deviceToken;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageBase64,
    this.skillsToTeach = const [],
    this.skillsToLearn = const [],
    this.lastSeen,
    this.isOnline = false,
    this.deviceToken
  });

  factory ChatUser.fromFirestore(Map<String, dynamic> data, String userId) {
    DateTime? lastSeen;
    dynamic lastSeenData = data['lastSeen'];

    if (lastSeenData is Timestamp) {
      lastSeen = lastSeenData.toDate();
    } else if (lastSeenData is DateTime) {
      lastSeen = lastSeenData;
    } else if (lastSeenData != null) {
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
      name: data['name'] ?? data['username'] ?? 'Unknown User', // Add username fallback
      email: data['email'] ?? '',
      profileImageBase64: data['profileImageBase64'],
      skillsToTeach: List<String>.from(data['skillsToTeach'] ?? data['skills'] ?? []),
      skillsToLearn: List<String>.from(data['skillsToLearn'] ?? data['desiredSkills'] ?? data['skillsWantToLearn'] ?? []),
      lastSeen: lastSeen,
      isOnline: data['isOnline'] ?? false,
      deviceToken: data['deviceToken'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'profileImageBase64': profileImageBase64,
      'skillsToTeach': skillsToTeach,
      'skillsToLearn': skillsToLearn,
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

  static String getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }
}