import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/models/room_model.dart';
import '../../../data/models/location_model.dart';
import '../../../data/services/location_service.dart';
import '../room_detail/room_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // ================= LOCATION (API) =================
  final LocationService _locationService = LocationService();

  List<LocationModel> _provinces = [];
  List<LocationModel> _districts = [];
  List<LocationModel> _wards = [];

  LocationModel? selectedProvince;
  LocationModel? selectedDistrict;
  LocationModel? selectedWard;

  // ================= FILTER STATE =================
  String selectedType = 'Tất cả';
  int? minPrice;
  int? maxPrice;
  final Set<String> selectedAmenities = {};

  bool _loadingLocation = false;
  bool _submitted = false;
  Query? _searchQuery;

  // ================= DATA =================
  final List<String> types = [
    'Tất cả',
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
    'Khác',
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

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  void _resetResult() {
    _submitted = false;
  }

  Future<void> _loadProvinces() async {
    setState(() => _loadingLocation = true);
    try {
      _provinces = await _locationService.getProvinces();
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _onProvinceChanged(LocationModel p) async {
    setState(() {
      selectedProvince = p;
      selectedDistrict = null;
      selectedWard = null;
      _districts = [];
      _wards = [];
      _resetResult();
    });

    final d = await _locationService.getDistricts(p.code);
    if (mounted) setState(() => _districts = d);
  }

  Future<void> _onDistrictChanged(LocationModel d) async {
    setState(() {
      selectedDistrict = d;
      selectedWard = null;
      _wards = [];
      _resetResult();
    });

    final w = await _locationService.getWards(d.code);
    if (mounted) setState(() => _wards = w);
  }

  // ================= BUILD QUERY =================
  void _onSearch() {
    Query query = FirebaseFirestore.instance
        .collection('rooms')
        .where('status', isEqualTo: 'available');

    if (selectedProvince != null) {
      query = query.where(
        'province.code',
        isEqualTo: selectedProvince!.code,
      );
    }

    if (selectedDistrict != null) {
      query = query.where(
        'districtData.code',
        isEqualTo: selectedDistrict!.code,
      );
    }

    if (selectedWard != null) {
      query = query.where(
        'ward.code',
        isEqualTo: selectedWard!.code,
      );
    }

    setState(() {
      _searchQuery = query;
      _submitted = true;
    });
  }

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

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.yellow,
      child: const Center(
        child: Text(
          'TÌM CHỌN LỌC',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dropdownLocation(
          label: 'Tỉnh / Thành phố',
          value: selectedProvince,
          items: _provinces,
          onChanged: _onProvinceChanged,
        ),
        const SizedBox(height: 12),
        _dropdownLocation(
          label: 'Quận / Huyện',
          value: selectedDistrict,
          items: _districts,
          onChanged: _onDistrictChanged,
        ),
        const SizedBox(height: 12),
        _dropdownLocation(
          label: 'Xã / Phường',
          value: selectedWard,
          items: _wards,
          onChanged: (v) {
            setState(() {
              selectedWard = v;
              _resetResult();
            });
          },
        ),
        const SizedBox(height: 12),
        _dropdownString(
          label: 'Loại phòng',
          value: selectedType,
          items: types,
          onChanged: (v) {
            setState(() {
              selectedType = v;
              _resetResult();
            });
          },
        ),

        const SizedBox(height: 24),
        const Text('GIÁ PHÒNG', style: _sectionStyle),
        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.8,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: priceRanges.length,
          itemBuilder: (_, i) {
            final p = priceRanges[i];
            final selected =
                minPrice == p['min'] && maxPrice == p['max'];

            return ChoiceChip(
              label: Text(p['label']),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  minPrice = p['min'];
                  maxPrice = p['max'];
                  _resetResult();
                });
              },
              selectedColor: Colors.orange.shade200,
            );
          },
        ),

        const SizedBox(height: 24),
        const Text('TIỆN ÍCH KHÁC', style: _sectionStyle),
        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: amenities.length,
          itemBuilder: (_, i) {
            final a = amenities[i];
            final selected = selectedAmenities.contains(a);

            return FilterChip(
              label: Text(a),
              selected: selected,
              onSelected: (v) {
                setState(() {
                  v
                      ? selectedAmenities.add(a)
                      : selectedAmenities.remove(a);
                  _resetResult();
                });
              },
              selectedColor: Colors.orange.shade200,
            );
          },
        ),

        const SizedBox(height: 24),
        if (_submitted) _result(),
      ]),
    );
  }

  // ================= RESULT =================
  Widget _result() {
    if (_searchQuery == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: _searchQuery!.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final rooms = snapshot.data!.docs
            .map((doc) => Room.fromFirestore(doc))
            .where((room) {
          if (selectedType != 'Tất cả' &&
              room.type != selectedType) return false;

          if (minPrice != null && room.price < minPrice!) return false;
          if (maxPrice != null && room.price > maxPrice!) return false;

          if (selectedAmenities.isNotEmpty &&
              !room.amenities
                  .toSet()
                  .containsAll(selectedAmenities)) return false;

          return true;
        }).toList();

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
          onPressed: _onSearch,
          child: const Text('TÌM PHÒNG'),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _dropdownLocation({
    required String label,
    required LocationModel? value,
    required List<LocationModel> items,
    required Function(LocationModel) onChanged,
  }) {
    return DropdownButtonFormField<LocationModel>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
          .toList(),
      onChanged: items.isEmpty ? null : (v) => onChanged(v!),
    );
  }

  Widget _dropdownString({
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
      items:
      items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  static const _sectionStyle =
  TextStyle(fontWeight: FontWeight.bold);
}
