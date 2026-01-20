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
  // ================= FILTER STATE =================
  String selectedCity = 'Tất cả';
  String selectedType = 'Tất cả';
  String keyword = '';

  // nhập city khi chọn "Khác..."
  final TextEditingController _customCityCtrl =
  TextEditingController();

  // ✅ SẴN CHO FILTER NÂNG CAO
  int? minPrice;
  int? maxPrice;
  int? minArea;
  int? maxArea;

  // ================= DATA =================
  final List<String> cities = [
    'Tất cả',
    'Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Khác...',
  ];

  final List<String> types = [
    'Tất cả',
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
  ];

  @override
  void dispose() {
    _customCityCtrl.dispose();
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
          _buildHeader(),
          _buildSearchBar(),
          _buildFilter(),
          Expanded(child: _buildRoomList()),
        ],
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'TÌM TRỌ LIỀN TAY',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Giá tốt – phòng thật – thông tin rõ ràng',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ================= SEARCH BAR =================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm theo địa chỉ, quận, tiêu đề...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() => keyword = value.trim().toLowerCase());
        },
      ),
    );
  }

  // ================= FILTER =================
  Widget _buildFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          // ===== CITY =====
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCity,
                isExpanded: true,
                items: cities
                    .map(
                      (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => selectedCity = value);
                },
              ),
            ),
          ),

          // ===== CUSTOM CITY =====
          if (selectedCity == 'Khác...')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                controller: _customCityCtrl,
                decoration: InputDecoration(
                  hintText: 'Nhập tên thành phố',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

          const SizedBox(height: 8),

          // ===== TYPE =====
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: types.map((type) {
                final selected = selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: selected,
                    selectedColor: Colors.orange.shade200,
                    onSelected: (_) {
                      setState(() => selectedType = type);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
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
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Chưa có phòng'));
        }

        final rooms = snapshot.data!.docs
            .map((doc) => Room.fromFirestore(doc))
            .where((room) {
          // ===== CITY =====
          if (selectedCity != 'Tất cả') {
            final cityFilter = selectedCity == 'Khác...'
                ? _customCityCtrl.text.trim().toLowerCase()
                : selectedCity.toLowerCase();

            if (cityFilter.isNotEmpty &&
                room.city.toLowerCase() != cityFilter) {
              return false;
            }
          }

          // ===== TYPE =====
          if (selectedType != 'Tất cả' &&
              room.type != selectedType) {
            return false;
          }

          // ===== KEYWORD =====
          if (keyword.isNotEmpty) {
            final text =
            '${room.title} ${room.address} ${room.district}'
                .toLowerCase();
            if (!text.contains(keyword)) return false;
          }

          // ===== ADVANCED FILTER =====
          if (minPrice != null && room.price < minPrice!)
            return false;
          if (maxPrice != null && room.price > maxPrice!)
            return false;
          if (minArea != null && room.area < minArea!)
            return false;
          if (maxArea != null && room.area > maxArea!)
            return false;

          return true;
        }).toList();

        rooms.sort(
                (a, b) => b.createdAt.compareTo(a.createdAt));

        if (rooms.isEmpty) {
          return const Center(
              child: Text('Không có phòng phù hợp'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: rooms.length,
          itemBuilder: (_, i) {
            final room = rooms[i];
            return _roomCard(room);
          },
        );
      },
    );
  }

  // ================= ROOM CARD =================
  Widget _roomCard(Room room) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomDetailScreen(room: room),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: room.coverImage.isNotEmpty
                  ? Image.network(
                room.coverImage,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _imageFallback(),
              )
                  : _imageFallback(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Giá: ${room.price}đ',
                      style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('Diện tích: ${room.area} m²'),
                    const SizedBox(height: 4),
                    Text(
                      room.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                      const TextStyle(fontSize: 12),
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

  Widget _imageFallback() {
    return Container(
      width: 120,
      height: 120,
      color: Colors.grey[300],
      child: const Icon(Icons.image, size: 40),
    );
  }
}
