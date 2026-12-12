# Laporan Audit Kode & API Deprecated — Pertemuan 8 (P8) V2.1

**Proyek:** Jelajah Riau (`jelajah_riau`)
**SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`
**Tanggal Audit:** 11 Desember 2026
**Ruang Lingkup:** Seluruh file baru dan file diubah pada implementasi P8 V2.1 serta verifikasi perlindungan starter code & P9–P12.

---

## 1. Hasil Pemeriksaan Alat Otomatis

| Perintah | Hasil Aktual | Evaluasi Target Analyzer |
| --- | --- | --- |
| `flutter pub get` | Sukses (`exit 0`) | Aset foto & 7 font OFL terdaftarkan tanpa menambah package |
| `flutter analyze` | `No issues found! (ran in 2.1s)` | **0 error**, **0 warning yang relevan**, **0 temuan API deprecated**, dan **0 pesan `info`** |
| `dart fix --dry-run` | `Nothing to fix!` | Tidak ada saran migrasi otomatis (tidak menggantikan audit manual di Bagian 2) |
| `flutter test -r compact -j 1` *(REKOMENDASI TEKNIS)* | `+78: All tests passed!` | Seluruh 11 suite P8–P12 lulus tanpa mengubah kode/test P9–P12 |

---

## 2. Audit Manual Pola API Deprecated (Jobsheet P8 Langkah 7 & Slide 11)

Pemeriksaan baris-per-baris dilakukan pada seluruh berkas kode P8 V2.1:
- `lib/theme/app_theme.dart`
- `lib/data/kab_kota_photos.dart`
- `lib/widgets/pucuk_rebung_divider.dart`
- `lib/widgets/kab_kota_card.dart`
- `lib/screens/daftar_screen.dart`
- `lib/screens/detail_screen.dart`
- `lib/main.dart`
- `test/widget_test.dart`
- `test/p8_v21_screenshots_test.dart`

| Pola Usang yang Diperiksa | Pengganti Modern (Flutter 3 / Dart 3) | Bukti Aktual di Kode P8 V2.1 | Temuan |
| --- | --- | --- | :-: |
| `Color.withOpacity(...)` | `Color.withValues(alpha: ...)` | Seluruh transparansi memakai `.withValues(alpha: ...)` (`kab_kota_card.dart`, `daftar_screen.dart`, `detail_screen.dart`, `pucuk_rebung_divider.dart`) | **0** |
| `WillPopScope` | `PopScope` | Tidak ditemukan pada seluruh berkas | **0** |
| `MaterialStateProperty` / `MaterialState` | `WidgetStateProperty` / `WidgetState` | `app_theme.dart:80` memakai `WidgetStateProperty.resolveWith` & `WidgetState.selected` | **0** |
| `headline1`–`headline6`, `bodyText1`–`2` | Skala `TextTheme` M3 / `TextStyle` eksplisit | Tidak ditemukan gaya teks M2 usang | **0** |
| `RaisedButton` / `FlatButton` / `OutlineButton` | `FilledButton` / `OutlinedButton` / `TextButton` | `daftar_screen.dart` memakai `TextButton` & `OutlinedButton`; `detail_screen.dart` memakai `FilledButton.icon` & `OutlinedButton.icon` | **0** |
| `primarySwatch` | `ColorScheme.fromSeed(seedColor: Colors.teal)` | `app_theme.dart:49` memakai `ColorScheme.fromSeed(seedColor: Colors.teal)` dengan `useMaterial3: true` | **0** |
| `{Key? key} : super(key: key)` | `{super.key}` | Seluruh widget baru dan diubah memakai `{super.key}` | **0** |
| `CardTheme` (deprecated untuk `ThemeData.cardTheme` di Flutter 3.32+) | `CardThemeData` | `app_theme.dart:89` memakai `CardThemeData` | **0** |
| Kebocoran Controller / FocusNode / ScrollController | Wajib `dispose()` | `_searchController`, `_searchFocusNode`, `_scrollController` pada `daftar_screen.dart` dan `_scrollController` pada `detail_screen.dart` seluruhnya di-`dispose()` beserta `removeListener` | **0** |

---

## 3. Audit Kepatuhan Batasan P8 & Perlindungan P9–P12

1. **Integritas Starter Code Dosen:**
   - `diff -u` sumber dosen vs `lib/models/kab_kota.dart` → **0 perbedaan**.
   - `diff -u` sumber dosen vs `lib/data/kab_kota_data.dart` → **0 perbedaan**.
   - `diff -u` sumber dosen vs `BRIEF.md` → **0 perbedaan**.
2. **Audit Dependensi (`pubspec.yaml`):**
   - `dependencies`: tetap tepat `flutter`, `cupertino_icons`, serta 5 package fitur tambahan yang diizinkan (`sqflite`, `path`, `provider`, `url_launcher`, `http`).
   - `dev_dependencies`: tetap `flutter_test`, `flutter_lints`.
   - Perubahan pada `pubspec.yaml` **hanya** blok `assets:` dan `fonts:` — **0 package baru** ditambahkan.
3. **Audit State Management & Ruang Lingkup P8:**
   - `DaftarScreen` hanya memakai `StatefulWidget` + `setState` (0 impor `provider`).
   - Tidak ada perubahan pada file layar/logika P9–P12 (`login_screen.dart`, `register_screen.dart`, `home_screen.dart`, `favorit_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`, `validators.dart`, `db_helper.dart`, `kontak.dart`, `favorit_provider.dart`, `cuaca.dart`, `cuaca_service.dart`, `cuaca_card.dart`).
   - Seluruh file test P9–P12 (`test/p9_*.dart`, `test/p10_*.dart`, `test/p11_*.dart`, `test/p12_*.dart`), `test/p8_screenshots_test.dart`, serta bukti V1 di `docs/testing/P08/`–`P12/` tetap utuh 100%.
4. **Kepatuhan Desain V2.1:**
   - Seluruh 12 wilayah menggunakan foto autentik terverifikasi dari Wikimedia Commons (`PHOTO_ASSET_CREDITS.md`), tanpa gambar AI.
   - Maksimal 1× `PucukRebungDivider` per layar (`DaftarScreen` & `DetailScreen`), nol glassmorphism, nol glow, target sentuh kontrol interaktif `≥ 48 × 48 dp`, overline `≥ 11 sp`, dan footer 3 baris M4 `rev4` (`#626F67`, tanpa divider).
