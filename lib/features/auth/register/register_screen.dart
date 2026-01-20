import 'package:flutter/material.dart';

import '../../../data/services/auth_service.dart';
import '../../../data/services/user_service.dart';
import '../../../data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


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

  String selectedRole = 'tenant'; // 👈 chọn role khi đăng ký

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true, // 👈 QUAN TRỌNG
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, // 👈 chừa chỗ cho bàn phím
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Image.asset('assets/images/logo.png', height: 300),
                const SizedBox(height: 16),

                const Text(
                  'ĐĂNG KÝ TÀI KHOẢN',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 24),

                _input('Username', controller: usernameCtrl),
                const SizedBox(height: 12),
                _input('Email', controller: emailCtrl),
                const SizedBox(height: 12),
                _input('Password',
                    controller: passwordCtrl, isPassword: true),
                const SizedBox(height: 12),
                _input('Confirm password',
                    controller: confirmPasswordCtrl, isPassword: true),

                const SizedBox(height: 16),

                // ===== CHỌN ROLE =====
                RadioListTile(
                  title: const Text('Người thuê'),
                  value: 'tenant',
                  groupValue: selectedRole,
                  onChanged: (value) {
                    setState(() => selectedRole = value!);
                  },
                ),
                RadioListTile(
                  title: const Text('Chủ nhà'),
                  value: 'landlord',
                  groupValue: selectedRole,
                  onChanged: (value) {
                    setState(() => selectedRole = value!);
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _handleRegister,
                    child: const Text('ĐĂNG KÝ TÀI KHOẢN'),
                  ),
                ),

                const SizedBox(height: 16),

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
        role: selectedRole, // 👈 lưu role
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

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }
}
