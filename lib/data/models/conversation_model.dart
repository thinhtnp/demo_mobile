import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final String roomId;
  final String tenantId;
  final String landlordId;

  /// ✅ Danh sách userId tham gia chat (tenant + landlord)
  final List<String> members;

  /// Tin nhắn cuối
  final String lastMessage;

  /// Người gửi tin cuối
  final String lastSenderId;

  final Timestamp lastMessageAt;
  final Timestamp createdAt;

  Conversation({
    required this.id,
    required this.roomId,
    required this.tenantId,
    required this.landlordId,
    required this.members,
    required this.lastMessage,
    required this.lastSenderId,
    required this.lastMessageAt,
    required this.createdAt,
  });

  // ================= FROM FIRESTORE =================
  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Conversation(
      id: doc.id,
      roomId: data['roomId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      landlordId: data['landlordId'] ?? '',
      members: List<String>.from(data['members'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      lastSenderId: data['lastSenderId'] ?? '',
      lastMessageAt: data['lastMessageAt'] ?? Timestamp.now(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'tenantId': tenantId,
      'landlordId': landlordId,
      'members': members,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageAt': lastMessageAt,
      'createdAt': createdAt,
    };
  }
}
