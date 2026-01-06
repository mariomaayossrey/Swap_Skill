// lib/features/chat/data/models/message.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, bool> deletedFor;

  Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isRead = false,
    this.deletedFor = const {},
  });

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final raw = doc.data() as Map<String, dynamic>? ?? {};

    DateTime parsedTimestamp;
    try {
      final ts = raw['timestamp'];
      if (ts is Timestamp) {
        parsedTimestamp = ts.toDate();
      } else if (ts is DateTime) {
        parsedTimestamp = ts;
      } else {
        parsedTimestamp = DateTime.now();
      }
    } catch (_) {
      parsedTimestamp = DateTime.now();
    }

    Map<String, bool> parsedDeletedFor = {};
    try {
      parsedDeletedFor = Map<String, bool>.from(raw['deletedFor'] ?? {});
    } catch (_) {
      parsedDeletedFor = {};
    }

    return Message(
      id: doc.id,
      senderId: raw['senderId'] ?? '',
      text: raw['text'] ?? '',
      timestamp: parsedTimestamp,
      isRead: raw['isRead'] ?? false,
      deletedFor: parsedDeletedFor,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'deletedFor': deletedFor,
    };
  }
}