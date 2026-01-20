import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ======================================================
  // ADD FAVORITE
  // ======================================================
  Future<void> addFavorite(String roomId) async {
    if (_uid == null) return;

    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(roomId)
        .set({
      'roomId': roomId,
      'createdAt': Timestamp.now(),
    });
  }

  // ======================================================
  // REMOVE FAVORITE
  // ======================================================
  Future<void> removeFavorite(String roomId) async {
    if (_uid == null) return;

    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(roomId)
        .delete();
  }

  // ======================================================
  // TOGGLE FAVORITE (⭐ QUAN TRỌNG – FIX LỖI)
  // ======================================================
  Future<bool> toggle(String roomId) async {
    if (_uid == null) return false;

    final ref = _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(roomId);

    final doc = await ref.get();

    if (doc.exists) {
      await ref.delete();
      return false; // đã bỏ yêu thích
    } else {
      await ref.set({
        'roomId': roomId,
        'createdAt': Timestamp.now(),
      });
      return true; // đã thêm yêu thích
    }
  }

  // ======================================================
  // CHECK FAVORITE (1 ROOM)
  // ======================================================
  Future<bool> isFavorite(String roomId) async {
    if (_uid == null) return false;

    final doc = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(roomId)
        .get();

    return doc.exists;
  }

  // ======================================================
  // STREAM FAVORITE ROOM IDS (REALTIME)
  // ======================================================
  Stream<List<String>> getFavoriteRoomIds() {
    if (_uid == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
          snapshot.docs.map((doc) => doc['roomId'] as String).toList(),
    );
  }
}
