import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../models/item_model.dart';
import '../../../services/api_services.dart';
import '../../../theme/app_theme.dart';
import 'active_loan_screen.dart';
import '../../../models/loan_model.dart';

class BorrowFormScreen extends StatefulWidget {
  final ItemModel item;
  const BorrowFormScreen({super.key, required this.item});

  @override
  State<BorrowFormScreen> createState() => _BorrowFormScreenState();
}

class _BorrowFormScreenState extends State<BorrowFormScreen> {
  final _api = ApiService();
  final _purposeCtrl = TextEditingController();
  DateTime? _startDate;
  TimeOfDay? _startTime;
  DateTime? _endDate;
  TimeOfDay? _endTime;
  bool _submitting = false;

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => isStart ? _startDate = picked : _endDate = picked);
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() => isStart ? _startTime = picked : _endTime = picked);
    }
  }

  DateTime? _combine(DateTime? d, TimeOfDay? t) {
    if (d == null || t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _submit() async {
    final start = _combine(_startDate, _startTime);
    final end = _combine(_endDate, _endTime);

    if (start == null || end == null || _purposeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi tanggal, jam, dan tujuan peminjaman')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await _api.createLoan(
        itemId: widget.item.id,
        startTime: start,
        endTime: end,
        purpose: _purposeCtrl.text.trim(),
      );
      final loan = LoanModel.fromJson(res.data['loan']);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ActiveLoanScreen(loan: loan)));
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ??
          (e.response?.data['errors']?.values?.first?.first) ??
          'Gagal mengajukan peminjaman';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ajukan Peminjaman: ${widget.item.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Item', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(widget.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),

            _dateTimeTile(
              label: 'Tanggal & Jam Mulai',
              date: _startDate,
              time: _startTime,
              onPickDate: () => _pickDate(isStart: true),
              onPickTime: () => _pickTime(isStart: true),
            ),
            const SizedBox(height: 12),
            _dateTimeTile(
              label: 'Tanggal & Jam Selesai',
              date: _endDate,
              time: _endTime,
              onPickDate: () => _pickDate(isStart: false),
              onPickTime: () => _pickTime(isStart: false),
            ),
            const SizedBox(height: 20),

            Text('Tujuan Peminjaman', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _purposeCtrl,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Contoh: Presentasi tugas kelompok kelas XII RPL 1'),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Kirim Pengajuan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateTimeTile({
    required String label,
    required DateTime? date,
    required TimeOfDay? time,
    required VoidCallback onPickDate,
    required VoidCallback onPickTime,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPickDate,
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(date == null ? 'Pilih tanggal' : '${date.day}/${date.month}/${date.year}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPickTime,
                icon: const Icon(Icons.access_time, size: 16),
                label: Text(time == null ? 'Pilih jam' : time.format(context)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}