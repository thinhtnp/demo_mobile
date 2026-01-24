import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/services/auth_service.dart';
import '../../../data/services/user_service.dart';
import '../../../data/models/user_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final usernameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  String selectedRole = 'tenant';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),

              // ================= LOGO =================
              Image.asset(
                'assets/images/logo.png',
                height: 180,
              ),

              const SizedBox(height: 24),

              const Text(
                'ĐĂNG KÝ TÀI KHOẢN',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 32),

              _input('Username', controller: usernameCtrl),
              const SizedBox(height: 14),
              _input('Email', controller: emailCtrl),
              const SizedBox(height: 14),
              _input('Password',
                  controller: passwordCtrl, isPassword: true),
              const SizedBox(height: 14),
              _input('Confirm password',
                  controller: confirmPasswordCtrl, isPassword: true),

              const SizedBox(height: 20),

              // ================= ROLE SELECT =================
              _roleSelector(),

              const SizedBox(height: 24),

              // ================= REGISTER BUTTON =================
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _handleRegister,
                child: const Text(
                  'ĐĂNG KÝ TÀI KHOẢN',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 20),

              // ================= LOGIN =================
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Đã có tài khoản? '),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'ĐĂNG NHẬP ngay',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= ROLE SELECTOR =================
  Widget _roleSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          _roleItem(
            title: 'Người thuê',
            value: 'tenant',
            icon: Icons.person_outline,
          ),
          const Divider(height: 1),
          _roleItem(
            title: 'Chủ nhà',
            value: 'landlord',
            icon: Icons.home_work_outlined,
          ),
        ],
      ),
    );
  }

  Widget _roleItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    final bool selected = selectedRole == value;

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => setState(() => selectedRole = value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.orange : Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.black : Colors.grey,
                ),
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: selectedRole,
              onChanged: (v) => setState(() => selectedRole = v!),
              activeColor: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  // ================= REGISTER LOGIC =================
  void _handleRegister() async {
    if (passwordCtrl.text != confirmPasswordCtrl.text) {
      _showError('Mật khẩu không khớp');
      return;
    }

    try {
      final firebaseUser = await _authService.register(
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );

      if (firebaseUser == null) return;

      final user = AppUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email!,
        name: usernameCtrl.text.trim(),
        phone: '',
        role: selectedRole,
        createdAt: Timestamp.now(),
      );

      await _userService.createUser(user);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng ký thành công 🎉'),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      _showError('Đăng ký thất bại');
    }
  }

  // ================= INPUT =================
  Widget _input(
      String hint, {
        bool isPassword = false,
        TextEditingController? controller,
      }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}
