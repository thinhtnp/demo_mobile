import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:btl_mobile/features/auth/login/login_screen.dart';

class Onboarding2 extends StatelessWidget {
  const Onboarding2({super.key});

  Future<void> _finishOnboarding(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/onboarding2.png',
                  height: 300,
                ),
                const SizedBox(height: 30),
                const Text(
                  'An toàn & minh bạch\nLựa chọn tin cậy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Mọi thông tin phòng trọ,\n'
                      'người đăng tin và chủ trọ\n'
                      'được kiểm duyệt chặt chẽ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () => _finishOnboarding(context),
                    child: const Text('BẮT ĐẦU'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
