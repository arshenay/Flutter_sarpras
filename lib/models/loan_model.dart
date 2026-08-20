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
      id: int.tryParse(json['id'].toString()) ?? 0,
      loanCode: json['loan_code']?.toString() ?? json['code']?.toString() ?? 'LN-${json['id'] ?? 0}',
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      itemId: int.tryParse(json['item_id'].toString()) ?? 0,
      quantity: int.tryParse(json['quantity'].toString()) ?? int.tryParse(json['jumlah'].toString()) ?? 1,
      borrowDate: json['borrow_date']?.toString() ?? json['start_time']?.toString() ?? json['tanggal_pinjam']?.toString() ?? '',
      returnDate: json['return_date']?.toString() ?? json['end_time']?.toString() ?? json['tanggal_kembali']?.toString(),
      purpose: json['purpose']?.toString() ?? json['tujuan']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'pending',
      returnCondition: json['return_condition']?.toString() ?? json['kondisi_kembali']?.toString(),
      rejectionReason: json['rejection_reason']?.toString() ?? json['alasan_penolakan']?.toString(),
      qrCodeToken: json['qr_code_token']?.toString() ?? json['qr_token']?.toString() ?? json['qr_code']?.toString(),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      item: json['item'] != null ? ItemModel.fromJson(json['item']) : null,
    );
  }
}