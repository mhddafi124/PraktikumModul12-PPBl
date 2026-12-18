import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../models/book.dart';
import 'book_form_page.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final state = context.watch<BookCubit>().state;
    final matches = state.books.where((b) => b.id == book.id);
    final current = matches.isEmpty ? book : matches.first;
    final loanBusy = context.watch<LoanCubit>().state.loading;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku'), actions: [
        if (auth.isLoggedIn) IconButton(icon: const Icon(Icons.edit_outlined),
          onPressed: state.loading ? null : () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => BookFormPage(book: current)))),
        if (auth.isLoggedIn) IconButton(icon: const Icon(Icons.delete_outline),
          onPressed: state.loading ? null : () async {
            final yes = await showDialog<bool>(context: context,
              builder: (c) => AlertDialog(title: const Text('Hapus Buku?'),
                content: Text('Hapus "${current.judul}"?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                  FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
                ]));
            if (yes != true || !context.mounted) return;
            final ok = await context.read<BookCubit>().delete(current.id);
            if (ok && context.mounted) Navigator.pop(context);
          }),
      ]),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (current.coverUrl != null)
            ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(
              current.coverUrl!, height: 240, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 90)))
          else const Icon(Icons.menu_book_rounded, size: 120, color: Color(0xFF6C63FF)),
          const SizedBox(height: 20),
          Text(current.judul, style: Theme.of(context).textTheme.headlineSmall),
          ListTile(title: const Text('Penulis'), subtitle: Text(current.penulis)),
          ListTile(title: const Text('Penerbit'), subtitle: Text(current.penerbit)),
          ListTile(title: const Text('Tahun terbit'), subtitle: Text('${current.tahunTerbit}')),
          ListTile(title: const Text('Stok'), subtitle: Text('${current.stok} buku')),
          if (auth.user != null) FilledButton.icon(
            onPressed: state.loading || loanBusy || current.stok <= 0 ? null : () async {
              final loans = context.read<LoanCubit>();
              final books = context.read<BookCubit>();
              if (await loans.borrow(current.id, auth.user!.id)) await books.load();
            },
            icon: const Icon(Icons.library_add),
            label: const Text('Pinjam Buku')),
          if (!auth.isLoggedIn) const Text('Login untuk meminjam buku.'),
        ]),
      )),
    );
  }
}
