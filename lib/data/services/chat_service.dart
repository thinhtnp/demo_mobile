import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _conversationRef =>
      _firestore.collection('conversations');

  // =====================================================
  // 🔹 GET OR CREATE CONVERSATION (SAFE – NO DUPLICATE)
  // =====================================================
  Future<String> getOrCreateConversation({
    required String roomId,
    required String tenantId,
    required String landlordId,
  }) async {
    // 🔎 TÌM conversation đã tồn tại
    final query = await _conversationRef
        .where('roomId', isEqualTo: roomId)
        .where('tenantId', isEqualTo: tenantId)
        .where('landlordId', isEqualTo: landlordId)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    }

    // ➕ CHƯA CÓ → TẠO MỚI
    final docRef = await _conversationRef.add({
      'roomId': roomId,
      'tenantId': tenantId,
      'landlordId': landlordId,
      'members': [tenantId, landlordId],
      'lastMessage': '',
      'lastSenderId': '',
      'lastMessageAt': Timestamp.now(),
      'createdAt': Timestamp.now(),
    });

    return docRef.id;
  }

  // =====================================================
  // 🔹 GET CONVERSATIONS FOR USER (TENANT + LANDLORD)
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
  // 🔹 GET MESSAGES (REALTIME + HISTORY)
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
  // 🔹 SEND MESSAGE
  // =====================================================
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final convoRef = _conversationRef.doc(conversationId);

    await convoRef.collection('messages').add({
      'senderId': senderId,
      'text': text,
      'type': 'text',
      'isRead': false,
      'createdAt': Timestamp.now(),
    });

    await convoRef.update({
      'lastMessage': text,
      'lastSenderId': senderId,
      'lastMessageAt': Timestamp.now(),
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
}
