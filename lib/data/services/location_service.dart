import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/location_model.dart';

class LocationService {
  static const String _baseUrl = 'https://provinces.open-api.vn/api';

  // ======================================================
  // GET PROVINCES (TỈNH / THÀNH PHỐ)
  // ======================================================
  Future<List<LocationModel>> getProvinces() async {
    final res = await http.get(Uri.parse('$_baseUrl/?depth=1'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load provinces');
    }

    final List data = jsonDecode(res.body);

    return data
        .map(
          (e) => LocationModel.fromJson(
        e,
        level: 'province',
      ),
    )
        .toList();
  }

  // ======================================================
  // GET DISTRICTS BY PROVINCE CODE
  // ======================================================
  Future<List<LocationModel>> getDistricts(int provinceCode) async {
    final res =
    await http.get(Uri.parse('$_baseUrl/p/$provinceCode?depth=2'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load districts');
    }

    final data = jsonDecode(res.body);

    final List districts = data['districts'] ?? [];

    return districts
        .map(
          (e) => LocationModel.fromJson(
        e,
        level: 'district',
      ),
    )
        .toList();
  }

  // ======================================================
  // GET WARDS BY DISTRICT CODE
  // ======================================================
  Future<List<LocationModel>> getWards(int districtCode) async {
    final res =
    await http.get(Uri.parse('$_baseUrl/d/$districtCode?depth=2'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load wards');
    }

    final data = jsonDecode(res.body);

    final List wards = data['wards'] ?? [];

    return wards
        .map(
          (e) => LocationModel.fromJson(
        e,
        level: 'ward',
      ),
    )
        .toList();
  }
}
