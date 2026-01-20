import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/services/chat_service.dart';
import '../../../data/models/conversation_model.dart';
import 'chat_screen.dart';

class ConversationListScreen extends StatelessWidget {
  ConversationListScreen({super.key});

  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Vui lòng đăng nhập')),
      );
    }

    final currentUserId = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tin nhắn'),
      ),
      body: StreamBuilder<List<Conversation>>(
        stream: _chatService.getConversationsForUser(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Chưa có cuộc trò chuyện nào'),
            );
          }

          final conversations = snapshot.data!;

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final convo = conversations[index];

              final otherUserId =
              convo.tenantId == currentUserId
                  ? convo.landlordId
                  : convo.tenantId;

              return _conversationTile(
                context,
                convo,
                otherUserId,
              );
            },
          );
        },
      ),
    );
  }

  // ================= TILE =================
  Widget _conversationTile(
      BuildContext context,
      Conversation convo,
      String otherUserId,
      ) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('rooms')
          .doc(convo.roomId)
          .get(),
      builder: (context, snapshot) {
        final roomData =
        snapshot.hasData && snapshot.data!.exists
            ? snapshot.data!.data() as Map<String, dynamic>
            : null;

        final roomTitle = roomData?['title'] ?? 'Phòng';
        final roomImage = roomData?['coverImage'];

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.orange.shade100,
            backgroundImage:
            roomImage != null && roomImage.isNotEmpty
                ? NetworkImage(roomImage)
                : null,
            child: roomImage == null
                ? const Icon(Icons.home, color: Colors.orange)
                : null,
          ),
          title: Text(
            roomTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            convo.lastMessage.isEmpty
                ? 'Chưa có tin nhắn'
                : convo.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            _formatTime(convo.lastMessageAt),
            style: const TextStyle(fontSize: 12),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  conversationId: convo.id,
                  otherUserId: otherUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
