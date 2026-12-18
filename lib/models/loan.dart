import 'book.dart';

class Loan {
  final int id, bookId, userId;
  final String tanggalPinjam, status;
  final String? tanggalKembali;
  final Book? book;
  const Loan({required this.id, required this.bookId, required this.userId,
    required this.tanggalPinjam, required this.status,
    this.tanggalKembali, this.book});

  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
    id: int.parse('${json['id']}'),
    bookId: int.parse('${json['book_id']}'),
    userId: int.parse('${json['user_id']}'),
    tanggalPinjam: json['tanggal_pinjam']?.toString() ?? '',
    tanggalKembali: json['tanggal_kembali']?.toString(),
    status: json['status']?.toString() ?? '',
    book: json['book'] is Map<String, dynamic>
        ? Book.fromJson(json['book']) : null,
  );

  bool get returned => status.toLowerCase() == 'dikembalikan';
}
