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

  // ================= GOOGLE LOGIN (THÊM) =================
  Future<User?> loginWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();

    // Người dùng chọn tài khoản Google
    final GoogleSignInAccount? googleUser =
    await googleSignIn.signIn();

    // Người dùng bấm hủy
    if (googleUser == null) return null;

    // Lấy token
    final GoogleSignInAuthentication googleAuth =
    await googleUser.authentication;

    // Tạo credential cho Firebase
    final AuthCredential credential =
    GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Đăng nhập Firebase
    final UserCredential result =
    await _auth.signInWithCredential(credential);

    return result.user;
  }

  // ================= CURRENT USER =================
  User? get currentUser => _auth.currentUser;

  // ================= LOGOUT =================
  Future<void> logout() async {
    try {
      await GoogleSignIn().signOut(); // nếu login bằng Google
    } catch (_) {}
    await _auth.signOut();
  }
}
