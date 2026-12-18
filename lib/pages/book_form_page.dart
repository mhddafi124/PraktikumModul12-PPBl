import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/book_cubit.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;
  const BookFormPage({super.key, this.book});
  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  UploadFile? _cover;
  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _fields = {
      'judul': TextEditingController(text: b?.judul),
      'penulis': TextEditingController(text: b?.penulis),
      'penerbit': TextEditingController(text: b?.penerbit),
      'tahun_terbit': TextEditingController(text: b?.tahunTerbit.toString()),
      'stok': TextEditingController(text: b?.stok.toString()),
    };
  }

  @override
  void dispose() {
    for (final controller in _fields.values) { controller.dispose(); }
    super.dispose();
  }

  Future<void> _pickCover() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null || !mounted) return;
    final f = result.files.single;
    if (!['jpg', 'jpeg', 'png'].contains(fileExtension(f.name))) {
      showMessage('Format sampul hanya JPG, JPEG, atau PNG', isError: true);
      return;
    }
    if (f.size > 2 * 1024 * 1024) {
      showMessage('Ukuran sampul maksimal 2 MB', isError: true);
      return;
    }
    if (f.bytes == null) {
      showMessage('Sampul tidak dapat dibaca', isError: true);
      return;
    }
    setState(() => _cover = UploadFile(name: f.name, bytes: f.bytes!));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final fields = _fields.map((k, v) => MapEntry(k, v.text.trim()));
    final ok = await context.read<BookCubit>().save(
      fields, id: widget.book?.id, cover: _cover);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<BookCubit>().state.loading;
    const labels = {'judul':'Judul', 'penulis':'Penulis',
      'penerbit':'Penerbit', 'tahun_terbit':'Tahun terbit', 'stok':'Stok'};
    return Scaffold(
      appBar: AppBar(title: Text(widget.book == null ? 'Tambah Buku' : 'Ubah Buku')),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20),
          children: [
            for (final e in _fields.entries) Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: TextFormField(controller: e.value,
                decoration: InputDecoration(labelText: labels[e.key]),
                keyboardType: ['stok','tahun_terbit'].contains(e.key)
                    ? TextInputType.number : TextInputType.text,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Wajib diisi';
                  if (['stok','tahun_terbit'].contains(e.key)) {
                    final n = int.tryParse(value);
                    if (n == null || n < 0 || (e.key == 'tahun_terbit' && n == 0)) {
                      return 'Masukkan angka yang valid';
                    }
                  }
                  return null;
                },
              ),
            ),
            if (_cover != null) Image.memory(_cover!.bytes, height: 180,
              errorBuilder: (_, __, ___) => const Text('Pratinjau tidak tersedia')),
            if (_cover == null && widget.book?.coverUrl != null)
              Image.network(widget.book!.coverUrl!, height: 180,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
            OutlinedButton.icon(onPressed: loading ? null : _pickCover,
              icon: const Icon(Icons.image_outlined),
              label: Text(_cover?.name ?? 'Pilih sampul (maksimal 2 MB)')),
            const SizedBox(height: 18),
            FilledButton(onPressed: loading ? null : _save,
              child: Text(loading ? 'Menyimpan...' : 'Simpan')),
          ],
        )),
      )),
    );
  }
}
