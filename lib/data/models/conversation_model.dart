import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;

  // ================= ROOM =================
  final String roomId;
  final String roomTitle;

  // ================= USERS =================
  final String tenantId;
  final String tenantName;

  final String landlordId;
  final String landlordName;

  /// Danh sách userId tham gia chat
  final List<String> members;

  final String lastMessage;
  final String lastSenderId;
  final Timestamp lastMessageAt;
  final Timestamp createdAt;

  Conversation({
    required this.id,
    required this.roomId,
    required this.roomTitle,
    required this.tenantId,
    required this.tenantName,
    required this.landlordId,
    required this.landlordName,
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
      roomTitle: data['roomTitle'] ?? '',
      tenantId: data['tenantId'] ?? '',
      tenantName: data['tenantName'] ?? '',
      landlordId: data['landlordId'] ?? '',
      landlordName: data['landlordName'] ?? '',
      members: (data['members'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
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
      'roomTitle': roomTitle,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'landlordId': landlordId,
      'landlordName': landlordName,
      'members': members,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageAt': lastMessageAt,
      'createdAt': createdAt,
    };
  }
}
