import 'package:flutter/material.dart';
import '../../../models/item_model.dart';
import '../../../services/api_services.dart';
import '../../../theme/app_theme.dart';
import 'borrow_form_screen.dart';

const String kBaseUrl = 'http://192.168.1.25:8000/api'; 

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  List<ItemModel> _items = [];
  bool _loading = true;
  String _type = 'barang'; // 'barang' | 'ruangan'
  String? _category;

  final Map<String, List<String>> _categories = {
    'barang': ['Elektronik', 'ATK', 'Lainnya'],
    'ruangan': ['Ruang Kelas', 'Tempat'],
  };

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getItems(
        type: _type,
        category: _category,
        search:
            _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      );
      final list =
          (res.data['data'] as List).map((e) => ItemModel.fromJson(e)).toList();
      setState(() => _items = list);
    } catch (e) {
      debugPrint('ERROR API: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data item')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        title: Text(
          _type == 'barang' ? 'Daftar Barang' : 'Daftar Ruangan',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          // Header Search Bar
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Cari nama atau kode...',
                        hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                        prefixIcon:
                            Icon(Icons.search, size: 20, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (_) => _fetchItems(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    setState(() {
                      _type = _type == 'barang' ? 'ruangan' : 'barang';
                      _category = null;
                    });
                    _fetchItems();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _type == 'barang'
                              ? Icons.meeting_room
                              : Icons.inventory_2,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _type == 'barang' ? 'Ruangan' : 'Barang',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter Kategori Chips
          Container(
            height: 50,
            color: Colors.white,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _CategoryChip(
                  label: 'Semua',
                  selected: _category == null,
                  onTap: () {
                    setState(() => _category = null);
                    _fetchItems();
                  },
                ),
                ...(_categories[_type] ?? []).map((c) => _CategoryChip(
                      label: c,
                      selected: _category == c,
                      onTap: () {
                        setState(() => _category = c);
                        _fetchItems();
                      },
                    )),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

          // Grid Catalog Items (Responsif Web & Mobile)
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined,
                                size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                              'Tidak ada ${_type == 'barang' ? 'barang' : 'ruangan'} ditemukan',
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final double screenWidth = constraints.maxWidth;
                          final bool isWebDesktop = screenWidth > 600;

                          // Jika di Web/Desktop ratio dibuat lebih lebar (1.35)
                          // Jika di HP ratio dibuat memanjang (0.75)
                          final double aspectRatio = isWebDesktop ? 1.35 : 0.75;
                          final int crossCount = screenWidth > 900 ? 3 : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: aspectRatio,
                            ),
                            itemCount: _items.length,
                            itemBuilder: (context, i) => _ItemCard(
                              item: _items[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BorrowFormScreen(item: _items[i]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? AppColors.primary : const Color(0xFF64748B),
          ),
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.accentYellow,
        backgroundColor: const Color(0xFFF1F5F9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onTap;

  const _ItemCard({required this.item, required this.onTap});

String? _getFormattedImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    
    // Ganti kata 'public/' menjadi kosong jika ada
    String cleanUrl = url.replaceAll('public/', '');
    
    const String domain = 'http://127.0.0.1:8000';
    final String path = cleanUrl.startsWith('/') ? cleanUrl : '/$cleanUrl';
    
    // Pastikan selalu ada kata /storage/ di depannya
    if (!path.startsWith('/storage/')) {
      return '$domain/storage$path';
    }
    
    return '$domain$path';
  }

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = item.isAvailable;
    final String? imageUrl = _getFormattedImageUrl(item.imageUrl);

    debugPrint('--- [DEBUG IMAGE] Name: ${item.name} | Raw URL: ${item.imageUrl} | Formatted URL: $imageUrl ---');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isAvailable ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar / Placeholder
              Stack(
                children: [
                  ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Container(
          height: 110,
          width: double.infinity,
          color: const Color(0xFFF8FAFC),
          child: imageUrl != null
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Jika gambar gagal dimuat (misal: 404 / CORS), tampilkan icon
                    return _buildPlaceholderIcon();
                  },
                )
              : _buildPlaceholderIcon(),
        ),
      ),
                  // Badge Kategori
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.category ?? item.type.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),

              // Detail Item
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kode: ${item.code}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, color: Color(0xFF94A3B8)),
                      ),

                      const Spacer(),

                      // Status Ketersediaan
                      Row(
                        children: [
                          Icon(
                            isAvailable ? Icons.check_circle : Icons.cancel,
                            size: 12,
                            color: isAvailable
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              isAvailable ? 'Tersedia' : 'Dipinjam / Habis',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isAvailable
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFEF4444),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Tombol Pinjam
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          onPressed: isAvailable ? onTap : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAvailable
                                ? AppColors.primary
                                : Colors.grey.shade300,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(
                            isAvailable ? 'Pinjam' : 'Tidak Tersedia',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            item.type == 'barang'
                ? Icons.inventory_2_outlined
                : Icons.meeting_room_outlined,
            size: 32,
            color: const Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 2),
          const Text(
            'Tanpa Gambar',
            style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }
}