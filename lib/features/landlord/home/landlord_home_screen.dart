import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../manage_room/my_rooms_screen.dart';
import '../add_room/add_room_screen.dart';
import '../notification/notification_screen.dart';

class LandlordHomeScreen extends StatelessWidget {
  final VoidCallback onGoToChat;
  final VoidCallback? onGoToNotification;

  const LandlordHomeScreen({
    super.key,
    required this.onGoToChat,
    this.onGoToNotification,
  });

  // ================= STREAM COUNT =================
  Stream<int> _countRooms(String uid) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('ownerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> _countAvailableRooms(String uid) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('ownerId', isEqualTo: uid)
        .where('status', isEqualTo: 'available')
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> _countUnreadMessages(String uid) {
    return FirebaseFirestore.instance
        .collection('conversations')
        .where('landlordId', isEqualTo: uid)
        .where('landlordUnread', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.length);
  }

  Stream<int> _countNotifications(String uid) {
    return FirebaseFirestore.instance
        .collection('notifications')
        .where('receiverId', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Trang chủ chủ nhà',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(user),
            const SizedBox(height: 20),

            // ===== PHÒNG =====
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<int>(
                    stream: _countRooms(user.uid),
                    builder: (_, s) => _StatCard(
                      title: 'Phòng đã đăng',
                      value: '${s.data ?? 0}',
                      icon: Icons.home_work,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<int>(
                    stream: _countAvailableRooms(user.uid),
                    builder: (_, s) => _StatCard(
                      title: 'Còn trống',
                      value: '${s.data ?? 0}',
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ===== CHAT + NOTI =====
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<int>(
                    stream: _countUnreadMessages(user.uid),
                    builder: (_, s) => _StatCard(
                      title: 'Tin nhắn',
                      value: '${s.data ?? 0}',
                      icon: Icons.chat,
                      color: Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<int>(
                    stream: _countNotifications(user.uid),
                    builder: (_, s) => _StatCard(
                      title: 'Thông báo',
                      value: '${s.data ?? 0}',
                      icon: Icons.notifications,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ================= QUICK ACTION =================
            const Text(
              'Thao tác nhanh',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _QuickActionCard(
                  icon: Icons.add_home,
                  title: 'Đăng phòng',
                  subtitle: 'Tạo bài đăng mới',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddRoomScreen(),
                      ),
                    );
                  },
                ),
                _QuickActionCard(
                  icon: Icons.list_alt,
                  title: 'Quản lý phòng',
                  subtitle: 'Xem & chỉnh sửa',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MyRoomsScreen(),
                      ),
                    );
                  },
                ),
                _QuickActionCard(
                  icon: Icons.chat_bubble_outline,
                  title: 'Tin nhắn',
                  subtitle: 'Trao đổi người thuê',
                  onTap: onGoToChat,
                ),
                _QuickActionCard(
                  icon: Icons.notifications_none,
                  title: 'Thông báo',
                  subtitle: 'Tin mới',
                  onTap: () {
                    if (onGoToNotification != null) {
                      onGoToNotification!();
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _header(User user) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (_, snap) {
        final name = snap.data?.get('name') ?? 'Chủ trọ';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 30, color: Colors.orange),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Xin chào 👋',
                      style: TextStyle(color: Colors.white70)),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================= STAT CARD =================
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ================= QUICK ACTION =================
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.orange.shade100,
                child: Icon(icon, color: Colors.orange),
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
