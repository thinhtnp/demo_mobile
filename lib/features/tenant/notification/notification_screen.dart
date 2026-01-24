import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../shared/chat/chat_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Chưa đăng nhập')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        backgroundColor: Colors.orange,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('receiverId', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Có lỗi khi tải thông báo'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Chưa có thông báo'),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>? ?? {};

              return _notificationItem(
                context,
                id: doc.id,
                senderName: data['senderName'] ?? 'Người dùng',
                roomTitle: data['roomTitle'] ?? '',
                message: data['message'] ?? '',
                isRead: data['isRead'] ?? false,
                conversationId: data['conversationId'],
                senderId: data['senderId'],
              );
            },
          );
        },
      ),
    );
  }

  // ================= ITEM =================
  Widget _notificationItem(
      BuildContext context, {
        required String id,
        required String senderName,
        required String roomTitle,
        required String message,
        required bool isRead,
        required String? conversationId,
        required String? senderId,
      }) {
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,

      //NỀN KHI VUỐT
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),

      //XÁC NHẬN XOÁ
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Xoá thông báo'),
            content:
            const Text('Bạn có chắc chắn muốn xoá thông báo này không?'),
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
      },

      // 👉 XOÁ FIRESTORE
      onDismissed: (_) async {
        await FirebaseFirestore.instance
            .collection('notifications')
            .doc(id)
            .delete();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xoá thông báo')),
        );
      },

      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
          isRead ? Colors.grey.shade300 : Colors.orange.shade100,
          child: Icon(
            Icons.chat,
            color: isRead ? Colors.grey : Colors.orange,
          ),
        ),
        title: Text(
          senderName,
          style: TextStyle(
            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (roomTitle.isNotEmpty)
              Text(
                'Phòng: $roomTitle',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            const SizedBox(height: 2),
            Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: !isRead
            ? Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.orange,
            shape: BoxShape.circle,
          ),
        )
            : null,
        onTap: () async {
          await FirebaseFirestore.instance
              .collection('notifications')
              .doc(id)
              .update({'isRead': true});

          if (conversationId == null || senderId == null) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                conversationId: conversationId,
                otherUserId: senderId,
              ),
            ),
          );
        },
      ),
    );
  }
}
