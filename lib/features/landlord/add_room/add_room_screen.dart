import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/room_model.dart';
import '../../../data/models/location_model.dart';
import '../../../data/services/room_service.dart';
import '../../../data/services/location_service.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final RoomService _roomService = RoomService();
  final LocationService _locationService = LocationService();

  // ================= CONTROLLERS =================
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _addressCtrl = TextEditingController(); // địa chỉ chi tiết
  final _descriptionCtrl = TextEditingController();
  final _coverImageCtrl = TextEditingController();
  final _detailImageCtrl = TextEditingController();

  // ================= LOCATION DATA (API) =================
  List<LocationModel> _provinces = [];
  List<LocationModel> _districts = [];
  List<LocationModel> _wards = [];

  LocationModel? _selectedProvince;
  LocationModel? _selectedDistrict;
  LocationModel? _selectedWard;

  // ================= OTHER DATA =================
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

  String _roomType = 'Phòng trọ';
  final List<String> _amenities = [];
  final List<String> _detailImages = [];

  bool _loading = false;
  bool _loadingLocation = false;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _loadProvinces();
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
      _selectedProvince = p;
      _selectedDistrict = null;
      _selectedWard = null;
      _districts = [];
      _wards = [];
    });

    final districts = await _locationService.getDistricts(p.code);
    if (mounted) setState(() => _districts = districts);
  }

  Future<void> _onDistrictChanged(LocationModel d) async {
    setState(() {
      _selectedDistrict = d;
      _selectedWard = null;
      _wards = [];
    });

    final wards = await _locationService.getWards(d.code);
    if (mounted) setState(() => _wards = wards);
  }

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
    if (_selectedProvince == null ||
        _selectedDistrict == null ||
        _selectedWard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn đầy đủ Tỉnh / Quận / Xã')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loading = true);

    try {
      final room = Room(
        id: '',
        title: _titleCtrl.text.trim(),
        price: int.parse(_priceCtrl.text),
        area: int.parse(_areaCtrl.text),
        address: _addressCtrl.text.trim(),

        // ===== backward compatible =====
        city: _selectedProvince!.name,
        district: _selectedDistrict!.name,

        // ===== location chuẩn =====
        province: _selectedProvince!.toMap(),
        districtData: _selectedDistrict!.toMap(),
        ward: _selectedWard!.toMap(),

        type: _roomType,
        description: _descriptionCtrl.text.trim(),
        coverImage: _coverImageCtrl.text.trim(),
        images: _detailImages,
        amenities: _amenities,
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
              _field(_addressCtrl, 'Địa chỉ chi tiết'),

              // ===== PROVINCE =====
              _dropdownLocation(
                label: 'Tỉnh / Thành phố',
                value: _selectedProvince,
                items: _provinces,
                onChanged: _onProvinceChanged,
              ),

              // ===== DISTRICT =====
              _dropdownLocation(
                label: 'Quận / Huyện',
                value: _selectedDistrict,
                items: _districts,
                onChanged: _onDistrictChanged,
              ),

              // ===== WARD =====
              _dropdownLocation(
                label: 'Xã / Phường',
                value: _selectedWard,
                items: _wards,
                onChanged: (v) => setState(() => _selectedWard = v),
              ),

              // ===== ROOM TYPE =====
              _dropdownString(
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
                  Expanded(child: _field(_detailImageCtrl, 'URL ảnh chi tiết')),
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

  Widget _dropdownString(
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

  Widget _dropdownLocation({
    required String label,
    required LocationModel? value,
    required List<LocationModel> items,
    required Function(LocationModel) onChanged,
  }) {
    return DropdownButtonFormField<LocationModel>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map(
            (e) => DropdownMenuItem<LocationModel>(
          value: e,
          child: Text(e.name),
        ),
      )
          .toList(),
      onChanged: items.isEmpty ? null : (v) => onChanged(v!),
    );
  }
}
