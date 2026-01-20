import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/room_model.dart';
import 'edit_room_screen.dart';

class MyRoomsScreen extends StatelessWidget {
  const MyRoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phòng đã đăng'),
      ),
      body: user == null
          ? const Center(child: Text('Chưa đăng nhập'))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rooms')
            .where('ownerId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // ===== LOADING =====
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ===== ERROR =====
          if (snapshot.hasError) {
            return const Center(
              child: Text('Có lỗi xảy ra khi tải dữ liệu'),
            );
          }

          // ===== EMPTY =====
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Bạn chưa đăng phòng nào'),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];

              // ✅ DÙNG CHUNG MAPPING
              final Room room = Room.fromFirestore(doc);

              return _roomCard(context, room);
            },
          );
        },
      ),
    );
  }

  // ================= ROOM CARD =================
  Widget _roomCard(BuildContext context, Room room) {
    final bool isAvailable = room.status == 'available';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // ================= IMAGE =================
          if (room.coverImage.isNotEmpty)
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                room.coverImage,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 160,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 48),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= TITLE =================
                Text(
                  room.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 6),

                // ================= PRICE + AREA =================
                Text(
                  'Giá: ${room.price}đ  •  ${room.area}m²',
                  style: const TextStyle(color: Colors.red),
                ),

                const SizedBox(height: 4),

                // ================= ADDRESS =================
                Text(
                  '${room.district}, ${room.city}',
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 8),

                // ================= AMENITIES (SẴN CHO FILTER) =================
                if (room.amenities.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: -6,
                    children: room.amenities
                        .take(4)
                        .map(
                          (a) => Chip(
                        label: Text(
                          a,
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: Colors.orange.shade50,
                      ),
                    )
                        .toList(),
                  ),

                const SizedBox(height: 12),

                // ================= STATUS + ACTIONS =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(
                        isAvailable ? 'Còn phòng' : 'Hết phòng',
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor:
                      isAvailable ? Colors.green : Colors.grey,
                    ),

                    Row(
                      children: [
                        // ===== TOGGLE STATUS =====
                        IconButton(
                          tooltip: 'Đổi trạng thái',
                          icon: Icon(
                            isAvailable
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.orange,
                          ),
                          onPressed: () => _confirmToggleStatus(
                            context,
                            room.id,
                            isAvailable,
                          ),
                        ),

                        // ===== EDIT =====
                        IconButton(
                          tooltip: 'Chỉnh sửa',
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    EditRoomScreen(room: room),
                              ),
                            );
                            // StreamBuilder tự refresh
                          },
                        ),
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= CONFIRM TOGGLE STATUS =================
  Future<void> _confirmToggleStatus(
      BuildContext context,
      String roomId,
      bool current,
      ) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Đổi trạng thái phòng'),
        content: Text(
          current
              ? 'Bạn muốn chuyển phòng sang trạng thái HẾT PHÒNG?'
              : 'Bạn muốn chuyển phòng sang trạng thái CÒN PHÒNG?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _toggleStatus(roomId, current);
    }
  }

  // ================= TOGGLE STATUS =================
  Future<void> _toggleStatus(String roomId, bool current) async {
    try {
      await FirebaseFirestore.instance
          .collection('rooms')
          .doc(roomId)
          .update({
        'status': current ? 'unavailable' : 'available',
      });
    } catch (e) {
      debugPrint('Toggle status error: $e');
    }
  }
}
