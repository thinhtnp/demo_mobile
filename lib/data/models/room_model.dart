import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String title;
  final int price;
  final int area;

  /// Địa chỉ chi tiết (số nhà, đường, hẻm…)
  final String address;

  /// ================= BACKWARD COMPATIBLE =================
  /// DỮ LIỆU CŨ (STRING) – KHÔNG XÓA
  final String city;        // ví dụ: "Hồ Chí Minh"
  final String district;    // ví dụ: "Thủ Đức"

  /// ================= LOCATION CHUẨN (API) =================
  /// DỮ LIỆU MỚI – DÙNG FILTER
  final Map<String, dynamic>? province;      // {code, name}
  final Map<String, dynamic>? districtData;  // {code, name}
  final Map<String, dynamic>? ward;          // {code, name}

  final String type;
  final String description;

  /// URL ảnh đại diện
  final String coverImage;

  /// Danh sách URL ảnh chi tiết
  final List<String> images;

  /// ⭐ TIỆN ÍCH (phục vụ filter tenant)
  final List<String> amenities;

  final String ownerId;
  final String status; // available | unavailable
  final Timestamp createdAt;

  Room({
    required this.id,
    required this.title,
    required this.price,
    required this.area,
    required this.address,

    // ===== dữ liệu cũ =====
    required this.city,
    required this.district,

    // ===== dữ liệu mới =====
    this.province,
    this.districtData,
    this.ward,

    required this.type,
    required this.description,
    required this.coverImage,
    required this.images,
    required this.amenities,
    required this.ownerId,
    this.status = 'available',
    required this.createdAt,
  });

  // ================= FROM FIRESTORE =================
  factory Room.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    final dynamic rawPrice = data?['price'];
    final dynamic rawArea = data?['area'];

    return Room(
      id: doc.id,
      title: data?['title'] ?? '',
      price: rawPrice is int ? rawPrice : (rawPrice as num?)?.toInt() ?? 0,
      area: rawArea is int ? rawArea : (rawArea as num?)?.toInt() ?? 0,
      address: data?['address'] ?? '',

      // ===== dữ liệu cũ =====
      city: data?['city'] ?? '',
      district: data?['district'] ?? '',

      // ===== dữ liệu mới =====
      province: data?['province'],
      districtData: data?['districtData'],
      ward: data?['ward'],

      type: data?['type'] ?? '',
      description: data?['description'] ?? '',
      coverImage: data?['coverImage'] ?? '',
      images: data?['images'] != null
          ? List<String>.from(data!['images'])
          : [],
      amenities: data?['amenities'] != null
          ? List<String>.from(data!['amenities'])
          : [],
      ownerId: data?['ownerId'] ?? '',
      status: data?['status'] ?? 'available',
      createdAt: data?['createdAt'] ?? Timestamp.now(),
    );
  }

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'area': area,
      'address': address,

      // ===== dữ liệu cũ (giữ lại) =====
      'city': city,
      'district': district,

      // ===== dữ liệu mới =====
      if (province != null) 'province': province,
      if (districtData != null) 'districtData': districtData,
      if (ward != null) 'ward': ward,

      'type': type,
      'description': description,
      'coverImage': coverImage,
      'images': images,
      'amenities': amenities,
      'ownerId': ownerId,
      'status': status,
      'createdAt': createdAt,
    };
  }

  // ================= COPY WITH =================
  Room copyWith({
    String? id,
    String? title,
    int? price,
    int? area,
    String? address,
    String? city,
    String? district,
    Map<String, dynamic>? province,
    Map<String, dynamic>? districtData,
    Map<String, dynamic>? ward,
    String? type,
    String? description,
    String? coverImage,
    List<String>? images,
    List<String>? amenities,
    String? ownerId,
    String? status,
    Timestamp? createdAt,
  }) {
    return Room(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      area: area ?? this.area,
      address: address ?? this.address,

      city: city ?? this.city,
      district: district ?? this.district,

      province: province ?? this.province,
      districtData: districtData ?? this.districtData,
      ward: ward ?? this.ward,

      type: type ?? this.type,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      images: images ?? this.images,
      amenities: amenities ?? this.amenities,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
