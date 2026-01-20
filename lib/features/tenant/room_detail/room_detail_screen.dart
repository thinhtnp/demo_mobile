import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/room_model.dart';
import '../../../data/services/chat_service.dart';
import '../../../data/services/favorite_service.dart';
import '../../shared/chat/chat_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final Room room;

  const RoomDetailScreen({super.key, required this.room});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final PageController _pageCtrl = PageController();
  final ChatService _chatService = ChatService();
  final FavoriteService _favoriteService = FavoriteService();

  bool isFavorite = false;
  bool showOwnerDetail = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkFavorite() async {
    final result =
    await _favoriteService.isFavorite(widget.room.id);
    if (mounted) setState(() => isFavorite = result);
  }

  @override
  Widget build(BuildContext context) {
    final images = {
      if (widget.room.coverImage.isNotEmpty)
        widget.room.coverImage,
      ...widget.room.images,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHI TIẾT PHÒNG TRỌ'),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _imageSlider(images),
                _roomInfo(),
                _amenities(),
                _ownerInfo(),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _bottomActions(),
        ],
      ),
    );
  }

  // ================= IMAGE SLIDER =================
  Widget _imageSlider(List<String> images) {
    if (images.isEmpty) {
      return Container(
        height: 260,
        color: Colors.grey[300],
        child: const Center(child: Icon(Icons.image, size: 60)),
      );
    }

    return Stack(
      children: [
        SizedBox(
          height: 260,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: images.length,
            itemBuilder: (_, i) => Image.network(
              images[i],
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: Colors.grey[300]),
            ),
          ),
        ),
        _arrow(left: true),
        _arrow(left: false),
      ],
    );
  }

  Widget _arrow({required bool left}) {
    return Positioned(
      left: left ? 8 : null,
      right: left ? null : 8,
      top: 110,
      child: CircleAvatar(
        backgroundColor: Colors.black45,
        child: IconButton(
          icon: Icon(
            left ? Icons.chevron_left : Icons.chevron_right,
            color: Colors.white,
          ),
          onPressed: () {
            if (!_pageCtrl.hasClients) return;

            if (left) {
              _pageCtrl.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              );
            } else {
              _pageCtrl.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              );
            }
          },
        ),
      ),
    );
  }

  // ================= ROOM INFO =================
  Widget _roomInfo() {
    final r = widget.room;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Giá: ${r.price}đ / tháng',
            style: const TextStyle(
              color: Colors.red,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          _info(Icons.location_on, r.address),
          _info(Icons.square_foot, '${r.area} m²'),
          _info(Icons.home, r.type),
          const SizedBox(height: 12),
          const Text(
            'MÔ TẢ PHÒNG',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(r.description.isEmpty ? 'Chưa có mô tả' : r.description),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  // ================= AMENITIES =================
  Widget _amenities() {
    if (widget.room.amenities.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TIỆN ÍCH',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.room.amenities
                .map(
                  (a) => Chip(
                label: Text(a),
                backgroundColor: Colors.grey[200],
              ),
            )
                .toList(),
          ),
        ],
      ),
    );
  }

  // ================= OWNER =================
  Widget _ownerInfo() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(widget.room.ownerId)
          .get(),
      builder: (_, snap) {
        if (!snap.hasData) return const SizedBox();

        final d = snap.data!.data() as Map<String, dynamic>;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(d['name'] ?? 'Chủ trọ'),
                subtitle: Text(d['phone'] ?? ''),
                trailing: IconButton(
                  icon: Icon(
                    showOwnerDetail
                        ? Icons.expand_less
                        : Icons.expand_more,
                  ),
                  onPressed: () =>
                      setState(() => showOwnerDetail = !showOwnerDetail),
                ),
              ),
              if (showOwnerDetail)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Email: ${d['email'] ?? ''}'),
                    const SizedBox(height: 6),
                    const Text('Vai trò: Chủ trọ'),
                  ],
                )
            ],
          ),
        );
      },
    );
  }

  // ================= BOTTOM ACTION =================
  Widget _bottomActions() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.yellow,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.phone),
                label: const Text('GỌI NGAY'),
                onPressed: _callOwner,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text('NHẮN TIN'),
                onPressed: _chatWithOwner,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ACTION =================
  Future<void> _callOwner() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.room.ownerId)
        .get();

    final phone = snap.data()?['phone'];
    if (phone == null || phone.toString().isEmpty) return;

    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _chatWithOwner() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final id = await _chatService.getOrCreateConversation(
      roomId: widget.room.id,
      tenantId: user.uid,
      landlordId: widget.room.ownerId,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          conversationId: id,
          otherUserId: widget.room.ownerId,
        ),
      ),
    );
  }

  // ================= FAVORITE =================
  Future<void> _toggleFavorite() async {
    final result =
    await _favoriteService.toggle(widget.room.id);
    if (mounted) setState(() => isFavorite = result);
  }
}
