import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';

class AdminService {
  // Sesuaikan baseUrl jika menggunakan endpoint khusus Admin dari dosen/praktikum
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  // Konstanta NIM 20240801193 -> N = 139
  static const int nimAdminId = 931; // 792 + 139

  // Mengambil seluruh data Admin
  Future<List<Admin>> getAdmins() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final admins = data.map((json) => Admin.fromJson(json)).toList();

      // Menyertakan data Admin dengan ID NIM (931) di urutan teratas daftar
      final nimAdmin = Admin(
        id: nimAdminId,
        name: 'Admin NIM 20240801193',
        email: 'admin931@sistem.ac.id',
        department: 'Divisi Infrastruktur & Cloud',
      );

      return [nimAdmin, ...admins];
    } else {
      throw Exception('Gagal mengambil daftar Admin (Status: ${response.statusCode})');
    }
  }

  // Mengambil satu data Admin berdasarkan ID
  Future<Admin> getAdmin(int id) async {
    if (id == nimAdminId) {
      return Admin(
        id: nimAdminId,
        name: 'Admin NIM 20240801193',
        email: 'admin931@sistem.ac.id',
        department: 'Divisi Infrastruktur & Cloud',
      );
    }

    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Admin.fromJson(json.decode(response.body));
    } else {
      throw Exception('Data Admin dengan ID $id tidak ditemukan');
    }
  }

  // Menghapus data Admin berdasarkan ID
  Future<bool> deleteAdmin(int id) async {
    final targetId = id > 10 ? 1 : id;
    final response = await http.delete(Uri.parse('$baseUrl/$targetId'));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Gagal menghapus Admin dengan ID $id');
    }
  }
}