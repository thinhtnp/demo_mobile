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

          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final convo = conversations[index];

              final isLandlord = convo.landlordId == currentUserId;
              final otherUserId =
              isLandlord ? convo.tenantId : convo.landlordId;
              final otherUserName =
              isLandlord ? convo.tenantName : convo.landlordName;

              // ================= SWIPE TO DELETE =================
              return Dismissible(
                key: ValueKey(convo.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  return await _confirmDelete(context);
                },
                onDismissed: (_) async {
                  await _chatService.deleteConversation(convo.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã xoá cuộc trò chuyện'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                child: _conversationTile(
                  context,
                  convo,
                  otherUserId,
                  otherUserName,
                ),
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
      String otherUserName,
      ) {
    return FutureBuilder<List<DocumentSnapshot?>>(
      future: Future.wait<DocumentSnapshot?>([
        // LOAD USER nếu thiếu tên
        otherUserName.isEmpty
            ? FirebaseFirestore.instance
            .collection('users')
            .doc(otherUserId)
            .get()
            : Future.value(null),

        // LOAD ROOM nếu thiếu tiêu đề
        convo.roomTitle.isEmpty
            ? FirebaseFirestore.instance
            .collection('rooms')
            .doc(convo.roomId)
            .get()
            : Future.value(null),
      ]),
      builder: (context, snapshot) {
        String displayName = otherUserName;
        String roomTitle = convo.roomTitle;

        if (snapshot.hasData) {
          final userSnap = snapshot.data![0];
          final roomSnap = snapshot.data![1];

          if (displayName.isEmpty &&
              userSnap != null &&
              userSnap.exists) {
            displayName =
                (userSnap.data() as Map<String, dynamic>)['name'] ??
                    'Người dùng';
          }

          if (roomTitle.isEmpty &&
              roomSnap != null &&
              roomSnap.exists) {
            roomTitle =
                (roomSnap.data() as Map<String, dynamic>)['title'] ??
                    'Phòng';
          }
        }

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.orange.shade100,
            child: const Icon(Icons.person, color: Colors.orange),
          ),
          title: Text(
            displayName.isNotEmpty ? displayName : 'Người dùng',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phòng: $roomTitle',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                convo.lastMessage.isEmpty
                    ? 'Chưa có tin nhắn'
                    : convo.lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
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

  // ================= CONFIRM DELETE =================
  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá cuộc trò chuyện'),
        content: const Text(
          'Bạn có chắc chắn muốn xoá cuộc trò chuyện này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Xoá',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  String _formatTime(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
