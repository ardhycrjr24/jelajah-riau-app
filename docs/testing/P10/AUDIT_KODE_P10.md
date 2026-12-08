# Laporan Audit Kode — Pertemuan 10 (P10)

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`
- **Tanggal Audit:** 2026-12-09

---

## 1. Metode Audit

1. **Pemeriksaan Otomatis:** `flutter pub get`, `flutter analyze`, `dart fix --dry-run`, `flutter test -r expanded -j 1`, dan `git diff --check`. Catatan: alat otomatis bersifat parsial dan dilengkapi inspeksi manual.
2. **Pemeriksaan Manual Baris-per-Baris:** Inspeksi langsung terhadap `lib/screens/home_screen.dart`, `lib/screens/favorit_screen.dart`, `lib/screens/profil_screen.dart`, `lib/screens/edit_profil_screen.dart`, `lib/screens/login_screen.dart`, `lib/main.dart`, `lib/widgets/kab_kota_card.dart`, `lib/utils/validators.dart`, dan `pubspec.yaml`.

---

## 2. Tabel Audit 7 Poin Wajib (Jobsheet P10 Langkah 7)

| No | Yang Diperiksa (Jobsheet P10) | Bukti Aktual pada Kode Sumber | Sudah Benar? |
| :-: | :--- | :--- | :---: |
| 1 | Menu bawah memakai `NavigationBar` (Material 3) | `lib/screens/home_screen.dart:48-75` memakai `NavigationBar` M3 dengan 3 `NavigationDestination` (`Jelajah`, `Favorit`, `Profil`), bukan `BottomNavigationBar`. Teruji otomatis pada `P10-11`. | ✓ |
| 2 | Isi tab dibungkus `IndexedStack` | `lib/screens/home_screen.dart:30-37` membungkus `[const DaftarScreen(), const FavoritScreen(), ProfilScreen(email: widget.email)]` di dalam `IndexedStack(index: _selectedIndex, ...)`. Teruji pada `P10-03`, `P10-07`, `P10-11`. | ✓ |
| 3 | Hasil `await Navigator.push` dicek `null` sebelum dipakai | `lib/screens/profil_screen.dart:45`: `if (hasil != null && hasil.trim().isNotEmpty)` sebelum memanggil `setState`. Teruji otomatis pada `P10-06` (Back tanpa simpan). | ✓ |
| 4 | Ada `if (!mounted) return;` setelah `await` | `lib/screens/profil_screen.dart:44` (setelah `await Navigator.push<String>`), `lib/screens/profil_screen.dart:111` (setelah `await showDialog<bool>`), dan `lib/screens/login_screen.dart:50` (setelah `await Future.delayed`). | ✓ |
| 5 | Controller di `EditProfilScreen` di-dispose | `lib/screens/edit_profil_screen.dart:32-36`: `_namaController.dispose(); super.dispose();`. | ✓ |
| 6 | `main.dart` hanya berisi `MaterialApp` dan entry point | `lib/main.dart:1-38` (tidak dimodifikasi di P10): hanya `main()` dan `JelajahRiauApp` (`MaterialApp` dengan `useMaterial3: true`, `ColorScheme.fromSeed(seedColor: Colors.teal)`, `home: const LoginScreen()`). | ✓ |
| 7 | `flutter analyze` tidak menampilkan `deprecated` | `flutter analyze` → `No issues found!`, `dart fix --dry-run` → `Nothing to fix!`, dan pemindaian manual pada seluruh `lib/` menemukan **0** pola deprecated / `BottomNavigationBar`. | ✓ |

**Skor Audit Jobsheet P10 Langkah 7:** **7/7 poin terpenuhi** (batas minimum rubrik: 6/7).

---

## 3. Audit Khusus Batasan P10, P8/P9, & Dependensi

| Aspek Pemeriksaan | Hasil Verifikasi |
| :--- | :--- |
| Fitur P11/P12 (`Provider`, `ChangeNotifier`, `sqflite`, `SharedPreferences`, `url_launcher`, `http`, `Cuaca`, fitur simpan favorit) | **0 temuan** pada seluruh `lib/` |
| Fitur opsional ditolak (`Drawer` "Tentang Aplikasi", badge favorit, ikon hati di kartu, toggle List/Grid) | **0 temuan** (tidak dibuat) |
| Integritas `kab_kota.dart` & `kab_kota_data.dart` (`diff -u` terhadap berkas resmi dosen) | **0 perbedaan** (utuh) |
| Non-duplikasi `KabKotaCard` & `validators.dart` | `lib/widgets/kab_kota_card.dart` (sejak P8) dan `lib/utils/validators.dart` (`validateNama`, sejak P9) dipakai ulang tanpa duplikasi |
| Audit `pubspec.yaml` (tanpa package eksternal baru) | `git diff pubspec.yaml` kosong — **0 package eksternal ditambahkan** |
| Keutuhan desain master (`design/final/jelajah-riau.figcraft` & `design/exports/`) | **Utuh** (tidak dimodifikasi) |
