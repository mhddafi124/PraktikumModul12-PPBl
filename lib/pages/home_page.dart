import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'loan_page.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final books = context.watch<BookCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('SiPustaka'), actions: [
        if (auth.isLoggedIn) IconButton(tooltip: 'Peminjaman saya',
          icon: const Icon(Icons.history), onPressed: () {
            context.read<LoanCubit>().load(auth.user!.id);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const LoanPage()));
          }),
        if (!auth.isLoggedIn) TextButton(onPressed: auth.isChecking ? null : () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
          child: const Text('Login')),
        if (auth.isLoggedIn) IconButton(tooltip: 'Logout', icon: const Icon(Icons.logout),
          onPressed: auth.isLoading ? null : () => context.read<AuthCubit>().logout()),
      ]),
      floatingActionButton: auth.isLoggedIn ? FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookFormPage())),
        icon: const Icon(Icons.add), label: const Text('Tambah Buku')) : null,
      body: RefreshIndicator(onRefresh: () => context.read<BookCubit>().load(),
        child: ListView(physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
            Container(padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFB462F5)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Halo, ${auth.user?.name ?? "Tamu"}', style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 25, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('Temukan buku dan kelola peminjaman.', style: TextStyle(color: Colors.white)),
              ])),
            const SizedBox(height: 20),
            Text('Daftar Buku', style: Theme.of(context).textTheme.titleLarge),
            if (books.loading) const LinearProgressIndicator(),
            if (books.error != null) ...[
              Text(books.error!, style: const TextStyle(color: Colors.red)),
              OutlinedButton(onPressed: () => context.read<BookCubit>().load(), child: const Text('Coba Lagi')),
            ],
            if (!books.loading && books.books.isEmpty && books.error == null)
              const Padding(padding: EdgeInsets.all(26), child: Center(child: Text('Belum ada buku.'))),
            for (final b in books.books) Card(
              child: ListTile(
                leading: b.coverUrl == null ? const Icon(Icons.menu_book, size: 42)
                  : Image.network(b.coverUrl!, width: 44, height: 62, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                title: Text(b.judul),
                subtitle: Text('${b.penulis} • Stok: ${b.stok}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: books.loading ? null : () async {
                  final fresh = await context.read<BookCubit>().detail(b.id);
                  if (fresh != null && context.mounted) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailPage(book: fresh)));
                  }
                },
              )),
          ],
        ),
      ),
    );
  }
}
