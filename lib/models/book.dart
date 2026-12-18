import '../config/api_config.dart';

class Book {
  final int id, tahunTerbit, stok;
  final String judul, penulis, penerbit;
  final String? coverUrl;
  const Book({required this.id, required this.judul, required this.penulis,
    required this.penerbit, required this.tahunTerbit, required this.stok,
    this.coverUrl});

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id: int.parse(json['id'].toString()),
    judul: json['judul']?.toString() ?? '',
    penulis: json['penulis']?.toString() ?? '',
    penerbit: json['penerbit']?.toString() ?? '',
    tahunTerbit: int.tryParse('${json['tahun_terbit']}') ?? 0,
    stok: int.tryParse('${json['stok']}') ?? 0,
    coverUrl: json['cover_url'] != null
        ? '${ApiConfig.baseUrl}/books/${json['id']}/cover'
        : null,
  );
}
