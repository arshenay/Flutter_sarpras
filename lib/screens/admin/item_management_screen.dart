import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/item_model.dart';
import '../../services/api_services.dart';
import '../../theme/app_theme.dart';

class ItemManagementScreen extends StatefulWidget {
  const ItemManagementScreen({super.key});

  @override
  State<ItemManagementScreen> createState() => _ItemManagementScreenState();
}

class _ItemManagementScreenState extends State<ItemManagementScreen> {
  final _api = ApiService();
  List<ItemModel> _items = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getItems(
        search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      );
      final list = (res.data['data'] as List).map((e) => ItemModel.fromJson(e)).toList();
      setState(() => _items = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data item')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Pick Image kompatibel dengan Web & Mobile
  Future<XFile?> _pickImage() async {
    return await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
  }

  // --- DIALOG HAPUS BARANG ---
  Future<void> _confirmDelete(ItemModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: Text('Apakah kamu yakin ingin menghapus "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deleteItem(item.id);
        _fetch();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Barang berhasil dihapus')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menghapus barang')),
          );
        }
      }
    }
  }

  // --- DIALOG TAMBAH BARANG ---
  Future<void> _showAddDialog() async {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '1');
    final descCtrl = TextEditingController();
    String type = 'barang';
    XFile? selectedXFile;
    Uint8List? selectedImageBytes;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Barang'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final xfile = await _pickImage();
                    if (xfile != null) {
                      final bytes = await xfile.readAsBytes();
                      setDialogState(() {
                        selectedXFile = xfile;
                        selectedImageBytes = bytes;
                      });
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.cardGrey,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: selectedImageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(selectedImageBytes!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, color: AppColors.textMuted, size: 30),
                              SizedBox(height: 8),
                              Text('Tap untuk pilih gambar', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama item')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Tipe'),
                  items: const [
                    DropdownMenuItem(value: 'barang', child: Text('Barang')),
                    DropdownMenuItem(value: 'ruangan', child: Text('Ruangan')),
                  ],
                  onChanged: (v) => setDialogState(() => type = v!),
                ),
                const SizedBox(height: 8),
                TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Kategori')),
                const SizedBox(height: 8),
                TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: isSaving ? null : () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      setDialogState(() => isSaving = true);
                      try {
                        await _api.createItem(
                          name: nameCtrl.text.trim(),
                          type: type,
                          category: categoryCtrl.text.trim().isEmpty ? null : categoryCtrl.text.trim(),
                          stock: int.tryParse(stockCtrl.text.trim()) ?? 1,
                          condition: 'good',
                          description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                          imageFile: selectedXFile,
                        );
                        _fetch();
                        if (mounted) Navigator.pop(ctx);
                      } on DioException catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.response?.data['message']?.toString() ?? 'Gagal menambah item')),
                          );
                        }
                      }
                    },
              child: isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // --- DIALOG EDIT BARANG ---
  Future<void> _showEditDialog(ItemModel item) async {
    final nameCtrl = TextEditingController(text: item.name);
    final categoryCtrl = TextEditingController(text: item.category ?? '');
    final stockCtrl = TextEditingController(text: item.stock.toString());
    final descCtrl = TextEditingController(text: item.description ?? '');
    String conditionStatus = item.conditionStatus;
    bool isActive = item.isActive;
    XFile? newXFile;
    Uint8List? newImageBytes;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Barang'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final xfile = await _pickImage();
                    if (xfile != null) {
                      final bytes = await xfile.readAsBytes();
                      setDialogState(() {
                        newXFile = xfile;
                        newImageBytes = bytes;
                      });
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.cardGrey,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: newImageBytes != null
                          ? Image.memory(newImageBytes!, fit: BoxFit.cover)
                          : (item.imageUrl != null && item.imageUrl!.isNotEmpty) 
                            ? Image.network(
                                item.imageUrl!, 
                                fit: BoxFit.cover, 
                                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.red),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, color: AppColors.textMuted, size: 30),
                                  SizedBox(height: 8),
                                  Text('Tap untuk ubah gambar', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                ],
                              ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama item')),
                const SizedBox(height: 8),
                TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Kategori')),
                const SizedBox(height: 8),
                TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: conditionStatus,
                  decoration: const InputDecoration(labelText: 'Kondisi'),
                  items: const [
                    DropdownMenuItem(value: 'good', child: Text('Bagus')),
                    DropdownMenuItem(value: 'damaged', child: Text('Rusak')),
                  ],
                  onChanged: (v) => setDialogState(() => conditionStatus = v!),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktif / Tersedia'),
                  value: isActive,
                  onChanged: (v) => setDialogState(() => isActive = v),
                ),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: isSaving ? null : () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setDialogState(() => isSaving = true);
                      try {
                        await _api.updateItem(
                          id: item.id,
                          name: nameCtrl.text.trim(),
                          code: item.code,
                          type: item.type,
                          category: categoryCtrl.text.trim().isEmpty ? null : categoryCtrl.text.trim(),
                          stock: int.tryParse(stockCtrl.text.trim()) ?? item.stock,
                          condition: conditionStatus,
                          isActive: isActive,
                          description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                          imageFile: newXFile,
                        );
                        _fetch();
                        if (mounted) Navigator.pop(ctx);
                      } on DioException catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.response?.data['message']?.toString() ?? 'Gagal memperbarui item')),
                          );
                        }
                      }
                    },
              child: isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Barang'),
        automaticallyImplyLeading: true, // Otomatis memunculkan tombol Back jika di-push dari Dashboard
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: AppColors.accentYellow,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(hintText: 'Cari barang...', prefixIcon: Icon(Icons.search)),
              onSubmitted: (_) => _fetch(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetch,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        final item = _items[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.cardGrey,
                              borderRadius: BorderRadius.circular(8),
                              image: item.imageUrl != null
                                  ? DecorationImage(image: NetworkImage(item.imageUrl!), fit: BoxFit.cover)
                                  : null,
                            ),
                            child: item.imageUrl == null
                                ? Icon(item.type == 'barang' ? Icons.inventory_2_outlined : Icons.meeting_room_outlined, color: AppColors.textMuted)
                                : null,
                          ),
                          title: Text(item.name),
                          subtitle: Text('${item.code} • ${item.category ?? '-'} • Stok: ${item.availableStock}/${item.stock}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _showEditDialog(item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                onPressed: () => _confirmDelete(item),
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
}