# SiPustaka — PPBL Modul 12

Proyek: `sipustaka_mobile_707012400038`  
M Afif Khadafi — 707012400038

## Cara menjalankan di Windows

1. Ekstrak ZIP. Buka server Laravel Modul 11 yang sesuai (SiPustaka), jalankan XAMPP bila database membutuhkan MySQL, lalu jalankan dari folder Laravel:

   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```

2. Masuk ke folder proyek Flutter ini di terminal VS Code. Jalankan:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   flutter analyze
   flutter test
   flutter run -d chrome
   ```

   Setup membuat folder Android/Web dengan SDK lokal dan mengatur izin internet. Source lib tidak ditimpa. Gunakan Flutter yang membawa Dart >= 3.8.

3. Chrome lokal langsung memakai `http://127.0.0.1:8000/api`. Untuk Android Emulator:

   ```powershell
   flutter devices
   flutter run -d <id_emulator>
   ```

   Emulator Android otomatis memakai 10.0.2.2. Untuk HP fisik, ganti IP berikut dengan IPv4 laptop dari ipconfig:

   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.1.15:8000/api
   ```

   Jika Chrome gagal sedangkan endpoint di browser berjalan, cek CORS pada Laravel; izinkan origin localhost dari port Flutter dev server pada konfigurasi backend pengembangan. Jangan gunakan pengaturan CORS longgar dalam produksi.

4. Build APK setelah berhasil diuji: `flutter build apk --release` (untuk HP fisik sertakan dart-define IP laptop). APK di build/app/outputs/flutter-apk/app-release.apk.

## Status
Source dibuat berdasarkan modul dan diperiksa struktur/importnya. SDK Flutter dan server lokal Anda tidak tersedia di lingkungan penyusunan, jadi flutter analyze, flutter test, run, dan build APK belum dijalankan. Jangan menganggap screenshot atau hasil pengujian sudah berhasil sebelum mengujinya.

## Kontrak API SiPustaka yang diasumsikan
- POST auth/register, POST auth/login, GET auth/me, POST auth/logout; token access_token dan user.
- GET /books, GET /books/{id}, POST /books, POST /books/{id} dengan _method=PATCH, DELETE /books/{id}, GET /books/{id}/cover.
- Form multipart sampul menggunakan field cover, maksimal 2 MB dengan ekstensi jpg/jpeg/png.
- GET /loans, POST /loans (book_id, tanggal_pinjam), PATCH /loans/{id} (status, tanggal_kembali), DELETE /loans/{id}.
- Jika API menggunakan status huruf kecil, jalankan dengan --dart-define=LOAN_RETURN_STATUS=dikembalikan; cocokkan route dan field dengan php artisan route:list dan controller backend.
- Daftar bisa berupa array langsung atau object dengan data. Backend tetap wajib memeriksa otorisasi. Filter peminjaman di UI bukan pengganti otorisasi server.
