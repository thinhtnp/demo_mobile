import 'package:flutter/material.dart';
import '../../../../data/models/user_model.dart';

class LandlordInfoCard extends StatelessWidget {
  final AppUser landlord;
  final VoidCallback? onChat;

  const LandlordInfoCard({
    super.key,
    required this.landlord,
    this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // ===== AVATAR =====
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.orange.shade100,
            child: const Icon(
              Icons.person,
              size: 36,
              color: Colors.orange,
            ),
          ),

          const SizedBox(width: 12),

          // ===== INFO =====
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  landlord.name.isNotEmpty
                      ? landlord.name
                      : 'Chủ trọ',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),

                if (landlord.phone.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.phone,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(landlord.phone),
                    ],
                  ),

                if (landlord.phone.isNotEmpty)
                  const SizedBox(height: 2),

                if (landlord.email.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.email,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          landlord.email,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // ===== ACTIONS =====
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.phone, color: Colors.green),
                onPressed: landlord.phone.isNotEmpty
                    ? () {
                  // 👉 sau này gắn url_launcher
                }
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: onChat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
