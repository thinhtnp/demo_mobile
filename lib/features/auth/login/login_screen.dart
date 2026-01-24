import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/services/auth_service.dart';
import '../../../data/services/user_service.dart';
import '../../../data/models/user_model.dart';

import '../register/register_screen.dart';
import '../role_select/role_select_screen.dart';

import '../../tenant/tenant_main.dart';
import '../../landlord/dashboard/landlord_main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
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
                  'ĐĂNG NHẬP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 32),

                _input('Email', controller: emailCtrl),
                const SizedBox(height: 16),
                _input(
                  'Mật khẩu',
                  controller: passwordCtrl,
                  isPassword: true,
                ),

                const SizedBox(height: 24),

                // ================= LOGIN EMAIL =================
                ElevatedButton(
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
                      : const Text(
                    'ĐĂNG NHẬP',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 20),

                // ================= DIVIDER =================
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('HOẶC'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 20),

                // ================= GOOGLE LOGIN (LOGO CHUẨN) =================
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _loading ? null : _handleGoogleLogin,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _googleLogo(),
                      const SizedBox(width: 10),
                      const Text(
                        'Đăng nhập bằng Google',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ================= REGISTER =================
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= GOOGLE LOGO (NO ASSET) =================
  Widget _googleLogo() {
    return Row(
      children: const [
        Text('G',
            style: TextStyle(
                color: Color(0xFF4285F4),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text('o',
            style: TextStyle(
                color: Color(0xFFDB4437),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text('o',
            style: TextStyle(
                color: Color(0xFFF4B400),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text('g',
            style: TextStyle(
                color: Color(0xFF4285F4),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text('l',
            style: TextStyle(
                color: Color(0xFF0F9D58),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text('e',
            style: TextStyle(
                color: Color(0xFFDB4437),
                fontSize: 22,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ================= EMAIL LOGIN =================
  Future<void> _handleLogin() async {
    setState(() => _loading = true);

    try {
      final firebaseUser = await _authService.login(
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );
      if (firebaseUser == null) return;

      await _handleAfterLogin(firebaseUser);
    } on FirebaseAuthException catch (e) {
      String msg = 'Đăng nhập thất bại';
      if (e.code == 'user-not-found') msg = 'Email không tồn tại';
      if (e.code == 'wrong-password') msg = 'Sai mật khẩu';
      _showError(msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ================= GOOGLE LOGIN =================
  Future<void> _handleGoogleLogin() async {
    setState(() => _loading = true);

    try {
      final firebaseUser = await _authService.loginWithGoogle();
      if (firebaseUser == null) return;

      final exists =
      await _userService.userExists(firebaseUser.uid);

      if (!exists) {
        await _userService.createUserFromGoogle(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? '',
        );
      }

      await _handleAfterLogin(firebaseUser);
    } catch (_) {
      _showError('Đăng nhập Google thất bại');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ================= AFTER LOGIN =================
  Future<void> _handleAfterLogin(User firebaseUser) async {
    final AppUser? user =
    await _userService.getUser(firebaseUser.uid);

    if (!mounted || user == null) return;

    if (user.role.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RoleSelectScreen(user: user),
        ),
      );
      return;
    }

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
