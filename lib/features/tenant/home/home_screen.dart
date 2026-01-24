import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/models/room_model.dart';
import '../room_detail/room_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ================= SEARCH STATE =================
  String keyword = '';
  String selectedType = 'Tất cả';

  // ================= BANNER =================
  final PageController _bannerCtrl = PageController();

  final List<String> banners = [
    'assets/images/banner1.jpg',
    'assets/images/banner2.jpg',
    'assets/images/banner3.jpg',
    'assets/images/banner4.jpg',
    'assets/images/banner5.jpg',
  ];

  final List<String> roomTypes = [
    'Tất cả',
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), _autoSlide);
  }

  void _autoSlide() {
    if (!mounted) return;

    final currentPage =
    _bannerCtrl.hasClients ? _bannerCtrl.page ?? 0 : 0;
    final nextPage = (currentPage.round() + 1) % banners.length;

    _bannerCtrl.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );

    Future.delayed(const Duration(seconds: 3), _autoSlide);
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'TÌM TRỌ',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          _buildBannerSlider(),
          const SizedBox(height: 8),
          _buildSearchBar(),
          _buildTypeFilter(), // ✅ THÊM Ở ĐÂY
          Expanded(child: _buildRoomList()),
        ],
      ),
    );
  }

  // ================= BANNER SLIDER =================
  Widget _buildBannerSlider() {
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: _bannerCtrl,
        itemCount: banners.length,
        itemBuilder: (_, i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                banners[i],
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= SEARCH BAR =================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm theo địa chỉ, đường, phường, quận...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            keyword = value.trim().toLowerCase();
          });
        },
      ),
    );
  }

  // ================= TYPE FILTER =================
  Widget _buildTypeFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: roomTypes.map((type) {
            final selected = selectedType == type;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(type),
                selected: selected,
                onSelected: (_) {
                  setState(() => selectedType = type);
                },
                selectedColor: Colors.orange.shade200,
                backgroundColor: Colors.grey.shade100,
                labelStyle: TextStyle(
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ================= ROOM LIST =================
  Widget _buildRoomList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rooms')
          .where('status', isEqualTo: 'available')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Chưa có phòng'));
        }

        final rooms = snapshot.data!.docs
            .map((doc) => Room.fromFirestore(doc))
            .where((room) {
          // ===== FILTER KEYWORD =====
          if (keyword.isNotEmpty) {
            final text = '''
${room.title}
${room.address}
${_fullAddress(room)}
'''
                .toLowerCase();

            if (!text.contains(keyword)) return false;
          }

          // ===== FILTER TYPE =====
          if (selectedType != 'Tất cả' &&
              room.type != selectedType) {
            return false;
          }

          return true;
        }).toList();

        rooms.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (rooms.isEmpty) {
          return const Center(child: Text('Không có phòng phù hợp'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: rooms.length,
          itemBuilder: (_, i) => _roomCard(rooms[i]),
        );
      },
    );
  }

  // ================= ROOM CARD =================
  Widget _roomCard(Room room) {
    final detailAddress =
    room.address.isNotEmpty ? room.address : 'Chưa có địa chỉ';
    final adminAddress = _fullAddress(room);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomDetailScreen(room: room),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 18),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
              child: room.coverImage.isNotEmpty
                  ? Image.network(
                room.coverImage,
                width: 140,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _imageFallback(140),
              )
                  : _imageFallback(140),
            ),
            Expanded(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${room.price} đ / tháng',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.square_foot,
                            size: 15, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${room.area} m²',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.home,
                            size: 15, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            detailAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 15, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            adminAddress,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ADDRESS BUILDER =================
  String _fullAddress(Room room) {
    final ward = room.ward?['name'];
    final district = room.districtData?['name'] ?? room.district;
    final province = room.province?['name'] ?? room.city;

    return [
      if (ward != null && ward.isNotEmpty) ward,
      if (district.isNotEmpty) district,
      if (province.isNotEmpty) province,
    ].join(', ');
  }

  Widget _imageFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: Colors.grey[300],
      child: const Icon(Icons.image, size: 40),
    );
  }
}
