import 'package:flutter/material.dart';
import '../../../models/loan_model.dart';
import '../../../services/api_services.dart';
import '../../../theme/app_theme.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _api = ApiService();
  List<LoanModel> _loans = [];
  bool _loading = true;
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getLoans(status: _statusFilter);
      final list = (res.data['data'] as List).map((e) => LoanModel.fromJson(e)).toList();
      setState(() => _loans = list);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat laporan')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan & Riwayat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String?>(
              value: _statusFilter,
              decoration: const InputDecoration(labelText: 'Filter status'),
              items: const [
                DropdownMenuItem(value: null, child: Text('Semua Status')),
                DropdownMenuItem(value: 'pending', child: Text('Menunggu')),
                DropdownMenuItem(value: 'approved', child: Text('Disetujui')),
                DropdownMenuItem(value: 'on_loan', child: Text('Sedang Dipinjam')),
                DropdownMenuItem(value: 'returned', child: Text('Selesai')),
                DropdownMenuItem(value: 'rejected', child: Text('Ditolak')),
              ],
              onChanged: (v) {
                setState(() => _statusFilter = v);
                _fetch();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Kode')),
                        DataColumn(label: Text('Peminjam')),
                        DataColumn(label: Text('Item')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Kondisi Kembali')),
                      ],
                      rows: _loans
                          .map((l) => DataRow(cells: [
                                DataCell(Text(l.loanCode)),
                                DataCell(Text(l.user?.name ?? '-')),
                                DataCell(Text(l.item?.name ?? '-')),
                                DataCell(Text(l.statusLabel)),
                                DataCell(Text(l.returnCondition ?? '-')),
                              ]))
                          .toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}