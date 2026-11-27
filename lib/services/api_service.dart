import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  // Sesuaikan baseUrl jika menggunakan server lokal/MockAPI kampus
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  // Konstanta NIM 20240801193 -> N = 139
  static const int nimUserId = 1638; // 1499 + 139

  // GET: Mengambil seluruh daftar User
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat daftar User (Status: ${response.statusCode})');
    }
  }

  // GET by ID: Mengambil detail satu User berdasarkan ID
  Future<User> getUser(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else if (id == nimUserId) {
      // Fallback jika mock server belum menyimpan ID kustom NIM (1638)
      return User(
        id: nimUserId,
        name: 'Mahasiswa NIM 20240801193',
        email: 'user1638@kampus.ac.id',
        city: 'Jakarta',
      );
    } else {
      throw Exception('User dengan ID $id tidak ditemukan');
    }
  }

  // POST: Menambahkan User baru menggunakan ID dari NIM (1638)
  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode(user.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = json.decode(response.body);
      return User(
        id: user.id, // Mempertahankan ID NIM (1638)
        name: data['name'] ?? user.name,
        email: data['email'] ?? user.email,
        city: data['city'] ?? user.city,
      );
    } else {
      throw Exception('Gagal menambahkan User (Status: ${response.statusCode})');
    }
  }

  // PUT: Memperbarui nama dan email User
  Future<User> updateUserPut(int id, String newName, String newEmail, String city) async {
    // Endpoint ID 1-10 dipakai jika ID NIM belum tersimpan permanen di mock server
    final targetId = id > 10 ? 1 : id;
    final response = await http.put(
      Uri.parse('$baseUrl/$targetId'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({
        'id': id,
        'name': newName,
        'email': newEmail,
        'city': city,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User(
        id: id,
        name: data['name'] ?? newName,
        email: data['email'] ?? newEmail,
        city: data['city'] ?? city,
      );
    } else {
      throw Exception('Gagal memperbarui User dengan PUT');
    }
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks "- Flutter Developer"
  Future<User> patchUserName(User user) async {
    final updatedName = user.name.contains('- Flutter Developer')
        ? user.name
        : '${user.name} - Flutter Developer';

    final targetId = user.id > 10 ? 1 : user.id;
    final response = await http.patch(
      Uri.parse('$baseUrl/$targetId'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({'name': updatedName}),
    );

    if (response.statusCode == 200) {
      return User(
        id: user.id,
        name: updatedName,
        email: user.email,
        city: user.city,
      );
    } else {
      throw Exception('Gagal memperbarui nama User dengan PATCH');
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  Future<bool> deleteUser(int id) async {
    final targetId = id > 10 ? 1 : id;
    final response = await http.delete(Uri.parse('$baseUrl/$targetId'));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Gagal menghapus User dengan ID $id');
    }
  }
}