import 'package:flutter/material.dart';

import '../../../data/models/room_model.dart';
import '../../../data/models/location_model.dart';
import '../../../data/services/room_service.dart';
import '../../../data/services/location_service.dart';

class EditRoomScreen extends StatefulWidget {
  final Room room;

  const EditRoomScreen({super.key, required this.room});

  @override
  State<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends State<EditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final RoomService _roomService = RoomService();
  final LocationService _locationService = LocationService();

  // ================= TEXT CONTROLLERS =================
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _areaController;
  late TextEditingController _addressController;
  late TextEditingController _descriptionController;
  late TextEditingController _coverImageController;

  // ================= IMAGE CONTROLLERS =================
  late List<TextEditingController> _imageControllers;

  // ================= LOCATION =================
  List<LocationModel> _provinces = [];
  List<LocationModel> _districts = [];
  List<LocationModel> _wards = [];

  LocationModel? _selectedProvince;
  LocationModel? _selectedDistrict;
  LocationModel? _selectedWard;

  // ================= OTHER =================
  final List<String> _types = [
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
    'Khác',
  ];
  late String _type;

  final List<String> _allAmenities = [
    'Máy lạnh',
    'Tủ lạnh',
    'Máy giặt',
    'Ban công',
    'Có gác',
    'Không chung chủ',
    'Giờ giấc tự do',
    'Thú cưng',
  ];
  late List<String> _amenities;

  bool _isLoading = false;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();

    final r = widget.room;

    _titleController = TextEditingController(text: r.title);
    _priceController =
        TextEditingController(text: r.price.toString());
    _areaController =
        TextEditingController(text: r.area.toString());
    _addressController = TextEditingController(text: r.address);
    _descriptionController =
        TextEditingController(text: r.description);
    _coverImageController =
        TextEditingController(text: r.coverImage);

    _imageControllers = r.images.isNotEmpty
        ? r.images.map((e) => TextEditingController(text: e)).toList()
        : [TextEditingController()];

    _type = r.type;
    _amenities = List<String>.from(r.amenities);

    _loadLocation();
  }

  // ================= LOAD LOCATION =================
  Future<void> _loadLocation() async {
    _provinces = await _locationService.getProvinces();

    if (widget.room.province != null) {
      _selectedProvince = _provinces.firstWhere(
            (e) => e.code == widget.room.province!['code'],
      );

      _districts =
      await _locationService.getDistricts(_selectedProvince!.code);

      if (widget.room.districtData != null) {
        _selectedDistrict = _districts.firstWhere(
              (e) => e.code == widget.room.districtData!['code'],
        );

        _wards =
        await _locationService.getWards(_selectedDistrict!.code);

        if (widget.room.ward != null) {
          _selectedWard = _wards.firstWhere(
                (e) => e.code == widget.room.ward!['code'],
          );
        }
      }
    }

    if (mounted) setState(() {});
  }

  // ================= SUBMIT =================
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProvince == null ||
        _selectedDistrict == null ||
        _selectedWard == null) {
      _toast('Vui lòng chọn đầy đủ Tỉnh / Quận / Phường');
      return;
    }

    final images = _imageControllers
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    try {
      setState(() => _isLoading = true);

      await _roomService.updateRoom(widget.room.id, {
        'title': _titleController.text.trim(),
        'price': int.parse(_priceController.text),
        'area': int.parse(_areaController.text),
        'address': _addressController.text.trim(),

        // backward compatible
        'city': _selectedProvince!.name,
        'district': _selectedDistrict!.name,

        // chuẩn API
        'province': _selectedProvince!.toMap(),
        'districtData': _selectedDistrict!.toMap(),
        'ward': _selectedWard!.toMap(),

        'type': _type,
        'description': _descriptionController.text.trim(),
        'coverImage': _coverImageController.text.trim(),
        'images': images,
        'amenities': _amenities,
      });

      if (!mounted) return;
      _toast('Cập nhật phòng thành công');
      Navigator.pop(context);
    } catch (e) {
      _toast('Lỗi: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa phòng')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _text(_titleController, 'Tiêu đề', required: true),
              _number(_priceController, 'Giá'),
              _number(_areaController, 'Diện tích'),
              _text(_addressController, 'Địa chỉ chi tiết'),

              _dropdownLocation(
                label: 'Tỉnh / Thành phố',
                value: _selectedProvince,
                items: _provinces,
                onChanged: (v) async {
                  _selectedProvince = v;
                  _selectedDistrict = null;
                  _selectedWard = null;
                  _districts =
                  await _locationService.getDistricts(v.code);
                  _wards = [];
                  setState(() {});
                },
              ),

              _dropdownLocation(
                label: 'Quận / Huyện',
                value: _selectedDistrict,
                items: _districts,
                onChanged: (v) async {
                  _selectedDistrict = v;
                  _selectedWard = null;
                  _wards =
                  await _locationService.getWards(v.code);
                  setState(() {});
                },
              ),

              _dropdownLocation(
                label: 'Phường / Xã',
                value: _selectedWard,
                items: _wards,
                onChanged: (v) => setState(() => _selectedWard = v),
              ),

              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Loại phòng'),
                items: _types
                    .map((e) =>
                    DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),

              _text(_descriptionController, 'Mô tả', maxLines: 3),

              const SizedBox(height: 16),
              _text(_coverImageController, 'URL ảnh đại diện'),

              const SizedBox(height: 24),
              _imageSection(),

              const SizedBox(height: 24),
              _amenitySection(),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Lưu thay đổi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= IMAGE SECTION =================
  Widget _imageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ảnh chi tiết',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        ..._imageControllers.asMap().entries.map((entry) {
          final i = entry.key;
          final ctrl = entry.value;

          return Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  decoration: InputDecoration(
                    labelText: 'URL ảnh ${i + 1}',
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  if (_imageControllers.length == 1) return;
                  setState(() => _imageControllers.removeAt(i));
                },
              ),
            ],
          );
        }),

        TextButton.icon(
          onPressed: () =>
              setState(() => _imageControllers.add(TextEditingController())),
          icon: const Icon(Icons.add),
          label: const Text('Thêm ảnh'),
        ),
      ],
    );
  }

  // ================= AMENITIES =================
  Widget _amenitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tiện ích',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: _allAmenities.map((a) {
            final selected = _amenities.contains(a);
            return FilterChip(
              label: Text(a),
              selected: selected,
              onSelected: (v) {
                setState(() {
                  v ? _amenities.add(a) : _amenities.remove(a);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  // ================= HELPERS =================
  Widget _text(TextEditingController c, String label,
      {bool required = false, int maxLines = 1}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator:
      required ? (v) => v == null || v.isEmpty ? 'Bắt buộc' : null : null,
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
          .map((e) =>
          DropdownMenuItem<LocationModel>(value: e, child: Text(e.name)))
          .toList(),
      onChanged: items.isEmpty ? null : (v) => onChanged(v!),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
