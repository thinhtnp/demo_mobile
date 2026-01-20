import 'package:flutter/material.dart';

import '../../../data/models/room_model.dart';
import '../../../data/services/favorite_service.dart';
import '../../../data/services/room_service.dart';
import '../room_detail/room_detail_screen.dart';
import 'widgets/favorite_room_card.dart';

class FavoriteScreen extends StatelessWidget {
  // ❌ BỎ const
  FavoriteScreen({super.key});

  final FavoriteService _favoriteService = FavoriteService();
  final RoomService _roomService = RoomService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phòng yêu thích'),
        backgroundColor: Colors.orange,
      ),
      body: StreamBuilder<List<String>>(
        stream: _favoriteService.getFavoriteRoomIds(),
        builder: (context, snapshot) {
          // ===== LOADING =====
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final roomIds = snapshot.data ?? [];

          // ===== EMPTY =====
          if (roomIds.isEmpty) {
            return const Center(
              child: Text('Chưa có phòng yêu thích'),
            );
          }

          return StreamBuilder<List<Room>>(
            stream: _roomService.getRoomsByIds(roomIds),
            builder: (context, roomSnapshot) {
              if (roomSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!roomSnapshot.hasData ||
                  roomSnapshot.data!.isEmpty) {
                return const Center(
                  child: Text('Không tìm thấy phòng'),
                );
              }

              final rooms = roomSnapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: rooms.length,
                itemBuilder: (context, index) {
                  final room = rooms[index];
                  return FavouriteRoomCard(
                    room: room,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              RoomDetailScreen(room: room),
                        ),
                      );
                    },
                    onRemoveFavorite: () {
                      _favoriteService.removeFavorite(room.id);
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
