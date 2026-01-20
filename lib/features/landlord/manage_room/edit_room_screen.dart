import 'package:flutter/material.dart';

import '../../../data/models/room_model.dart';
import '../../../data/services/room_service.dart';

class EditRoomScreen extends StatefulWidget {
  final Room room;

  const EditRoomScreen({super.key, required this.room});

  @override
  State<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends State<EditRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final RoomService _roomService = RoomService();

  // ================= FORM CONTROLLERS =================
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _areaController;
  late TextEditingController _addressController;
  late TextEditingController _districtController;
  late TextEditingController _descriptionController;

  // URL ảnh
  late TextEditingController _coverImageUrlController;
  late TextEditingController _detailImagesUrlController;

  // ===== CITY =====
  final List<String> _cities = [
    'Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Cần Thơ',
    'Bình Dương',
    'Khác...',
  ];
  late String _selectedCity;
  final TextEditingController _customCityController = TextEditingController();

  // ===== TYPE =====
  final List<String> _types = [
    'Phòng trọ',
    'Căn hộ',
    'Nhà nguyên căn',
    'Khác',
  ];
  late String _type;

  // ===== AMENITIES (CHUẨN BỊ FILTER) =====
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

  @override
  void initState() {
    super.initState();

    final room = widget.room;

    _titleController = TextEditingController(text: room.title);
    _priceController = TextEditingController(text: room.price.toString());
    _areaController = TextEditingController(text: room.area.toString());
    _addressController = TextEditingController(text: room.address);
    _districtController = TextEditingController(text: room.district);
    _descriptionController = TextEditingController(text: room.description);

    _coverImageUrlController =
        TextEditingController(text: room.coverImage);
    _detailImagesUrlController =
        TextEditingController(text: room.images.join(', '));

    _type = room.type;
    _amenities = List<String>.from(room.amenities);

    if (_cities.contains(room.city)) {
      _selectedCity = room.city;
    } else {
      _selectedCity = 'Khác...';
      _customCityController.text = room.city;
    }

    _coverImageUrlController.addListener(() {
      if (mounted) setState(() {});
    });

    _detailImagesUrlController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _descriptionController.dispose();
    _coverImageUrlController.dispose();
    _detailImagesUrlController.dispose();
    _customCityController.dispose();
    super.dispose();
  }

  // ================= SUBMIT =================
  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => _isLoading = true);

      final city = _selectedCity == 'Khác...'
          ? _customCityController.text.trim()
          : _selectedCity;

      final coverImageUrl =
      _coverImageUrlController.text.trim().isNotEmpty
          ? _coverImageUrlController.text.trim()
          : widget.room.coverImage;

      final imageUrls =
      _detailImagesUrlController.text.trim().isNotEmpty
          ? _detailImagesUrlController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList()
          : widget.room.images;

      await _roomService.updateRoom(widget.room.id, {
        'title': _titleController.text.trim(),
        'price': int.parse(_priceController.text.trim()),
        'area': int.parse(_areaController.text.trim()),
        'address': _addressController.text.trim(),
        'city': city,
        'district': _districtController.text.trim(),
        'type': _type,
        'description': _descriptionController.text.trim(),
        'coverImage': coverImageUrl,
        'images': imageUrls,
        'amenities': _amenities, // ⭐ QUAN TRỌNG CHO FILTER
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật phòng thành công')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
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
              _text(_addressController, 'Địa chỉ'),

              DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: const InputDecoration(labelText: 'Thành phố'),
                items: _cities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCity = v!),
              ),
              if (_selectedCity == 'Khác...')
                _text(_customCityController, 'Nhập thành phố'),

              _text(_districtController, 'Quận / Huyện'),

              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Loại phòng'),
                items: _types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),

              _text(_descriptionController, 'Mô tả', maxLines: 3),

              const SizedBox(height: 16),

              _text(_coverImageUrlController, 'URL ảnh đại diện'),
              if (_coverImageUrlController.text.isNotEmpty)
                Image.network(
                  _coverImageUrlController.text,
                  height: 120,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image, size: 48),
                ),

              const SizedBox(height: 16),

              _text(
                _detailImagesUrlController,
                'URL ảnh chi tiết (cách nhau dấu ,)',
                maxLines: 2,
              ),

              Wrap(
                children: _detailImagesUrlController.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .map(
                      (url) => Padding(
                    padding: const EdgeInsets.all(4),
                    child: Image.network(
                      url,
                      width: 80,
                      height: 80,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image),
                    ),
                  ),
                )
                    .toList(),
              ),

              const SizedBox(height: 16),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tiện ích',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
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

  // ================= HELPERS =================
  Widget _text(
      TextEditingController c,
      String label, {
        bool required = false,
        int maxLines = 1,
      }) {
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
      validator:
          (v) => v == null || int.tryParse(v) == null ? 'Không hợp lệ' : null,
    );
  }
}
