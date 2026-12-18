import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/upload_file.dart';
import '../models/user.dart';

// ============================================================
// API SERVICE
// ============================================================
// Semua komunikasi dengan REST API Laravel ada di file ini.
//
// | Method | Endpoint             | Butuh token? |
// |--------|----------------------|--------------|
// | POST   | /auth/register       | Tidak        |
// | POST   | /auth/login          | Tidak        |
// | GET    | /auth/me             | Ya           |
// | POST   | /auth/logout         | Ya           |
//
// Tambah & ubah buku dikirim sebagai multipart/form-data
// (bukan JSON) agar bisa sekaligus membawa file.

/// Error yang dikirim ketika request ke API gagal.
class ApiException implements Exception {
  final String message;
  final int statusCode; // 0 artinya tidak bisa terhubung ke server

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  // ----------------------------------------------------------
  // 1. MENYIMPAN TOKEN (agar tetap login walau aplikasi ditutup)
  // ----------------------------------------------------------
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ----------------------------------------------------------
  // 2. FUNGSI BANTUAN
  // ----------------------------------------------------------

  /// Membuat URL lengkap, contoh: '/books' -> http://IP:8000/api/books
  Uri _url(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  /// Header yang dikirim di setiap request.
  /// Jika [withToken] true, token ditambahkan: `Authorization: Bearer <token>`
  Future<Map<String, String>> _headers({bool withToken = false}) async {
    final headers = {
      'Accept': 'application/json', // agar Laravel membalas dalam JSON
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Mengirim request lalu memeriksa hasilnya.
  /// - Status 200-299  -> kembalikan data JSON
  /// - Status lainnya  -> lempar ApiException berisi pesan error
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException(
        'Tidak bisa terhubung ke server.\n'
        'Pastikan Laravel berjalan di ${ApiConfig.baseUrl}',
        0,
      );
    }

    // Ubah teks JSON menjadi Map / List
    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      data = null;
    }

    // Berhasil
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    // Gagal: ambil pesan error dari Laravel
    String message = 'Terjadi kesalahan (kode ${response.statusCode})';
    if (data is Map && data['message'] == 'Unauthenticated.') {
      // 401 dari middleware auth:sanctum (token salah / sudah logout)
      message = 'Sesi login habis, silakan login ulang';
    } else if (data is Map && data['errors'] is Map) {
      // Error validasi 422, contoh: {"errors": {"title": ["..."]}}
      final errors = data['errors'] as Map;
      message = errors.values.map((e) => e is List && e.isNotEmpty ? e.first.toString() : e.toString()).join('\n');
    } else if (data is Map && data['message'] != null) {
      message = data['message'].toString();
    }
    throw ApiException(message, response.statusCode);
  }

  // ----------------------------------------------------------
  // 3. AUTENTIKASI
  // ----------------------------------------------------------
  Future<void> register(String name, String email, String password) async {
    await _send(() async => client.post(
          _url('/auth/register'),
          headers: await _headers(),
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        ));
  }

  Future<User> login(String email, String password) async {
    final data = await _send(() async => client.post(
          _url('/auth/login'),
          headers: await _headers(),
          body: jsonEncode({'email': email, 'password': password}),
        ));

    // Simpan token dari Laravel Sanctum
    await saveToken(data['access_token']);
    return User.fromJson(data['user']);
  }

  Future<User> getMe() async {
    final data = await _send(() async => client.get(
          _url('/auth/me'),
          headers: await _headers(withToken: true),
        ));
    return User.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await _send(() async => client.post(
            _url('/auth/logout'),
            headers: await _headers(withToken: true),
          ));
    } finally {
      // Token di HP tetap dihapus walaupun request gagal
      await removeToken();
    }
  }

  // Daftar buku bersifat publik. Mutasi buku/peminjaman memakai token.
  List<dynamic> _list(dynamic data) {
    final items = data is Map ? data['data'] : data;
    if (items is! List) throw ApiException('Format daftar API tidak sesuai', 0);
    return items;
  }

  Map<String, dynamic> _object(dynamic data) {
    final item = data is Map && data['data'] is Map ? data['data'] : data;
    if (item is! Map) throw ApiException('Format data API tidak sesuai', 0);
    return Map<String, dynamic>.from(item);
  }

  Future<List<Book>> getBooks() async {
    final data = await _send(() async => client.get(
      _url('/books'), headers: await _headers()));
    return _list(data).map((item) => Book.fromJson(_object(item))).toList();
  }

  Future<Book> getBook(int id) async {
    final data = await _send(() async => client.get(
      _url('/books/$id'), headers: await _headers()));
    return Book.fromJson(_object(data));
  }

  Future<void> saveBook(Map<String, String> fields,
      {int? id, UploadFile? cover}) async {
    await _send(() async {
      final request = http.MultipartRequest('POST',
        _url(id == null ? '/books' : '/books/$id'));
      final headers = await _headers(withToken: true);
      headers.remove('Content-Type');
      request.headers.addAll(headers);
      request.fields.addAll(fields);
      if (id != null) request.fields['_method'] = 'PATCH';
      if (cover != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'cover', cover.bytes, filename: cover.name));
      }
      return http.Response.fromStream(await client.send(request));
    });
  }

  Future<void> deleteBook(int id) async {
    await _send(() async => client.delete(
      _url('/books/$id'), headers: await _headers(withToken: true)));
  }

  Future<List<Loan>> getLoans() async {
    final data = await _send(() async => client.get(
      _url('/loans'), headers: await _headers(withToken: true)));
    return _list(data).map((item) => Loan.fromJson(_object(item))).toList();
  }

  Future<void> createLoan(int bookId, String date) async {
    await _send(() async => client.post(_url('/loans'),
      headers: await _headers(withToken: true),
      body: jsonEncode({'book_id': bookId, 'tanggal_pinjam': date})));
  }

  Future<void> returnLoan(int id, String date) async {
    const status = String.fromEnvironment(
      'LOAN_RETURN_STATUS', defaultValue: 'Dikembalikan');
    await _send(() async => client.patch(
      _url('/loans/$id'),
      headers: await _headers(withToken: true),
      body: jsonEncode({'status': status, 'tanggal_kembali': date}),
    ));
  }

  Future<void> deleteLoan(int id) async {
    await _send(() async => client.delete(
      _url('/loans/$id'), headers: await _headers(withToken: true)));
  }
}
