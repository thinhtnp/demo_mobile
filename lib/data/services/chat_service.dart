import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _conversationRef =>
      _firestore.collection('conversations');

  CollectionReference get _notificationRef =>
      _firestore.collection('notifications');

  // =====================================================
  // 🔹 GET OR CREATE CONVERSATION (NO DUPLICATE)
  // =====================================================
  Future<String> getOrCreateConversation({
    required String roomId,
    required String roomTitle,
    required String tenantId,
    required String tenantName,
    required String landlordId,
    required String landlordName,
  }) async {
    final query = await _conversationRef
        .where('roomId', isEqualTo: roomId)
        .where('tenantId', isEqualTo: tenantId)
        .where('landlordId', isEqualTo: landlordId)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    }

    final docRef = await _conversationRef.add({
      'roomId': roomId,
      'roomTitle': roomTitle,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'landlordId': landlordId,
      'landlordName': landlordName,
      'members': [tenantId, landlordId],
      'lastMessage': '',
      'lastSenderId': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // =====================================================
  // 🔹 GET CONVERSATIONS FOR USER
  // =====================================================
  Stream<List<Conversation>> getConversationsForUser(String userId) {
    return _conversationRef
        .where('members', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
          snapshot.docs.map(Conversation.fromFirestore).toList(),
    );
  }

  // =====================================================
  // 🔹 GET MESSAGES
  // =====================================================
  Stream<List<Message>> getMessages(String conversationId) {
    return _conversationRef
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(Message.fromFirestore).toList(),
    );
  }

  // =====================================================
  // 🔹 SEND MESSAGE (TEXT)
  // =====================================================
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final convoRef = _conversationRef.doc(conversationId);
    final convoSnap = await convoRef.get();

    if (!convoSnap.exists) return;

    final data = convoSnap.data() as Map<String, dynamic>;

    final tenantId = data['tenantId'];
    final tenantName = data['tenantName'] ?? '';
    final landlordId = data['landlordId'];
    final landlordName = data['landlordName'] ?? '';
    final roomId = data['roomId'];
    final roomTitle = data['roomTitle'] ?? '';

    // =================================================
    // ✅ KIỂM TRA: CÓ PHẢI TIN NHẮN ĐẦU TIÊN KHÔNG
    // =================================================
    final messagesSnap = await convoRef
        .collection('messages')
        .limit(1)
        .get();

    final isFirstMessage = messagesSnap.docs.isEmpty;

    // =================================================
    // ✅ NẾU LÀ TIN ĐẦU + NGƯỜI GỬI LÀ TENANT
    // → GỬI TIN THÔNG TIN PHÒNG
    // =================================================
    if (isFirstMessage && senderId == tenantId) {
      await convoRef.collection('messages').add({
        'senderId': senderId,
        'type': 'room',
        'text': 'Thông tin phòng đang quan tâm',
        'roomId': roomId,
        'roomTitle': roomTitle,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // =================================================
    // 🔹 SEND TEXT MESSAGE
    // =================================================
    await convoRef.collection('messages').add({
      'senderId': senderId,
      'text': text,
      'type': 'text',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await convoRef.update({
      'lastMessage': text,
      'lastSenderId': senderId,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    // =================================================
    // 🔔 CREATE NOTIFICATION
    // =================================================
    final isSenderTenant = senderId == tenantId;
    final receiverId = isSenderTenant ? landlordId : tenantId;
    final senderName = isSenderTenant ? tenantName : landlordName;

    await _notificationRef.add({
      'receiverId': receiverId,
      'senderId': senderId,
      'senderName': senderName,
      'roomId': roomId,
      'roomTitle': roomTitle,
      'conversationId': conversationId,
      'message': text,
      'type': 'chat',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =====================================================
  // 🔹 MARK MESSAGES AS READ
  // =====================================================
  Future<void> markMessagesAsRead(
      String conversationId,
      String userId,
      ) async {
    final messages = await _conversationRef
        .doc(conversationId)
        .collection('messages')
        .where('senderId', isNotEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in messages.docs) {
      await doc.reference.update({'isRead': true});
    }
  }
  // =====================================================
  // 🗑️ DELETE CONVERSATION (XOÁ CUỘC TRÒ CHUYỆN)
  // =====================================================
  Future<void> deleteConversation(String conversationId) async {
    final convoRef = _conversationRef.doc(conversationId);

    // 1️⃣ XOÁ TOÀN BỘ MESSAGES TRONG CONVERSATION
    final messages = await convoRef.collection('messages').get();
    for (final doc in messages.docs) {
      await doc.reference.delete();
    }

    // 2️⃣ XOÁ CÁC NOTIFICATION LIÊN QUAN
    final notiSnap = await _notificationRef
        .where('conversationId', isEqualTo: conversationId)
        .get();

    for (final doc in notiSnap.docs) {
      await doc.reference.delete();
    }

    // 3️⃣ XOÁ CONVERSATION
    await convoRef.delete();
  }

}
