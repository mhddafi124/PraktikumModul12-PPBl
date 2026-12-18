import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../models/loan.dart';

class LoanPage extends StatelessWidget {
  const LoanPage({super.key});
  Future<void> _delete(BuildContext context, Loan loan, int userId) async {
    final yes = await showDialog<bool>(context: context,
      builder: (c) => AlertDialog(title: const Text('Hapus Peminjaman?'),
        content: const Text('Data peminjaman akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ]));
    if (yes != true || !context.mounted) return;
    final books = context.read<BookCubit>();
    if (await context.read<LoanCubit>().delete(loan, userId)) await books.load();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    if (user == null) return const Scaffold(body: Center(child: Text('Silakan login.')));
    final state = context.watch<LoanCubit>().state;
    return Scaffold(appBar: AppBar(title: const Text('Peminjaman Saya')),
      body: RefreshIndicator(onRefresh: () => context.read<LoanCubit>().load(user.id),
        child: ListView(padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(), children: [
            if (state.loading) const LinearProgressIndicator(),
            if (state.error != null) Text(state.error!, style: const TextStyle(color: Colors.red)),
            if (state.loans.isEmpty && !state.loading && state.error == null)
              const Center(child: Padding(padding: EdgeInsets.all(32),
                child: Text('Belum ada peminjaman.'))),
            for (final l in state.loans) Card(child: Padding(
              padding: const EdgeInsets.all(14), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.book?.judul ?? 'Buku #${l.bookId}', style: Theme.of(context).textTheme.titleLarge),
                  Chip(label: Text(l.status)),
                  Text('Tanggal pinjam: ${l.tanggalPinjam}'),
                  Text('Tanggal kembali: ${l.tanggalKembali ?? "-"}'),
                  Wrap(spacing: 8, children: [
                    if (!l.returned) FilledButton(onPressed: state.loading ? null : () async {
                      final books = context.read<BookCubit>();
                      if (await context.read<LoanCubit>().giveBack(l, user.id)) await books.load();
                    }, child: const Text('Dikembalikan')),
                    TextButton(onPressed: state.loading ? null : () => _delete(context,l,user.id),
                      child: const Text('Hapus')),
                  ]),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
