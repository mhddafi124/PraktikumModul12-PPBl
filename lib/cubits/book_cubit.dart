import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

class BookCubit extends Cubit<BookState> {
  final ApiService api;
  BookCubit(this.api) : super(const BookState());

  Future<void> load() async {
    emit(BookState(books: state.books, loading: true));
    try {
      final books = await api.getBooks();
      emit(BookState(books: books));
    } catch (e) {
      emit(BookState(books: state.books, error: e.toString()));
    }
  }

  Future<Book?> detail(int id) async {
    emit(BookState(books: state.books, loading: true));
    try {
      final book = await api.getBook(id);
      emit(BookState(books: [
        for (final old in state.books) old.id == id ? book : old,
      ]));
      return book;
    } catch (e) {
      emit(BookState(books: state.books, error: e.toString()));
      return null;
    }
  }

  Future<bool> save(Map<String, String> fields, {int? id, UploadFile? cover}) =>
      _mutate(() => api.saveBook(fields, id: id, cover: cover),
        id == null ? 'Buku berhasil ditambahkan' : 'Buku berhasil diubah');

  Future<bool> delete(int id) =>
      _mutate(() => api.deleteBook(id), 'Buku berhasil dihapus');

  Future<bool> _mutate(Future<void> Function() action, String message) async {
    emit(BookState(books: state.books, loading: true));
    try {
      await action();
      final books = await api.getBooks();
      emit(BookState(books: books, message: message));
      return true;
    } catch (e) {
      emit(BookState(books: state.books, error: e.toString()));
      return false;
    }
  }
}
