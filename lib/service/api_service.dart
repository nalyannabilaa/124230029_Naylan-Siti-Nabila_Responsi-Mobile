import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://restaurant-api.dicoding.dev';

  /// Ambil semua restoran (endpoint /list)
  static Future<List<dynamic>> getList() async {
    final url = Uri.parse('$_baseUrl/list');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['restaurants'] as List<dynamic>;
    } else {
      throw Exception('Gagal memuat daftar restoran');
    }
  }

  /// Ambil detail restoran berdasarkan ID
  static Future<Map<String, dynamic>> getDetail(String id) async {
    final url = Uri.parse('$_baseUrl/detail/$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['restaurant'] as Map<String, dynamic>;
    } else {
      throw Exception('Gagal memuat detail restoran');
    }
  }

  /// Cari restoran berdasarkan kata kunci (termasuk kategori)
  /// Contoh: searchRestaurants('Modern') → cari restoran dengan kategori Modern
  static Future<List<dynamic>> searchRestaurants(String query) async {
    if (query.isEmpty) {
      return await getList(); // Jika kosong, kembalikan semua
    }

    final url = Uri.parse('$_baseUrl/search?q=$query');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> results = data['restaurants'] ?? [];
      
      // Jika tidak ada hasil, tetap kembalikan list kosong (bukan error)
      return results;
    } else {
      throw Exception('Gagal melakukan pencarian');
    }
  }
}