import 'package:flutter_test/flutter_test.dart';
import 'package:sipustaka_mobile_707012400038/models/book.dart';
import 'package:sipustaka_mobile_707012400038/models/loan.dart';

void main() {
  test('Mapping data buku dan peminjaman', () {
    final book = Book.fromJson({'id': 1, 'judul': 'Flutter', 'penulis': 'Budi',
      'penerbit': 'Tel-U', 'tahun_terbit': '2026', 'stok': '3'});
    final loan = Loan.fromJson({'id': 2, 'book_id': 1, 'user_id': 4,
      'tanggal_pinjam': '2026-12-17', 'status': 'Dikembalikan'});
    expect(book.stok, 3);
    expect(loan.bookId, book.id);
    expect(loan.returned, isTrue);
  });
}
