import 'dart:io';
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:universal_html/html.dart' as html; 
import '../../models/loan_model.dart';
import '../../services/api_services.dart';
import '../../theme/app_theme.dart';

class ScanResultScreen extends StatefulWidget {
  final LoanModel loan;
  const ScanResultScreen({super.key, required this.loan});

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  final _api = ApiService();
  late LoanModel _loan;
  bool _loading = false;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _loan = widget.loan;
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';


  Future<void> _checkout() async {
    setState(() => _loading = true);
    try {
      final res = await _api.checkoutLoan(_loan.id);
      setState(() => _loan = LoanModel.fromJson(res.data['loan']));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Barang berhasil diserahkan ke peminjam')));
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Gagal memproses serah terima';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

 
  Future<void> _showReturnModal() async {
    String condition = 'good';
    final notesCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cek Kondisi Barang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Pilih kondisi barang saat dikembalikan', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 16),

                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Bagus'),
                    value: 'good',
                    groupValue: condition,
                    activeColor: AppColors.accentGreen,
                    onChanged: (v) => setModalState(() => condition = v!),
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Rusak Ringan'),
                    value: 'slightly_damaged',
                    groupValue: condition,
                    activeColor: AppColors.accentYellow,
                    onChanged: (v) => setModalState(() => condition = v!),
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Rusak Berat'),
                    value: 'severely_damaged',
                    groupValue: condition,
                    activeColor: AppColors.accentRed,
                    onChanged: (v) => setModalState(() => condition = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Catatan tambahan (opsional)'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _submitReturn(condition, notesCtrl.text.trim());
                      },
                      child: const Text('Konfirmasi Pengembalian'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitReturn(String condition, String notes) async {
    setState(() => _loading = true);
    try {
      final res = await _api.returnLoan(_loan.id, condition, notes.isEmpty ? null : notes);
      setState(() => _loan = LoanModel.fromJson(res.data['loan']));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengembalian berhasil dicatat, stok telah diperbarui')));
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Gagal memproses pengembalian';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Tombol download PDF formulir yang sudah disesuaikan untuk Web (Edge/Chrome) & Mobile
  Future<void> _downloadPdf() async {
  print("DEBUG: Tombol download diklik, mulai proses...");
  setState(() => _downloading = true);
  
  try {
    print("DEBUG: Menghubungi endpoint API /loans/${_loan.id}/pdf ...");
    final res = await _api.downloadPdf(_loan.id);
    
    print("DEBUG: Respon dari server berhasil diterima! Status: ${res.statusCode}");

    if (res.data == null) {
      throw Exception('Server mengembalikan data kosong (null)');
    }

    if (kIsWeb) {
      print("DEBUG: Memproses file blob untuk Web (Edge)...");
      final blob = html.Blob([res.data], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      
      html.AnchorElement(href: url)
        ..setAttribute('download', 'formulir-${_loan.loanCode}.pdf')
        ..click();
      
      html.Url.revokeObjectUrl(url);
      print("DEBUG: Perintah download browser web selesai dipicu.");
    } else {
      print("DEBUG: Memproses penyimpanan file untuk Mobile/Desktop...");
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/formulir-${_loan.loanCode}.pdf');
      await file.writeAsBytes(res.data);
      await OpenFilex.open(file.path);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Formulir PDF berhasil diunduh!')),
      );
    }
  } catch (e, stacktrace) {
    print("DEBUG ERROR TERJADI: $e");
    print("DEBUG STACKTRACE: $stacktrace");

    String errorMsg = e.toString();
    if (e is DioException) {
      errorMsg = "DioError [Type: ${e.type}]: ${e.message}";
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout) {
        errorMsg = "Koneksi ke server timeout (terlalu lama merespons).";
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg, maxLines: 5),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _downloading = false);
      print("DEBUG: State _downloading dikembalikan ke false.");
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Scan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_loan.item?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _row('Kode', _loan.loanCode),
                    _row('Peminjam', _loan.user?.name ?? '-'),
                    _row('Waktu Mulai', _loan.startTime != null ? _fmt(_loan.startTime!) : '-'),
                    _row('Waktu Selesai', _loan.endTime != null ? _fmt(_loan.endTime!) : '-'),
                    _row('Tujuan', _loan.purpose),
                    _row('Status', _loan.statusLabel),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (_loan.status == 'approved')
              ElevatedButton.icon(
                onPressed: _loading ? null : _checkout,
                icon: const Icon(Icons.handshake_outlined),
                label: Text(_loading ? 'Memproses...' : 'Serahkan Barang'),
              ),

            if (_loan.status == 'on_loan') ...[
              ElevatedButton.icon(
                onPressed: _loading ? null : _showReturnModal,
                icon: const Icon(Icons.assignment_return_outlined),
                label: const Text('Proses Pengembalian'),
              ),
              const SizedBox(height: 12),
            ],

            if (_loan.status == 'returned') ...[
              const Center(child: Text('Peminjaman ini sudah selesai / dikembalikan.')),
              const SizedBox(height: 12),
            ],

            // Tombol download PDF aktif setelah QR berhasil di-scan (on_loan / returned)
            if (_loan.status == 'on_loan' || _loan.status == 'returned')
              OutlinedButton.icon(
                onPressed: _downloading ? null : _downloadPdf,
                icon: const Icon(Icons.download),
                label: Text(_downloading ? 'Mengunduh...' : 'Download Formulir PDF'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}