import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../models/loan_model.dart';
import '../../services/api_services.dart';
import '../../../theme/app_theme.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  final _api = ApiService();
  List<LoanModel> _loans = [];
  bool _loading = true;
  String _filter = 'pending';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getLoans(status: _filter);
      final list = (res.data['data'] as List).map((e) => LoanModel.fromJson(e)).toList();
      setState(() => _loans = list);
    } catch (e) {
      // Menampilkan error asli di console agar mudah dilacak
      debugPrint('ERROR FETCH LOANS: $e'); 
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _approve(LoanModel loan) async {
    try {
      await _api.approveLoan(loan.id);
      _fetch();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Peminjaman disetujui')));
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Gagal menyetujui';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
    }
  }

  Future<void> _showRejectDialog(LoanModel loan) async {
    final reasonCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Pengajuan?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Wajib isi alasan penolakan'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              try {
                await _api.rejectLoan(loan.id, reasonCtrl.text.trim());
                _fetch();
              } on DioException catch (e) {
                final msg = e.response?.data['message'] ?? 'Gagal menolak';
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
              }
            },
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aktivitas Peminjaman')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _chip('pending', 'Menunggu'),
                _chip('approved', 'Disetujui'),
                _chip('on_loan', 'Dipinjam'),
                _chip('returned', 'Selesai'),
                _chip('rejected', 'Ditolak'),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _loans.isEmpty
                    ? const Center(child: Text('Tidak ada data'))
                    : RefreshIndicator(
                        onRefresh: _fetch,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _loans.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final loan = _loans[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(loan.item?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text('Peminjam: ${loan.user?.name ?? '-'}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                  Text('Tujuan: ${loan.purpose}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                  if (loan.status == 'pending') ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => _showRejectDialog(loan),
                                            style: OutlinedButton.styleFrom(foregroundColor: AppColors.accentRed),
                                            child: const Text('Tolak'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => _approve(loan),
                                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentGreen, foregroundColor: Colors.white),
                                            child: const Text('Setuju'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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

  Widget _chip(String value, String label) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        selectedColor: AppColors.accentYellow,
        onSelected: (_) {
          setState(() => _filter = value);
          _fetch();
        },
      ),
    );
  }
}