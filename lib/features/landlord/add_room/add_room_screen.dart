import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/room_model.dart';
import '../../../data/services/room_service.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final RoomService _roomService = RoomService();

  // ================= CONTROLLERS =================
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _coverImageCtrl = TextEditingController();
  final _detailImageCtrl = TextEditingController();
  final _customCityCtrl = TextEditingController();
  final _customDistrictCtrl = TextEditingController();

  // ================= DATA =================
  final List<String> _cities = [
    'Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Cần Thơ',
    'Khác...',
  ];

  final List<String> _districts = [
    'Quận 1',
    'Quận 3',
    'Quận 7',
    'Thủ Đức',
    'Khác...',
  ];

  final List<String> _roomTypes = [
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
    'Khác',
  ];

  final List<String> _amenitiesMaster = [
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

  String _selectedCity = 'Hồ Chí Minh';
  String _selectedDistrict = 'Quận 1';
  String _roomType = 'Phòng trọ';

  final List<String> _amenities = [];
  final List<String> _detailImages = [];

  bool _loading = false;

  // ================= ADD IMAGE =================
  void _addDetailImage() {
    final url = _detailImageCtrl.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _detailImages.add(url);
      _detailImageCtrl.clear();
    });
  }

  // ================= SUBMIT =================
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final city =
    _selectedCity == 'Khác...' ? _customCityCtrl.text.trim() : _selectedCity;
    final district = _selectedDistrict == 'Khác...'
        ? _customDistrictCtrl.text.trim()
        : _selectedDistrict;

    setState(() => _loading = true);

    try {
      final room = Room(
        id: '',
        title: _titleCtrl.text.trim(),
        price: int.parse(_priceCtrl.text),
        area: int.parse(_areaCtrl.text),
        address: _addressCtrl.text.trim(),
        city: city,
        district: district,
        type: _roomType,
        description: _descriptionCtrl.text.trim(),
        coverImage: _coverImageCtrl.text.trim(),
        images: _detailImages,
        amenities: _amenities, // ⭐ RẤT QUAN TRỌNG CHO FILTER
        ownerId: user.uid,
        status: 'available',
        createdAt: Timestamp.now(),
      );

      await _roomService.addRoom(room);

      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm phòng')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_titleCtrl, 'Tiêu đề', required: true),
              _number(_priceCtrl, 'Giá (VNĐ)'),
              _number(_areaCtrl, 'Diện tích (m²)'),
              _field(_addressCtrl, 'Địa chỉ'),

              // ===== CITY =====
              _dropdown(
                'Thành phố',
                _selectedCity,
                _cities,
                    (v) => setState(() => _selectedCity = v),
              ),
              if (_selectedCity == 'Khác...')
                _field(_customCityCtrl, 'Nhập thành phố'),

              // ===== DISTRICT =====
              _dropdown(
                'Quận / Huyện',
                _selectedDistrict,
                _districts,
                    (v) => setState(() => _selectedDistrict = v),
              ),
              if (_selectedDistrict == 'Khác...')
                _field(_customDistrictCtrl, 'Nhập quận / huyện'),

              // ===== ROOM TYPE =====
              _dropdown(
                'Loại phòng',
                _roomType,
                _roomTypes,
                    (v) => setState(() => _roomType = v),
              ),

              _field(_descriptionCtrl, 'Mô tả', maxLines: 3),
              _field(_coverImageCtrl, 'URL ảnh đại diện'),

              const SizedBox(height: 16),

              // ===== AMENITIES =====
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tiện ích',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Wrap(
                spacing: 8,
                children: _amenitiesMaster.map((e) {
                  final selected = _amenities.contains(e);
                  return FilterChip(
                    label: Text(e),
                    selected: selected,
                    onSelected: (v) {
                      setState(() {
                        v ? _amenities.add(e) : _amenities.remove(e);
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // ===== DETAIL IMAGES =====
              Row(
                children: [
                  Expanded(
                    child: _field(_detailImageCtrl, 'URL ảnh chi tiết'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: _addDetailImage,
                  ),
                ],
              ),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _detailImages.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(_detailImages[i]),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() => _detailImages.removeAt(i));
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Đăng phòng'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _field(TextEditingController c, String label,
      {bool required = false, int maxLines = 1}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (v) => v == null || v.isEmpty ? 'Không được bỏ trống' : null
          : null,
    );
  }

  Widget _number(TextEditingController c, String label) {
    return TextFormField(
      controller: c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
      v == null || int.tryParse(v) == null ? 'Không hợp lệ' : null,
    );
  }

  Widget _dropdown(
      String label,
      String value,
      List<String> items,
      Function(String) onChanged,
      ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items:
      items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => onChanged(v!),
    );
  }
}
