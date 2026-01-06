import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoom {
  final String id;
  final List<String> participants;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? lastMessage;
  final Map<String, dynamic> participantData;
  final Map<String, int>? unreadCount;
  final Map<String, bool>? deletedFor;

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

  String getOtherUserId(String currentUserId) {
    return participants.firstWhere(
          (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  factory ChatRoom.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Parse participants safely
    List<String> participants = [];
    try {
      final rawParticipants = data['participants'];
      if (rawParticipants is List) {
        participants = rawParticipants.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
      }
    } catch (_) {
      participants = [];
    }

    // Parse timestamps safely
    DateTime createdAt;
    try {
      final rawCreated = data['createdAt'];
      if (rawCreated is Timestamp) {
        createdAt = rawCreated.toDate();
      } else if (rawCreated is DateTime) {
        createdAt = rawCreated;
      } else {
        createdAt = DateTime.now();
      }
    } catch (_) {
      createdAt = DateTime.now();
    }

    DateTime updatedAt;
    try {
      final rawUpdated = data['updatedAt'];
      if (rawUpdated is Timestamp) {
        updatedAt = rawUpdated.toDate();
      } else if (rawUpdated is DateTime) {
        updatedAt = rawUpdated;
      } else {
        updatedAt = DateTime.now();
      }
    } catch (_) {
      updatedAt = DateTime.now();
    }

    // lastMessage may be any map or null
    Map<String, dynamic>? lastMessage;
    try {
      if (data['lastMessage'] is Map) {
        lastMessage = Map<String, dynamic>.from(data['lastMessage'] as Map);
      } else {
        lastMessage = null;
      }
    } catch (_) {
      lastMessage = null;
    }

    // participantData
    Map<String, dynamic> participantData = {};
    try {
      participantData = Map<String, dynamic>.from(data['participantData'] ?? {});
    } catch (_) {
      participantData = {};
    }

    // unreadCount: Map<String,int>
    Map<String, int>? unreadCount;
    try {
      final rawUnread = data['unreadCount'];
      if (rawUnread is Map) {
        final tmp = <String, int>{};
        rawUnread.forEach((k, v) {
          try {
            tmp[k.toString()] = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
          } catch (_) {
            tmp[k.toString()] = 0;
          }
        });
        unreadCount = tmp;
      }
    } catch (_) {
      unreadCount = {};
    }

    // deletedFor: Map<String,bool>
    Map<String, bool>? deletedFor;
    try {
      final rawDeleted = data['deletedFor'];
      if (rawDeleted is Map) {
        final tmp = <String, bool>{};
        rawDeleted.forEach((k, v) {
          tmp[k.toString()] = v == true;
        });
        deletedFor = tmp;
      }
    } catch (_) {
      deletedFor = {};
    }

    return ChatRoom(
      id: doc.id,
      participants: participants,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastMessage: lastMessage,
      participantData: participantData,
      unreadCount: unreadCount,
      deletedFor: deletedFor,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'participants': participants,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastMessage': lastMessage,
      'participantData': participantData,
      'unreadCount': unreadCount,
      'deletedFor': deletedFor,
    };
  }

  bool isDeletedForUser(String userId) {
    return deletedFor?[userId] == true;
  }
}