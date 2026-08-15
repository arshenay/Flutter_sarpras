import 'package:flutter/material.dart';
import '../../../models/loan_model.dart';
import '../../../services/api_services.dart';
import '../../../theme/app_theme.dart';
import 'active_loan_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _api = ApiService();
  List<LoanModel> _loans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getLoans();
      final list = (res.data['data'] as List).map((e) => LoanModel.fromJson(e)).toList();
      setState(() => _loans = list);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat riwayat')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.accentYellow;
      case 'approved':
      case 'on_loan':
        return AppColors.accentGreen;
      case 'rejected':
        return AppColors.accentRed;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi & Riwayat')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loans.isEmpty
              ? const Center(child: Text('Belum ada riwayat peminjaman'))
              : RefreshIndicator(
                  onRefresh: _fetch,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _loans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final loan = _loans[i];
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ActiveLoanScreen(loan: loan)),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(loan.item?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(loan.loanCode, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                    if (loan.status == 'rejected')
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text('Alasan: ${loan.rejectionReason ?? '-'}',
                                            style: const TextStyle(fontSize: 12, color: AppColors.accentRed)),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: _statusColor(loan.status), borderRadius: BorderRadius.circular(8)),
                                child: Text(loan.statusLabel, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}