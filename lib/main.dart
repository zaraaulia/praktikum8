import 'package:flutter/material.dart';
import 'models/user.dart';
import 'models/admin.dart';
import 'services/api_service.dart';
import 'services/admin_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum CRUD User & Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  final AdminService _adminService = AdminService();

  List<User> _users = [];
  List<Admin> _admins = [];
  bool _isLoadingUsers = true;
  bool _isLoadingAdmins = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchUsers();
    _fetchAdmins();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final data = await _apiService.getUsers();
      setState(() {
        _users = data;
        _isLoadingUsers = false;
      });
    } catch (e) {
      setState(() => _isLoadingUsers = false);
      _showSnackBar('Error User: $e');
    }
  }

  Future<void> _fetchAdmins() async {
    setState(() => _isLoadingAdmins = true);
    try {
      final data = await _adminService.getAdmins();
      setState(() {
        _admins = data;
        _isLoadingAdmins = false;
      });
    } catch (e) {
      setState(() => _isLoadingAdmins = false);
      _showSnackBar('Error Admin: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // POST User baru dengan ID NIM (1638)
  Future<void> _addNimUser() async {
    final newUser = User(
      id: ApiService.nimUserId, // 1638
      name: 'User Praktikum 193',
      email: 'user1638@flutter.dev',
      city: 'Jakarta',
    );

    try {
      final created = await _apiService.createUser(newUser);
      setState(() {
        _users.removeWhere((u) => u.id == created.id);
        _users.insert(0, created);
      });
      _showSnackBar('POST Berhasil: User ID ${created.id} ditambahkan');
    } catch (e) {
      _showSnackBar('Gagal POST User: $e');
    }
  }

  // PUT User (Update Name & Email)
  Future<void> _updateUserPut(User user) async {
    try {
      final updated = await _apiService.updateUserPut(
        user.id,
        '${user.name} (Updated PUT)',
        'updated_${user.id}@flutter.dev',
        user.city,
      );
      setState(() {
        final index = _users.indexWhere((u) => u.id == user.id);
        if (index != -1) _users[index] = updated;
      });
      _showSnackBar('PUT Berhasil: Nama & Email ID ${user.id} diperbarui');
    } catch (e) {
      _showSnackBar('Gagal PUT: $e');
    }
  }

  // PATCH User (Menambahkan "- Flutter Developer")
  Future<void> _patchUser(User user) async {
    try {
      final patched = await _apiService.patchUserName(user);
      setState(() {
        final index = _users.indexWhere((u) => u.id == user.id);
        if (index != -1) _users[index] = patched;
      });
      _showSnackBar('PATCH Berhasil: ${patched.name}');
    } catch (e) {
      _showSnackBar('Gagal PATCH: $e');
    }
  }

  // DELETE User berdasarkan ID
  Future<void> _deleteUser(int id) async {
    try {
      final success = await _apiService.deleteUser(id);
      if (success) {
        setState(() {
          _users.removeWhere((u) => u.id == id);
        });
        _showSnackBar('DELETE Berhasil: User ID $id dihapus');
      }
    } catch (e) {
      _showSnackBar('Gagal DELETE User: $e');
    }
  }

  // DELETE Admin berdasarkan ID
  Future<void> _deleteAdmin(int id) async {
    try {
      final success = await _adminService.deleteAdmin(id);
      if (success) {
        setState(() {
          _admins.removeWhere((a) => a.id == id);
        });
        _showSnackBar('DELETE Berhasil: Admin ID $id dihapus');
      }
    } catch (e) {
      _showSnackBar('Gagal DELETE Admin: $e');
    }
  }

  // Menampilkan Detail User berdasarkan ID (GET by ID)
  Future<void> _showUserDetail(int id) async {
    try {
      final user = await _apiService.getUser(id);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Detail User (ID: ${user.id})'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID     : ${user.id}'),
              const SizedBox(height: 6),
              Text('Nama   : ${user.name}'),
              const SizedBox(height: 6),
              Text('Email  : ${user.email}'),
              const SizedBox(height: 6),
              Text('Kota   : ${user.city}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnackBar('Gagal memuat detail User: $e');
    }
  }

  // Menampilkan Detail Admin berdasarkan ID (GET by ID)
  Future<void> _showAdminDetail(int id) async {
    try {
      final admin = await _adminService.getAdmin(id);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Detail Admin (ID: ${admin.id})'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID         : ${admin.id}'),
              const SizedBox(height: 6),
              Text('Nama       : ${admin.name}'),
              const SizedBox(height: 6),
              Text('Email      : ${admin.email}'),
              const SizedBox(height: 6),
              Text('Department : ${admin.department}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnackBar('Gagal memuat detail Admin: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NIM 20240801193 (N=139)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Daftar User (1638)'),
            Tab(icon: Icon(Icons.admin_panel_settings), text: 'Daftar Admin (931)'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _fetchUsers();
              _fetchAdmins();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserTab(),
          _buildAdminTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNimUser,
        icon: const Icon(Icons.person_add),
        label: const Text('POST User ID 1638'),
      ),
    );
  }

  Widget _buildUserTab() {
    if (_isLoadingUsers) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _showUserDetail(user.id),
            leading: CircleAvatar(
              child: Text('${user.id}'),
            ),
            title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${user.email}\nKota: ${user.city}'),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'detail') _showUserDetail(user.id);
                if (value == 'put') _updateUserPut(user);
                if (value == 'patch') _patchUser(user);
                if (value == 'delete') _deleteUser(user.id);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'detail', child: Text('Detail (GET by ID)')),
                PopupMenuItem(value: 'put', child: Text('Update Nama & Email (PUT)')),
                PopupMenuItem(value: 'patch', child: Text('Tambah "- Flutter Developer" (PATCH)')),
                PopupMenuItem(value: 'delete', child: Text('Hapus User (DELETE)')),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminTab() {
    if (_isLoadingAdmins) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _admins.length,
      itemBuilder: (context, index) {
        final admin = _admins[index];
        final isNimAdmin = admin.id == AdminService.nimAdminId;
        return Card(
          color: isNimAdmin ? Colors.indigo.shade50 : null,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            onTap: () => _showAdminDetail(admin.id),
            leading: CircleAvatar(
              backgroundColor: isNimAdmin ? Colors.indigo : Colors.teal,
              foregroundColor: Colors.white,
              child: Text('${admin.id}'),
            ),
            title: Text(admin.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${admin.email}\nDept: ${admin.department}'),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Detail Admin',
                  icon: const Icon(Icons.info_outline, color: Colors.indigo),
                  onPressed: () => _showAdminDetail(admin.id),
                ),
                IconButton(
                  tooltip: 'Hapus Admin',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteAdmin(admin.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}