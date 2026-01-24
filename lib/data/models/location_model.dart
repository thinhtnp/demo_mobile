class LocationModel {
  final int code;
  final String name;

  /// level để phân biệt: province | district | ward (optional, dùng debug / log)
  final String? level;

  LocationModel({
    required this.code,
    required this.name,
    this.level,
  });

  // ================= FROM API =================
  factory LocationModel.fromJson(
      Map<String, dynamic> json, {
        String? level,
      }) {
    return LocationModel(
      code: json['code'],
      name: json['name'],
      level: level,
    );
  }

  // ================= FROM FIRESTORE =================
  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      code: map['code'],
      name: map['name'],
      level: map['level'],
    );
  }

  // ================= TO FIRESTORE =================
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      if (level != null) 'level': level,
    };
  }

  @override
  String toString() => name;
}
