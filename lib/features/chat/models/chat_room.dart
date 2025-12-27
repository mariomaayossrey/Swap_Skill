import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoom {
  final String id;
  final List<String> participants;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? lastMessage;
  final Map<String, dynamic> participantData;
  final Map<String, int>? unreadCount;
  final Map<String, bool>? deletedFor; // ✅ NEW

  ChatRoom({
    required this.id,
    required this.participants,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
    this.participantData = const {},
    this.unreadCount,
    this.deletedFor,
  });

  // =========================
  // Get other user
  // =========================
  String getOtherUserId(String currentUserId) {
    return participants.firstWhere(
          (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  // =========================
  // Firestore -> Model
  // =========================
  factory ChatRoom.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return ChatRoom(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessage: data['lastMessage'],
      participantData: Map<String, dynamic>.from(data['participantData'] ?? {}),
      unreadCount: Map<String, int>.from(data['unreadCount'] ?? {}),
      deletedFor: Map<String, bool>.from(data['deletedFor'] ?? {}), // ✅
    );
  }

  // =========================
  // Model -> Firestore
  // =========================
  Map<String, dynamic> toFirestore() {
    return {
      'participants': participants,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastMessage': lastMessage,
      'participantData': participantData,
      'unreadCount': unreadCount,
      'deletedFor': deletedFor, // ✅
    };
  }

  // =========================
  // Helper
  // =========================
  bool isDeletedForUser(String userId) {
    return deletedFor?[userId] == true;
  }
}
