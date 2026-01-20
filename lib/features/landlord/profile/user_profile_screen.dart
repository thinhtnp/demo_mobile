import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/user_model.dart';


class UserProfileScreen extends StatelessWidget {
  final User? firebaseUser;
  final AppUser appUser;
  final DateTime createdAt;
  final VoidCallback onLogout;

  const UserProfileScreen({
    super.key,
    required this.firebaseUser,
    required this.appUser,
    required this.createdAt,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    const themeColor = Color(0xFFFFEB3B);

    return Scaffold(
      backgroundColor: themeColor.withOpacity(0.15),
      appBar: AppBar(
        title: const Text('Thông tin cá nhân'),
        backgroundColor: themeColor,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: themeColor,
              child: const Icon(Icons.person, size: 50, color: Colors.black),
            ),
            const SizedBox(height: 20),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _infoRow(Icons.badge, 'Tên', appUser.name),
                    _infoRow(Icons.email, 'Email', appUser.email),
                    _infoRow(
                      Icons.phone,
                      'Số điện thoại',
                      appUser.phone.isEmpty ? 'Chưa cập nhật' : appUser.phone,
                    ),
                    _infoRow(Icons.security, 'Vai trò', appUser.role),
                    _infoRow(
                      Icons.calendar_today,
                      'Ngày tạo',
                      _formatDate(createdAt),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Đăng xuất'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.black,
                ),
                onPressed: onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[700]),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
