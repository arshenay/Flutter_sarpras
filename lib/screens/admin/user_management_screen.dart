import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../models/user_model.dart';
import '../../services/api_services.dart';
import '../../theme/app_theme.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _api = ApiService();
  List<UserModel> _users = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getUsers(
        status: _statusFilter,
        search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      );
      final list = (res.data['data'] as List).map((e) => UserModel.fromJson(e)).toList();
      setState(() => _users = list);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat data user')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Dialog TAMBAH user baru (Lengkap dengan No HP & Password Awal)
  Future<void> _showAddDialog() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String role = 'user';
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Pengguna Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'No. Handphone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: false, // Dibiarkan terbaca agar admin mudah melihat password awal yang dibuat
                  decoration: const InputDecoration(
                    labelText: 'Password Awal',
                    prefixIcon: Icon(Icons.vpn_key_outlined),
                    helperText: 'Berikan password ini kepada pengguna',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(
                    labelText: 'Role Akses',
                    prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('User (Guru/Murid)')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin/Teknisi')),
                  ],
                  onChanged: (v) => setDialogState(() => role = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty || 
                          emailCtrl.text.trim().isEmpty || 
                          passCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nama, Email, dan Password wajib diisi!')),
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      try {
                        await _api.createUser(
                          name: nameCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          phone: phoneCtrl.text.trim().isEmpty ? '' : phoneCtrl.text.trim(),
                          password: passCtrl.text,
                          role: role,
                        );
                        
                        if (mounted) {
                          Navigator.pop(ctx);
                          _fetch();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('User berhasil didaftarkan!')),
                          );
                        }
                      } on DioException catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.response?.data['message']?.toString() ?? 'Gagal menambah user')),
                          );
                        }
                      }
                    },
              child: isSaving 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog EDIT: ubah role & status aktif/suspend user
  Future<void> _showEditDialog(UserModel user) async {
    String role = user.role;
    String status = user.status;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(user.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.email, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'user', child: Text('User (Guru/Murid)')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin/Teknisi')),
                ],
                onChanged: (v) => setDialogState(() => role = v!),
              ),
              const SizedBox(height: 12),
              const Text('Status Akun', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif'),
                value: 'active',
                groupValue: status,
                activeColor: AppColors.accentGreen,
                onChanged: (v) => setDialogState(() => status = v!),
              ),
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                title: const Text('Suspend / Blokir'),
                subtitle: const Text('User tidak bisa login jika di-suspend', style: TextStyle(fontSize: 11)),
                value: 'suspended',
                groupValue: status,
                activeColor: AppColors.accentRed,
                onChanged: (v) => setDialogState(() => status = v!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  if (role != user.role) {
                    await _api.updateUser(user.id, {'role': role});
                  }
                  if (status != user.status) {
                    await _api.updateUserStatus(user.id, status);
                  }
                  _fetch();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data user berhasil diperbarui')));
                } on DioException catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.response?.data['message']?.toString() ?? 'Gagal memperbarui user')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola User')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: AppColors.accentYellow,
        child: const Icon(Icons.person_add_alt_1, color: Colors.black87),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(hintText: 'Cari nama / email...', prefixIcon: Icon(Icons.search)),
              onSubmitted: (_) => _fetch(),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _filterChip('Semua', null),
                _filterChip('Aktif', 'active'),
                _filterChip('Suspend', 'suspended'),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetch,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _users.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        final user = _users[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.cardGrey,
                            child: Icon(user.isAdmin ? Icons.badge_outlined : Icons.person_outline, color: AppColors.textMuted),
                          ),
                          title: Text(user.name),
                          subtitle: Text('${user.email} • ${user.isAdmin ? 'Admin/Teknisi' : 'User'}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: user.isSuspended ? AppColors.accentRed.withOpacity(0.15) : AppColors.accentGreen.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  user.isSuspended ? 'Suspend' : 'Aktif',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: user.isSuspended ? AppColors.accentRed : AppColors.accentGreen,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: 'Edit User',
                                onPressed: () => _showEditDialog(user),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final selected = _statusFilter == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        selectedColor: AppColors.accentYellow,
        onSelected: (_) {
          setState(() => _statusFilter = value);
          _fetch();
        },
      ),
    );
  }
}