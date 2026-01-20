import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  final User firebaseUser;
  final AppUser appUser;
  final DateTime createdAt;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.firebaseUser,
    required this.appUser,
    required this.createdAt,
    required this.onLogout,
  });

  static const themeColor = Color(0xFFFF9800);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: themeColor.withOpacity(0.1),
      appBar: AppBar(
        title: const Text('Tài khoản'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 20),
            _infoCard(),
            const Spacer(),
            _logoutButton(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: themeColor,
          child: const Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          appUser.name.isNotEmpty ? appUser.name : 'Người thuê',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          appUser.email,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  // ================= INFO CARD =================
  Widget _infoCard() {
    return Card(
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
    );
  }

  // ================= LOGOUT =================
  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text('Đăng xuất'),
        style: ElevatedButton.styleFrom(
          backgroundColor: themeColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: onLogout,
      ),
    );
  }

  // ================= HELPERS =================
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
