import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String senderId;
  final String text;

  /// text | image | system (mở rộng sau)
  final String type;

  /// đánh dấu đã đọc
  final bool isRead;
  final Timestamp createdAt;

  Message({
    required this.id,
    required this.senderId,
    required this.text,
    this.type = 'text',
    this.isRead = false,
    required this.createdAt,
  });

  // ================= FROM FIRESTORE =================
  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Message(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      type: data['type'] ?? 'text',
      isRead: data['isRead'] ?? false,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'type': type,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }
}
