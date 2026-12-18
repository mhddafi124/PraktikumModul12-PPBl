import '../models/book.dart';

class BookState {
  final List<Book> books;
  final bool loading;
  final String? error, message;
  const BookState({this.books = const [], this.loading = false,
    this.error, this.message});
}
