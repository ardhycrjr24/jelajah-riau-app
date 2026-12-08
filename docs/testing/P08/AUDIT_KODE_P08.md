# Laporan Audit Kode & API Deprecated — Pertemuan 8 (P8)

**Proyek:** Jelajah Riau (`jelajah_riau`)  
**SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`  
**Tanggal Review Akhir:** 2026-12-09  

---

## 1. Metode Audit & Batasan Alat Otomatis

Sesuai **Jobsheet P8 Langkah 7** dan **Slide 13** (*"Alat ini tidak menangkap semua masalah, misalnya data yang salah atau tampilan yang tidak sesuai sketsa"*), audit kode pada P8 dilakukan melalui **dua lapis pemeriksaan**:

1. **Pemeriksaan Otomatis:** `flutter pub get`, `flutter analyze`, dan `dart fix --dry-run`.
   - **Catatan penting:** `flutter analyze` dan `dart fix --dry-run` **tidak membuktikan seluruh audit deprecated atau kualitas kode sudah selesai**; keduanya hanya memeriksa peringatan yang aktif pada aturan linter dan migrasi otomatis SDK saat ini.
2. **Pemeriksaan Manual & Pemindaian Langsung Kode Sumber:** Inspeksi baris-per-baris serta pemindaian pola API usang pada seluruh 6 file di `lib/` dan 2 file di `test/`, dilengkapi pemeriksaan `diff` terhadap berkas sumber resmi dosen (`kab_kota.dart` dan `kab_kota_data.dart`) serta pemeriksaan dependensi `pubspec.yaml`.

---

## 2. Hasil Pemeriksaan Otomatis Proyek (`jelajah_riau`)

| Perintah | Hasil Aktual | Catatan |
| :--- | :--- | :--- |
| `flutter pub get` | Sukses (exit code `0`) | Dependensi terselesaikan; nol package eksternal ditambahkan |
| `flutter analyze` | `No issues found! (ran in 1.4s)` | 0 error, 0 warning, 0 info/lint, 0 peringatan `deprecated` |
| `dart fix --dry-run` | `Nothing to fix!` | Tidak ada saran migrasi otomatis (hanya mencakup perbaikan otomatis yang didukung `dart fix`) |
| `flutter test -r expanded` | `+9: All tests passed!` | 2 file test (`widget_test.dart`: 8 test, `p8_screenshots_test.dart`: 1 test) seluruhnya lulus |

---

## 3. Temuan Aktual pada Kode Sumber Proyek (`lib/` & `test/`)

**Ringkasan Temuan Aktual:** **0 temuan API deprecated** pada seluruh berkas sumber proyek `jelajah_riau`.

Pemindaian nyata dan pembacaan langsung terhadap:
- `lib/main.dart`
- `lib/models/kab_kota.dart` (identik 100% dengan sumber dosen, 0 diff)
- `lib/data/kab_kota_data.dart` (identik 100% dengan sumber dosen, 0 diff)
- `lib/widgets/kab_kota_card.dart`
- `lib/screens/daftar_screen.dart`
- `lib/screens/detail_screen.dart`
- `test/widget_test.dart`
- `test/p8_screenshots_test.dart`

menghasilkan verifikasi berikut:

| Pola Deprecated yang Diperiksa | Pengganti Modern (Flutter 3.47 / Dart 3) | Bukti Aktual di Kode Proyek `jelajah_riau` | Temuan |
| :--- | :--- | :--- | :-: |
| `Color.withOpacity(...)` | `Color.withValues(alpha: ...)` | `lib/widgets/kab_kota_card.dart:33`, `lib/screens/detail_screen.dart:51,115` sudah memakai `.withValues(alpha: 0.08)` | 0 |
| `WillPopScope` | `PopScope` | Tidak ditemukan pada `lib/` maupun `test/` | 0 |
| `MaterialStateProperty` / `MaterialState` | `WidgetStateProperty` / `WidgetState` | Tidak ditemukan pada `lib/` maupun `test/` | 0 |
| `headline1`–`headline6`, `subtitle1`–`2`, `bodyText1`–`2` | `titleLarge`, `titleMedium`, `bodyLarge`, `bodyMedium`, `bodySmall`, `labelMedium`, `labelSmall` | Seluruh teks di `daftar_screen.dart`, `detail_screen.dart`, dan `kab_kota_card.dart` memakai skala `TextTheme` Material 3 | 0 |
| `RaisedButton` / `FlatButton` / `OutlineButton` | `FilledButton` / `ElevatedButton` / `OutlinedButton` / `TextButton` | `lib/screens/daftar_screen.dart:250` memakai `OutlinedButton` | 0 |
| `ThemeData(primarySwatch: ...)` | `ColorScheme.fromSeed(seedColor: Colors.teal)` | `lib/main.dart:18,24` memakai `ColorScheme.fromSeed(seedColor: Colors.teal)` + `useMaterial3: true` | 0 |
| `{Key? key} : super(key: key)` | `{super.key}` | Seluruh konstruktor widget (`main.dart:14`, `daftar_screen.dart:14`, `detail_screen.dart:16`, `kab_kota_card.dart:16`) memakai `{super.key}` | 0 |
| `ColorScheme.background` / `onBackground` / `surfaceVariant` | `surface`, `onSurface`, `surfaceContainer*`, `onSurfaceVariant` | Seluruh warna memakai peran `ColorScheme` M3 terbaru | 0 |
| `window.physicalSizeTestValue` / `devicePixelRatioTestValue` | `tester.view.physicalSize` + `addTearDown(tester.view.reset*)` | `test/p8_screenshots_test.dart:100-103` sudah memakai `tester.view` modern | 0 |

---

## 4. Contoh Latihan Audit dari Materi Dosen (Bukan Temuan Proyek `jelajah_riau`)

Bagian ini **bukan bug yang ditemukan pada kode proyek kita**, melainkan pengerjaan eksplisit **latihan audit kode usang dari Jobsheet P8 Langkah 7 & Slide 12** (*P8 Widget Lanjutan dan Spesifikasi UI.pptx*, contoh `DetailScreen` lama), sebagaimana diinstruksikan dosen (*"Kerjakan latihan audit di slide (kode DetailScreen lama) atau kode Modul 8 dari dosen"*):

| No | Lokasi pada Contoh Slide 12 | Kode Usang (Contoh Materi) | Pengganti Modern (Flutter 3 / Dart 3) |
| :-: | :--- | :--- | :--- |
| 1 | Konstruktor `DetailScreen` | `DetailScreen({Key? key}) : super(key: key);` | `const DetailScreen({super.key});` |
| 2 | Pembungkus `Scaffold` | `WillPopScope(onWillPop: () async => true, child: ...)` | `PopScope(canPop: true, child: ...)` *(catatan bonus: karena tidak mencegat navigasi kembali, pembungkus ini sebenarnya tidak diperlukan)* |
| 3 | Gaya teks judul `AppBar` | `Theme.of(context).textTheme.headline6` | `Theme.of(context).textTheme.titleLarge` |
| 4 | Warna latar `Container` | `Colors.teal.withOpacity(0.1)` | `Colors.teal.withValues(alpha: 0.1)` |
| 5 | Tombol kembali di `body` | `RaisedButton(onPressed: () {}, child: Text('Kembali'))` | `ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali'))` atau `FilledButton` |

