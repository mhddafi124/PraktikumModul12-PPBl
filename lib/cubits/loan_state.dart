import '../models/loan.dart';

class LoanState {
  final List<Loan> loans;
  final bool loading;
  final String? error, message;
  const LoanState({this.loans = const [], this.loading = false,
    this.error, this.message});
}
