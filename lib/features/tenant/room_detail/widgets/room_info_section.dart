import 'package:flutter/material.dart';
import '../../../../data/models/room_model.dart';

class RoomInfoSection extends StatelessWidget {
  final Room room;

  const RoomInfoSection({
    super.key,
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    // ===== FIX LOGIC STATUS =====
    final bool isAvailable = room.status == 'available';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== TITLE =====
          Text(
            room.title.isNotEmpty ? room.title : 'Không có tiêu đề',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // ===== PRICE + STATUS =====
          Row(
            children: [
              Text(
                '${room.price} đ / tháng',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              _statusChip(isAvailable),
            ],
          ),

          const SizedBox(height: 12),

          // ===== INFO ROWS =====
          _infoRow(
            icon: Icons.square_foot,
            label: 'Diện tích',
            value: '${room.area} m²',
          ),
          _infoRow(
            icon: Icons.location_on,
            label: 'Địa chỉ',
            value: room.address.isNotEmpty
                ? room.address
                : 'Chưa cập nhật',
          ),
          _infoRow(
            icon: Icons.map,
            label: 'Khu vực',
            value: '${room.district}, ${room.city}',
          ),
          _infoRow(
            icon: Icons.home_work,
            label: 'Loại phòng',
            value: room.type,
          ),

          const Divider(height: 32),

          // ===== DESCRIPTION =====
          const Text(
            'Mô tả',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            room.description.isNotEmpty
                ? room.description
                : 'Chủ trọ chưa cung cấp mô tả cho phòng này.',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ================= INFO ROW =================
  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS CHIP =================
  Widget _statusChip(bool isAvailable) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green : Colors.grey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAvailable ? 'Còn phòng' : 'Hết phòng',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
