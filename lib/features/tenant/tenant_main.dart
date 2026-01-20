import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home/home_screen.dart';
import 'search/search_screen.dart';
import 'favorite/favorite_screen.dart';
import 'profile/profile_screen.dart';
import 'notification/notification_screen.dart';

import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';
import '../auth/login/login_screen.dart';

class TenantMainScreen extends StatefulWidget {
  const TenantMainScreen({super.key});

  @override
  State<TenantMainScreen> createState() => _TenantMainScreenState();
}

class _TenantMainScreenState extends State<TenantMainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  final UserService _userService = UserService();
  AppUser? _appUser;

  @override
  void initState() {
    super.initState();
    _loadUser();

    _screens = [
      const HomeScreen(),   // 0
      const SearchScreen(), // 1
      FavoriteScreen(),     // 2 (non-const)
    ];
  }

  Future<void> _loadUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;

    final user = await _userService.getUser(firebaseUser.uid);
    if (!mounted) return;

    setState(() => _appUser = user);
  }

  void _setIndex(int index) {
    if (!mounted) return;

    // PROFILE → mở riêng
    if (index == 3) {
      _openProfile();
      return;
    }

    setState(() => _currentIndex = index);
  }

  void _openProfile() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null || _appUser == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          firebaseUser: firebaseUser,
          appUser: _appUser!,
          createdAt: _appUser!.createdAt.toDate(),
          onLogout: _logout,
        ),
      ),
    );
  }

  // ✅ LOGOUT CHUẨN
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),

      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _setIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Tìm phòng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Yêu thích',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }

  // ================= DRAWER =================
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.orange),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.home, size: 40, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'TÌM TRỌ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Người thuê',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          _drawerItem(
            icon: Icons.home,
            title: 'Trang chủ',
            onTap: () {
              _setIndex(0);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            icon: Icons.search,
            title: 'Tìm phòng',
            onTap: () {
              _setIndex(1);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            icon: Icons.favorite,
            title: 'Phòng yêu thích',
            onTap: () {
              _setIndex(2);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            icon: Icons.notifications,
            title: 'Thông báo',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
          ),
          const Divider(),
          _drawerItem(
            icon: Icons.person,
            title: 'Tài khoản',
            onTap: () {
              Navigator.pop(context);
              _openProfile();
            },
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }
}