> **Jawaban Bonus Slide 12:** Widget yang sebenarnya tidak diperlukan sama sekali pada contoh kode lama tersebut adalah **`WillPopScope`**, karena `onWillPop: () async => true` selalu mengizinkan kembali (perilaku bawaan `Navigator`) sehingga hanya menambah lapisan widget tanpa manfaat.

---

## 5. Audit Kepatuhan Batasan P8 & Dependensi (`pubspec.yaml`)

1. **Integritas Model & Dataset Dosen:**
   - `diff -u` antara `kab_kota.dart` sumber dosen dan `lib/models/kab_kota.dart` → **0 perbedaan**.
   - `diff -u` antara `kab_kota_data.dart` sumber dosen dan `lib/data/kab_kota_data.dart` → **0 perbedaan** (12 kab/kota Riau utuh).
2. **Kepatuhan Cakupan P8:**
   - Pencarian di `lib/screens/daftar_screen.dart:31-39` hanya memeriksa field `item.nama` secara case-insensitive.
   - `DaftarScreen` menggunakan `StatefulWidget` + `setState` (tanpa `Provider`).
   - Tidak ada berkas/kode P9–P12 (`login`, `register`, `NavigationBar`, `favorit`, `profil`, `edit_profil`, `provider`, `shared_preferences`, `url_launcher`, `http`, `cuaca`).
3. **Audit `pubspec.yaml` (Tanpa Package Eksternal):**
   - `dependencies`: `flutter` (`sdk: flutter`), `cupertino_icons: ^1.0.8` *(template standar `flutter create`)*.
   - `dev_dependencies`: `flutter_test` (`sdk: flutter`), `flutter_lints: ^6.0.0` *(template standar `flutter create`)*.
   - **Hasil:** Tidak ada package tambahan yang melanggar aturan `BRIEF.md`.
