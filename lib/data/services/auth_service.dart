import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= EMAIL REGISTER =================
  Future<User?> register(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  // ================= EMAIL LOGIN =================
  Future<User?> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  // ================= GOOGLE LOGIN (FIX WEB + MOBILE) =================
  Future<User?> loginWithGoogle() async {
    if (kIsWeb) {
      // ===== WEB =====
      final GoogleAuthProvider provider = GoogleAuthProvider();

      // 👉 BẮT BUỘC HIỆN CHỌN TÀI KHOẢN
      provider.setCustomParameters({
        'prompt': 'select_account',
      });

      final UserCredential result =
      await _auth.signInWithPopup(provider);

      return result.user;
    } else {
      // ===== ANDROID / IOS =====
      final GoogleSignIn googleSignIn = GoogleSignIn();

      // 👉 QUAN TRỌNG: LOGOUT GOOGLE TRƯỚC
      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser =
      await googleSignIn.signIn();

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final AuthCredential credential =
      GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential result =
      await _auth.signInWithCredential(credential);

      return result.user;
    }
  }

  // ================= CURRENT USER =================
  User? get currentUser => _auth.currentUser;

  // ================= LOGOUT =================
  Future<void> logout() async {
    try {
      if (!kIsWeb) {
        await GoogleSignIn().signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }
}
