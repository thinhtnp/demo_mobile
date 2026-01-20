import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/models/room_model.dart';
import '../room_detail/room_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // ================= FILTER STATE =================
  String selectedCity = 'Tất cả';
  String selectedType = 'Tất cả';
  String district = '';

  int? minPrice;
  int? maxPrice;

  final Set<String> selectedAmenities = {};

  bool _submitted = false;

  // ================= DATA =================
  final List<String> cities = [
    'Tất cả',
    'Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
  ];

  final List<String> types = [
    'Tất cả',
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
  ];

  final List<Map<String, dynamic>> priceRanges = [
    {'label': '<= 2 triệu', 'min': null, 'max': 2000000},
    {'label': '2–3 triệu', 'min': 2000000, 'max': 3000000},
    {'label': '3–4 triệu', 'min': 3000000, 'max': 4000000},
    {'label': '4–5 triệu', 'min': 4000000, 'max': 5000000},
    {'label': '5–6 triệu', 'min': 5000000, 'max': 6000000},
    {'label': '6–7 triệu', 'min': 6000000, 'max': 7000000},
    {'label': '7–8 triệu', 'min': 7000000, 'max': 8000000},
    {'label': '8–9 triệu', 'min': 8000000, 'max': 9000000},
    {'label': '> 9 triệu', 'min': 9000000, 'max': null},
  ];

  final List<String> amenities = [
    'Máy lạnh',
    'Tủ lạnh',
    'Có gác',
    'Không có gác',
    'Ban công',
    'Thú cưng',
    'Giờ tự do',
    'Cửa sổ',
    'Máy giặt',
  ];

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(child: _body()),
            _searchButton(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.yellow,
      child: const Center(
        child: Text(
          'TÌM CHỌN LỌC',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ================= BODY =================
  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _dropdown(
            label: 'Tỉnh/Thành phố',
            value: selectedCity,
            items: cities,
            onChanged: (v) => setState(() => selectedCity = v),
          ),

          const SizedBox(height: 12),

          _textInput(
            label: 'Quận/Huyện',
            hint: 'Nhập quận/huyện...',
            onChanged: (v) => district = v.trim().toLowerCase(),
          ),

          const SizedBox(height: 12),

          _dropdown(
            label: 'Loại phòng',
            value: selectedType,
            items: types,
            onChanged: (v) => setState(() => selectedType = v),
          ),

          const SizedBox(height: 20),
          const Text('GIÁ PHÒNG', style: _sectionStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: priceRanges.map((p) {
              final selected =
                  minPrice == p['min'] && maxPrice == p['max'];
              return ChoiceChip(
                label: Text(p['label']),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    minPrice = p['min'];
                    maxPrice = p['max'];
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Text('TIỆN ÍCH KHÁC', style: _sectionStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: amenities.map((a) {
              final selected = selectedAmenities.contains(a);
              return FilterChip(
                label: Text(a),
                selected: selected,
                onSelected: (v) {
                  setState(() {
                    v
                        ? selectedAmenities.add(a)
                        : selectedAmenities.remove(a);
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          if (_submitted) _result(),
        ],
      ),
    );
  }

  // ================= RESULT =================
  Widget _result() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rooms')
          .where('status', isEqualTo: 'available')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final rooms = snapshot.data!.docs
            .map((doc) => Room.fromFirestore(doc))
            .where((room) {
          if (selectedCity != 'Tất cả' &&
              room.city != selectedCity) return false;

          if (selectedType != 'Tất cả' &&
              room.type != selectedType) return false;

          if (district.isNotEmpty &&
              !room.district.toLowerCase().contains(district))
            return false;

          if (minPrice != null && room.price < minPrice!) return false;
          if (maxPrice != null && room.price > maxPrice!) return false;

          if (selectedAmenities.isNotEmpty &&
              !room.amenities
                  .toSet()
                  .containsAll(selectedAmenities)) return false;

          return true;
        })
            .toList();

        if (rooms.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Không tìm thấy phòng phù hợp')),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          itemBuilder: (context, i) => _roomItem(rooms[i]),
        );
      },
    );
  }

  // ================= ROOM ITEM =================
  Widget _roomItem(Room room) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: room.coverImage.isNotEmpty
            ? Image.network(room.coverImage, width: 60, fit: BoxFit.cover)
            : const Icon(Icons.home),
        title: Text(room.title),
        subtitle: Text('${room.price}đ • ${room.area}m²'),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RoomDetailScreen(room: room),
            ),
          );
        },
      ),
    );
  }

  // ================= SEARCH BUTTON =================
  Widget _searchButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.yellow,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          onPressed: () {
            setState(() => _submitted = true);
          },
          child: const Text('TÌM PHÒNG'),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem(value: e, child: Text(e)),
      )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  Widget _textInput({
    required String label,
    required String hint,
    required Function(String) onChanged,
  }) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: onChanged,
    );
  }

  static const _sectionStyle =
  TextStyle(fontWeight: FontWeight.bold);
}
