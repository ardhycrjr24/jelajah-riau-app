# Laporan Audit Kode — Pertemuan 9 (P9)

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`
- **Tanggal Audit:** 2026-12-09

---

## 1. Metode Audit

Audit dilakukan melalui dua lapis:
1. **Pemeriksaan Otomatis:** `flutter pub get`, `flutter analyze`, `dart fix --dry-run`, dan `flutter test -r expanded`. Catatan: `flutter analyze` dan `dart fix --dry-run` merupakan pemeriksaan otomatis parsial dan tidak menggantikan inspeksi manual.
2. **Pemeriksaan Manual Baris-per-Baris:** Inspeksi langsung seluruh file baru/diubah P9 (`lib/utils/validators.dart`, `lib/screens/login_screen.dart`, `lib/screens/register_screen.dart`, `lib/main.dart`) beserta verifikasi integritas berkas P8 (`lib/models/kab_kota.dart`, `lib/data/kab_kota_data.dart`, `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart`, `lib/widgets/kab_kota_card.dart`) dan `pubspec.yaml`.

---

## 2. Tabel Audit 7 Poin Wajib (Jobsheet P9 Langkah 6)

| No | Yang Diperiksa (Jobsheet P9) | Bukti Aktual pada Kode Sumber | Sudah Benar? |
| :-: | :--- | :--- | :---: |
| 1 | Setiap validator mengembalikan `null` jika isian benar | `lib/utils/validators.dart`: `validateEmail` (baris 17), `validatePassword` (baris 29), `validateNama` (baris 41), `validateKonfirmasiPassword` (baris 53) seluruhnya mengembalikan `null` saat valid dan tidak memakai `value!`. Teruji oleh 4 unit test (`V-01` s.d. `V-04`). | ✓ |
| 2 | Semua `TextEditingController` di-dispose di `dispose()` | `lib/screens/login_screen.dart:31-35` membuang `_emailController` & `_passwordController` sebelum `super.dispose()`. `lib/screens/register_screen.dart:28-34` membuang `_namaController`, `_emailController`, `_passwordController`, & `_konfirmasiController` sebelum `super.dispose()`. | ✓ |
| 3 | Ada cek `if (!mounted) return;` setelah `await` | `lib/screens/login_screen.dart:49-50`: tepat setelah `await Future<void>.delayed(const Duration(seconds: 1));` langsung memeriksa `if (!mounted) return;`. | ✓ |
| 4 | Password memakai `obscureText: true` | `lib/screens/login_screen.dart:27,255` (`_sembunyikanPassword = true` secara bawaan) dan `lib/screens/register_screen.dart:24-25,213,262` (`_sembunyikanPassword = true`, `_sembunyikanKonfirmasi = true` secara bawaan), dengan opsi ikon mata yang disetujui. | ✓ |
| 5 | Email memakai `keyboardType: TextInputType.emailAddress` | `lib/screens/login_screen.dart:229` dan `lib/screens/register_screen.dart:187` keduanya menggunakan `keyboardType: TextInputType.emailAddress`. Teruji otomatis pada `P9-12`. | ✓ |
| 6 | Tombol nonaktif saat loading | `lib/screens/login_screen.dart:293`: `onPressed: _isLoading ? null : _handleLogin` beserta guard `if (_isLoading) return;` pada baris 40, penonaktifan input (`enabled: !_isLoading`), dan penonaktifan tautan Daftar saat loading. Teruji otomatis pada `P9-07`. | ✓ |
| 7 | `flutter analyze` tidak menampilkan `deprecated` | `flutter analyze` → `No issues found!`, `dart fix --dry-run` → `Nothing to fix!`, dan pemindaian manual pada `lib/` & `test/` menemukan **0** pola deprecated (`withOpacity`, `WillPopScope`, `MaterialStateProperty`, `headline6`, `RaisedButton`, `primarySwatch`, `{Key? key}`). | ✓ |

**Skor Audit Jobsheet P9 Langkah 6:** **7/7 poin terpenuhi** (batas minimum rubrik: 6/7).

---

## 3. Verifikasi Integritas P8, Batasan P9, & Dependensi

| Aspek Pemeriksaan | Hasil Verifikasi |
| :--- | :--- |
| `diff -u` `kab_kota.dart` (sumber dosen vs `lib/models/kab_kota.dart`) | **0 perbedaan** (utuh) |
| `diff -u` `kab_kota_data.dart` (sumber dosen vs `lib/data/kab_kota_data.dart`) | **0 perbedaan** (12 wilayah utuh) |
| Pemindaian kebocoran P10–P12 di `lib/` (`NavigationBar`, `IndexedStack`, `Favorit`, `Profil`, `Cuaca`, `Provider`, `SharedPreferences`, `url_launcher`, `http`, `AlertDialog`) | **0 temuan** |
| Pemindaian operator null-assertion berbahaya `value!` di `lib/` | **0 temuan** |
| Audit dependensi `pubspec.yaml` | Hanya `flutter`, `cupertino_icons: ^1.0.8` (bawaan `flutter create`), `flutter_test`, `flutter_lints: ^6.0.0` — **0 package eksternal ditambahkan** |
| Keutuhan desain master (`design/final/jelajah-riau.figcraft` & `design/exports/`) | **Utuh** (tidak dimodifikasi) |
