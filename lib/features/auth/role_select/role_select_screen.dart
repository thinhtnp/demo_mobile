import 'package:flutter/material.dart';

import '../../../data/models/user_model.dart';
import '../../../data/services/user_service.dart';

// Điều hướng
import '../../tenant/tenant_main.dart';
import '../../landlord/dashboard/landlord_main_screen.dart';

class RoleSelectScreen extends StatefulWidget {
  final AppUser user;

  const RoleSelectScreen({
    super.key,
    required this.user,
  });

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  final UserService _userService = UserService();

  String? _selectedRole;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Chọn vai trò'),
        centerTitle: true,
        automaticallyImplyLeading: false, // ❌ không cho back
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            const Text(
              'Bạn muốn sử dụng ứng dụng với vai trò nào?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 32),

            _roleCard(
              role: 'tenant',
              title: 'Người thuê',
              subtitle: 'Tìm & liên hệ phòng trọ',
              icon: Icons.person,
            ),

            const SizedBox(height: 16),

            _roleCard(
              role: 'landlord',
              title: 'Chủ trọ',
              subtitle: 'Đăng & quản lý phòng',
              icon: Icons.home_work,
            ),

            const Spacer(),

            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed:
                    _selectedRole == null || _saving ? null : _confirmRole,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'XÁC NHẬN',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ROLE CARD =================
  Widget _roleCard({
    required String role,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _selectedRole == role;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() => _selectedRole = role);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.orange : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          color: selected ? Colors.orange.shade50 : Colors.white,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor:
                  selected ? Colors.orange : Colors.grey.shade200,
              child: Icon(
                icon,
                color: selected ? Colors.white : Colors.grey,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                color: Colors.orange,
              ),
          ],
        ),
      ),
    );
  }

  // ================= SAVE ROLE =================
  Future<void> _confirmRole() async {
    if (_selectedRole == null) return;

    setState(() => _saving = true);

    try {
      await _userService.updateRole(
        widget.user.uid,
        _selectedRole!,
      );

      if (!mounted) return;

      if (_selectedRole == 'tenant') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const TenantMainScreen(),
          ),
          (_) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LandlordMainScreen(),
          ),
          (_) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi khi lưu vai trò'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
