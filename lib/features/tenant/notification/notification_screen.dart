import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
            .where('userId', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // ===== ERROR =====
          if (snapshot.hasError) {
            return const Center(
              child: Text('Có lỗi khi tải thông báo'),
            );
          }

          // ===== LOADING =====
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ===== EMPTY =====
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
              final data =
                  docs[index].data() as Map<String, dynamic>? ?? {};

              return _notificationItem(
                context,
                id: docs[index].id,
                title: data['title'] ?? 'Thông báo',
                body: data['body'] ?? '',
                isRead: data['isRead'] ?? false,
                type: data['type'] ?? 'system',
              );
            },
          );
        },
      ),
    );
  }

  // ================= NOTIFICATION ITEM =================
  Widget _notificationItem(
      BuildContext context, {
        required String id,
        required String title,
        required String body,
        required bool isRead,
        required String type,
      }) {
    IconData icon = Icons.notifications;

    if (type == 'room') icon = Icons.home;
    if (type == 'chat') icon = Icons.chat;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
        isRead ? Colors.grey.shade300 : Colors.orange.shade100,
        child: Icon(
          icon,
          color: isRead ? Colors.grey : Colors.orange,
        ),
      ),
      title: Text(
        title.isNotEmpty ? title : 'Thông báo',
        style: TextStyle(
          fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: body.isNotEmpty
          ? Text(
        body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      )
          : null,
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
        try {
          await FirebaseFirestore.instance
              .collection('notifications')
              .doc(id)
              .update({'isRead': true});
        } catch (e) {
          debugPrint('Update notification error: $e');
        }

        // TODO: điều hướng chi tiết (room / chat)
      },
    );
  }
}
