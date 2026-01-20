import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String title;
  final int price;
  final int area;
  final String address;
  final String city;
  final String district;
  final String type;
  final String description;

  /// URL ảnh đại diện
  final String coverImage;

  /// Danh sách URL ảnh chi tiết
  final List<String> images;

  /// ⭐ TIỆN ÍCH (phục vụ lọc nâng cao sau này)
  /// ví dụ: ['Máy lạnh', 'Ban công', 'Có gác']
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
    required this.city,
    required this.district,
    required this.type,
    required this.description,
    required this.coverImage,
    required this.images,
    required this.amenities, // ✅ THÊM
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
      city: data?['city'] ?? '',
      district: data?['district'] ?? '',
      type: data?['type'] ?? '',
      description: data?['description'] ?? '',
      coverImage: data?['coverImage'] ?? '',
      images: data?['images'] != null
          ? List<String>.from(data!['images'])
          : [],
      amenities: data?['amenities'] != null
          ? List<String>.from(data!['amenities'])
          : [], // ✅ THÊM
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
      'city': city,
      'district': district,
      'type': type,
      'description': description,
      'coverImage': coverImage,
      'images': images,
      'amenities': amenities, // ✅ THÊM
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
    String? type,
    String? description,
    String? coverImage,
    List<String>? images,
    List<String>? amenities, // ✅ THÊM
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
      type: type ?? this.type,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      images: images ?? this.images,
      amenities: amenities ?? this.amenities, // ✅ THÊM
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
