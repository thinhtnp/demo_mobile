import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final CollectionReference _users =
  FirebaseFirestore.instance.collection('users');

  // ================= CREATE USER =================
  Future<void> createUser(AppUser user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  // ================= GET USER =================
  Future<AppUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;

    return AppUser.fromMap(uid, doc.data() as Map<String, dynamic>);
  }

  // ================= CHECK USER EXISTS (THÊM) =================
  Future<bool> userExists(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.exists;
  }

  // ================= CREATE USER FROM GOOGLE (THÊM) =================
  Future<void> createUserFromGoogle({
    required String uid,
    required String email,
    required String name,
  }) async {
    await _users.doc(uid).set({
      'uid': uid,
      'email': email,
      'name': name,
      'phone': '',
      'role': '', // ❗ chưa chọn role
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= UPDATE ROLE =================
  Future<void> updateRole(String uid, String role) async {
    await _users.doc(uid).update({'role': role});
  }

  // ================= UPDATE PROFILE =================
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }

  // ================= GET USER CREATED AT =================
  Future<DateTime?> getCreatedAt(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data() as Map<String, dynamic>;
    final ts = data['createdAt'];

    if (ts is Timestamp) {
      return ts.toDate();
    }
    return null;
  }
}
