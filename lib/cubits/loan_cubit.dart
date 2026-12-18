import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/loan.dart';
import '../services/api_service.dart';
import 'loan_state.dart';

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;
  int? _userId;
  LoanCubit(this.api) : super(const LoanState());

  void reset() {
    _userId = null;
    emit(const LoanState());
  }

  Future<void> load(int userId) async {
    _userId = userId;
    emit(const LoanState(loading: true));
    try {
      final loans = await api.getLoans();
      if (_userId != userId) return;
      emit(LoanState(loans: loans.where((l) => l.userId == userId).toList()));
    } catch (e) {
      if (_userId == userId) emit(LoanState(error: e.toString()));
    }
  }

  String _today() => DateTime.now().toIso8601String().split('T').first;

  Future<bool> borrow(int bookId, int userId) =>
      _mutate(() => api.createLoan(bookId, _today()), userId, 'Buku berhasil dipinjam');

  Future<bool> giveBack(Loan loan, int userId) =>
      _mutate(() => api.returnLoan(loan.id, _today()), userId, 'Buku dikembalikan');

  Future<bool> delete(Loan loan, int userId) =>
      _mutate(() => api.deleteLoan(loan.id), userId, 'Peminjaman dihapus');

  Future<bool> _mutate(Future<void> Function() action, int userId, String message) async {
    _userId = userId;
    emit(LoanState(loans: state.loans, loading: true));
    try {
      await action();
      final loans = await api.getLoans();
      if (_userId != userId) return false;
      emit(LoanState(loans: loans.where((l) => l.userId == userId).toList(), message: message));
      return true;
    } catch (e) {
      if (_userId == userId) emit(LoanState(loans: state.loans, error: e.toString()));
      return false;
    }
  }
}
