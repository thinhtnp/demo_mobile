import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

class RoomService {
  final CollectionReference _db =
  FirebaseFirestore.instance.collection('rooms');

  // ======================================================
  // ADD ROOM
  // ======================================================
  Future<void> addRoom(Room room) async {
    try {
      final docRef = _db.doc();

      final newRoom = room.copyWith(
        id: docRef.id,
        createdAt: Timestamp.now(),
        status: room.status.isEmpty ? 'available' : room.status,
      );

      await docRef.set(newRoom.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // ======================================================
  // GET ALL ROOMS (TENANT)
  // 👉 KHÔNG orderBy Firestore
  // 👉 SORT Ở CLIENT để tránh crash vì data cũ
  // ======================================================
  Stream<List<Room>> getRooms() {
    return _db
        .where('status', isEqualTo: 'available')
        .snapshots()
        .map((snapshot) {
      final rooms =
      snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();

      // SORT SAFELY (room thiếu createdAt vẫn chạy)
      rooms.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        return bTime.compareTo(aTime);
      });

      return rooms;
    });
  }

  // ======================================================
  // GET ROOMS BY OWNER (LANDLORD)
  // ======================================================
  Stream<List<Room>> getRoomsByOwner(String ownerId) {
    return _db
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final rooms =
      snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();

      rooms.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rooms;
    });
  }

  // ======================================================
  // GET ROOMS BY IDS (FAVORITE)
  // ======================================================
  Stream<List<Room>> getRoomsByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Stream.value([]);
    }

    return _db
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .map((snapshot) {
      final rooms =
      snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();

      rooms.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rooms;
    });
  }

  // ======================================================
  // UPDATE ROOM
  // ======================================================
  Future<void> updateRoom(String roomId, Map<String, dynamic> data) async {
    try {
      await _db.doc(roomId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  // ======================================================
  // UPDATE STATUS
  // ======================================================
  Future<void> updateStatus(String roomId, String status) async {
    try {
      await _db.doc(roomId).update({
        'status': status, // available | unavailable
      });
    } catch (e) {
      rethrow;
    }
  }

  // ======================================================
  // DELETE ROOM
  // ======================================================
  Future<void> deleteRoom(String roomId) async {
    try {
      await _db.doc(roomId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
