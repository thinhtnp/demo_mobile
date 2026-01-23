import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;

  // ================= USER =================
  final String senderId;

  // ================= CONTENT =================
  /// Nội dung text (với type = text)
  final String text;

  /// text | room | image | system
  final String type;

  // ================= ROOM (chỉ dùng khi type = room) =================
  final String? roomId;
  final String? roomTitle;
  final String? roomImage;
  final num? roomPrice;

  // ================= META =================
  final bool isRead;
  final Timestamp createdAt;

  Message({
    required this.id,
    required this.senderId,
    required this.text,
    this.type = 'text',
    this.roomId,
    this.roomTitle,
    this.roomImage,
    this.roomPrice,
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

      // ✅ ROOM DATA (AN TOÀN – KHÔNG ẢNH HƯỞNG TEXT)
      roomId: data['roomId'],
      roomTitle: data['roomTitle'],
      roomImage: data['roomImage'],
      roomPrice: data['roomPrice'],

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

      // ✅ ROOM DATA
      if (roomId != null) 'roomId': roomId,
      if (roomTitle != null) 'roomTitle': roomTitle,
      if (roomImage != null) 'roomImage': roomImage,
      if (roomPrice != null) 'roomPrice': roomPrice,

      'isRead': isRead,
      'createdAt': createdAt,
    };
  }
}
