import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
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
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;

  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.appUser.name);
    _phoneCtrl = TextEditingController(text: widget.appUser.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileScreen.themeColor.withOpacity(0.08),
      appBar: AppBar(
        title: const Text('Tài khoản'),
        backgroundColor: ProfileScreen.themeColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                _editing = !_editing;
                _nameCtrl.text = widget.appUser.name;
                _phoneCtrl.text = widget.appUser.phone;
              });
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 20),
            _infoCard(),
            const Spacer(),
            if (_editing) _saveButton(),
            if (!_editing) _logoutButton(),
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
          radius: 50,
          backgroundColor: ProfileScreen.themeColor,
          child: const Icon(Icons.person, size: 54, color: Colors.white),
        ),
        const SizedBox(height: 14),

        // 🔥 TÊN NGƯỜI THUÊ – NỔI BẬT
        Text(
          _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'Người dùng',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: ProfileScreen.themeColor,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          widget.appUser.email,
          style: const TextStyle(
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ================= INFO CARD =================
  Widget _infoCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _editableRow(Icons.badge, 'Tên', _nameCtrl),
            _infoRow(Icons.email, 'Email', widget.appUser.email),
            _editableRow(Icons.phone, 'Số điện thoại', _phoneCtrl),
            _infoRow(Icons.security, 'Vai trò', widget.appUser.role),
            _infoRow(
              Icons.calendar_today,
              'Ngày tạo',
              _formatDate(widget.createdAt),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SAVE =================
  Widget _saveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: _saving
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.save),
        label: const Text(
          'Lưu thay đổi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ProfileScreen.themeColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: _saving ? null : _saveProfile,
      ),
    );
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.isEmpty) {
      _toast('Tên không được để trống');
      return;
    }

    setState(() => _saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.firebaseUser.uid)
          .update({
        'name': name,
        'phone': phone,
      });

      _toast('Cập nhật thành công');
      setState(() => _editing = false);
    } catch (e) {
      _toast('Lỗi khi lưu thông tin');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ================= LOGOUT =================
  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text(
          'Đăng xuất',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ProfileScreen.themeColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: widget.onLogout,
      ),
    );
  }

  // ================= HELPERS =================
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: ProfileScreen.themeColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editableRow(
      IconData icon,
      String label,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: ProfileScreen.themeColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: _editing
                ? TextField(
              controller: controller,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                isDense: true,
                border: UnderlineInputBorder(),
              ),
            )
                : Text(
              controller.text.isEmpty
                  ? 'Chưa cập nhật'
                  : controller.text,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
