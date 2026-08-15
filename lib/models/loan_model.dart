import 'item_model.dart';
import 'user_model.dart';

class LoanModel {
  final int id;
  final String loanCode;
  final int userId;
  final int itemId;
  final int quantity;
  final String borrowDate;
  final String? returnDate;
  final String purpose;
  final String status;
  final String? returnCondition;
  final String? rejectionReason;
  final String? qrCodeToken;
  final UserModel? user;
  final ItemModel? item;

  LoanModel({
    required this.id,
    required this.loanCode,
    required this.userId,
    required this.itemId,
    required this.quantity,
    required this.borrowDate,
    this.returnDate,
    required this.purpose,
    required this.status,
    this.returnCondition,
    this.rejectionReason,
    this.qrCodeToken,
    this.user,
    this.item,
  });

  // Convert String tanggal dari API ke DateTime untuk UI
  DateTime? get startTime => DateTime.tryParse(borrowDate);
  DateTime? get endTime => returnDate != null ? DateTime.tryParse(returnDate!) : null;
  
  String get userName => user?.name ?? 'Peminjam';
  String get itemName => item?.name ?? 'Barang';

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Persetujuan';
      case 'approved':
      case 'disetujui':
        return 'Disetujui';
      case 'rejected':
      case 'ditolak':
        return 'Ditolak';
      case 'borrowed':
      case 'dipinjam':
        return 'Sedang Dipinjam';
      case 'returned':
      case 'dikembalikan':
        return 'Dikembalikan';
      default:
        return status;
    }
  }

  factory LoanModel.fromJson(Map<String, dynamic> json) {
    return LoanModel(
      id: json['id'] ?? 0,
      loanCode: json['loan_code'] ?? json['code'] ?? 'LN-${json['id'] ?? 0}',
      userId: json['user_id'] ?? 0,
      itemId: json['item_id'] ?? 0,
      quantity: json['quantity'] ?? json['jumlah'] ?? 1,
      borrowDate: json['borrow_date'] ?? json['start_time'] ?? json['tanggal_pinjam'] ?? '',
      returnDate: json['return_date'] ?? json['end_time'] ?? json['tanggal_kembali'],
      purpose: json['purpose'] ?? json['tujuan'] ?? '-',
      status: json['status'] ?? 'pending',
      returnCondition: json['return_condition'] ?? json['kondisi_kembali'],
      rejectionReason: json['rejection_reason'] ?? json['alasan_penolakan'],
      qrCodeToken: json['qr_code_token'] ?? json['qr_token'] ?? json['qr_code'],
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      item: json['item'] != null ? ItemModel.fromJson(json['item']) : null,
    );
  }
}