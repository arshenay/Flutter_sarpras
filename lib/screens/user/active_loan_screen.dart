import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../../models/loan_model.dart';
import '../../theme/app_theme.dart';

/// Halaman ini KHUSUS untuk role User (peminjam).
/// Tombol "Download Formulir PDF" SUDAH DIHAPUS dari sini - user tidak bisa
/// mengunduh formulir PDF sama sekali. Sebagai gantinya, halaman ini menampilkan
/// QR Code / Barcode besar di tengah layar yang berisi `qr_code_token` (jika sudah
/// disetujui admin) atau `loan_code` sebagai fallback, yang ditunjukkan langsung
/// ke Teknisi untuk proses scan.
///
/// Unduh formulir PDF tetap tersedia, tapi HANYA dari sisi Teknisi/Admin
/// (lihat `screens/admin/scan_result_screen.dart`) setelah QR berhasil di-scan.
class ActiveLoanScreen extends StatefulWidget {
  final LoanModel loan;
  const ActiveLoanScreen({super.key, required this.loan});

  @override
  State<ActiveLoanScreen> createState() => _ActiveLoanScreenState();
}

class _ActiveLoanScreenState extends State<ActiveLoanScreen> {
  // Toggle tampilan: true = QR Code (qr_flutter), false = Barcode linear (barcode_widget).
  // Dua-duanya dicontohkan sesuai permintaan; QR Code dipakai sebagai default
  // karena lebih umum dipakai untuk proses scan via kamera HP (mobile_scanner).
  bool _showQr = true;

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
    final loan = widget.loan;
    // Data yang di-encode ke QR/Barcode: qr_code_token jika sudah ada (status approved/on_loan/returned),
    // fallback ke loan_code (mis. saat status masih pending & token belum dibuat backend).
    final codeData = (loan.qrCodeToken != null && loan.qrCodeToken!.isNotEmpty) ? loan.qrCodeToken! : loan.loanCode;
    final canShowCode = loan.status == 'approved' || loan.status == 'on_loan' || loan.status == 'returned';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Peminjaman')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
              decoration: BoxDecoration(color: _statusColor(loan.status), borderRadius: BorderRadius.circular(20)),
              child: Text(loan.statusLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row('Kode Peminjaman', loan.loanCode),
                    _row('Barang / Ruangan', loan.item?.name ?? '-'),
                    _row('Waktu Mulai', _fmt(loan.startTime!)),
                    _row('Waktu Selesai', _fmt(loan.endTime!)),
                    _row('Tujuan', loan.purpose),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (loan.status == 'rejected') ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.accentRed.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Alasan Penolakan', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentRed)),
                    const SizedBox(height: 6),
                    Text(loan.rejectionReason ?? '-'),
                  ],
                ),
              ),
            ],

            if (loan.status == 'pending') ...[
              const Icon(Icons.hourglass_top, color: AppColors.accentYellow, size: 48),
              const SizedBox(height: 8),
              const Text('Menunggu persetujuan admin', textAlign: TextAlign.center),
            ],

            // QR Code / Barcode besar di tengah layar. TIDAK ADA tombol download di halaman ini.
            if (canShowCode) ...[
              Text(
                loan.status == 'returned' ? 'Kode Peminjaman (arsip)' : 'Tunjukkan kode ini ke Teknisi',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => setState(() => _showQr = !_showQr),
                icon: Icon(_showQr ? Icons.view_week_outlined : Icons.qr_code_2, size: 18),
                label: Text(_showQr ? 'Tampilkan sebagai Barcode' : 'Tampilkan sebagai QR Code'),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
                ),
                child: Center(
                  child: _showQr
                      // Contoh implementasi QR Code menggunakan package qr_flutter
                      ? QrImageView(
                          data: codeData,
                          version: QrVersions.auto,
                          size: 230,
                          backgroundColor: Colors.white,
                        )
                      // Contoh implementasi Barcode linear menggunakan package barcode_widget
                      : BarcodeWidget(
                          barcode: Barcode.code128(),
                          data: codeData,
                          width: double.infinity,
                          height: 120,
                          drawText: true,
                          style: const TextStyle(fontSize: 12),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                loan.status == 'approved'
                    ? 'Kode ini akan discan Teknisi saat serah terima barang.'
                    : loan.status == 'on_loan'
                        ? 'Barang sedang dipinjam. Tunjukkan kode ini lagi saat pengembalian.'
                        : 'Peminjaman telah selesai.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}