import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/services/auth_service.dart';
import '../../../data/services/user_service.dart';
import '../../../data/models/user_model.dart';

import '../register/register_screen.dart';

// ✅ ĐIỀU HƯỚNG ĐÚNG
import '../../tenant/tenant_main.dart';
import '../../landlord/dashboard/landlord_main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();

  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  bool _loading = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 260,
              ),

              const SizedBox(height: 16),

              const Text(
                'ĐĂNG NHẬP',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              _input(
                'Email',
                controller: emailCtrl,
              ),

              const SizedBox(height: 16),

              _input(
                'Mật khẩu',
                controller: passwordCtrl,
                isPassword: true,
              ),

              const SizedBox(height: 24),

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
                  onPressed: _loading ? null : _handleLogin,
                  child: _loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                      : const Text('ĐĂNG NHẬP'),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Chưa có tài khoản? '),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'ĐĂNG KÝ ngay',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ================= LOGIN LOGIC =================
  Future<void> _handleLogin() async {
    setState(() => _loading = true);

    try {
      final firebaseUser = await _authService.login(
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );

      if (firebaseUser == null) {
        _showError('Đăng nhập thất bại');
        return;
      }

      final AppUser? user =
      await _userService.getUser(firebaseUser.uid);

      if (!mounted) return;

      if (user == null) {
        _showError('Không tìm thấy thông tin người dùng');
        return;
      }

      // ✅ ĐIỀU HƯỚNG THEO ROLE (QUAN TRỌNG)
      if (user.role == 'tenant') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const TenantMainScreen(),
          ),
        );
      } else if (user.role == 'landlord') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LandlordMainScreen(),
          ),
        );
      } else {
        _showError('Role không hợp lệ');
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Đăng nhập thất bại';
      if (e.code == 'user-not-found') msg = 'Email không tồn tại';
      if (e.code == 'wrong-password') msg = 'Sai mật khẩu';
      _showError(msg);
    } catch (e) {
      _showError('Có lỗi xảy ra');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ================= UI HELPERS =================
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }
}
