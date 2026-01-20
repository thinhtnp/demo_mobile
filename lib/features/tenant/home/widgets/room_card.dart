import 'package:flutter/material.dart';
import '../../../../data/models/room_model.dart';

class RoomCard extends StatelessWidget {
  final Room room;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;

  const RoomCard({
    super.key,
    required this.room,
    required this.onTap,
    this.onFavorite,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
        child: Row(
          children: [
            // ===== IMAGE =====
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Stack(
                children: [
                  _buildImage(),
                  _buildStatusBadge(),
                ],
              ),
            ),

            // ===== INFO =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 4),
                    _buildPrice(),
                    const SizedBox(height: 4),
                    _buildArea(),
                    const SizedBox(height: 4),
                    _buildAddress(),
                  ],
                ),
              ),
            ),

            // ===== FAVORITE =====
            if (onFavorite != null)
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                ),
                onPressed: onFavorite,
              ),
          ],
        ),
      ),
    );
  }

  // ================= IMAGE =================
  Widget _buildImage() {
    if (room.coverImage.isEmpty) {
      return Container(
        width: 120,
        height: 120,
        color: Colors.grey[300],
        child: const Icon(Icons.image, size: 40),
      );
    }

    return Image.network(
      room.coverImage,
      width: 120,
      height: 120,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 120,
        height: 120,
        color: Colors.grey[300],
        child: const Icon(Icons.broken_image, size: 40),
      ),
    );
  }

  // ================= STATUS =================
  Widget _buildStatusBadge() {
    // 🔧 SỬA LOGIC STATUS (ĐỒNG BỘ TOÀN APP)
    final bool isAvailable = room.status == 'available';

    return Positioned(
      top: 6,
      left: 6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isAvailable ? Colors.green : Colors.grey,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          isAvailable ? 'Còn phòng' : 'Hết phòng',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ================= TEXT =================
  Widget _buildTitle() {
    return Text(
      room.title.isNotEmpty ? room.title : 'Không có tiêu đề',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  Widget _buildPrice() {
    return Text(
      '${room.price} đ / tháng',
      style: const TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildArea() {
    return Text(
      'Diện tích: ${room.area} m²',
      style: const TextStyle(fontSize: 12),
    );
  }

  Widget _buildAddress() {
    return Text(
      room.address.isNotEmpty ? room.address : 'Chưa có địa chỉ',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}
