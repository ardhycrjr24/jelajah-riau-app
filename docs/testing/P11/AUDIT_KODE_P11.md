# Laporan Audit Kode — Pertemuan 11 (P11)

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`
- **Tanggal Audit:** 2026-12-09
- **Basis Checkpoint Sebelumnya:** P8 `c844c3d` → P9 `c2872e9` → P10 `52e96d9`

---

## 1. Metode Audit

1. **Pemeriksaan Otomatis:** `flutter analyze`, `dart fix --dry-run`, `flutter test -r expanded -j 1`, pemindaian teks (`grep`) untuk pola terlarang/P12, dan `git diff --check`.
2. **Pemeriksaan Manual Baris-per-Baris:** Inspeksi langsung terhadap `pubspec.yaml`, `lib/data/db_helper.dart`, `lib/data/kontak.dart`, `lib/providers/favorit_provider.dart`, `lib/main.dart`, `lib/screens/detail_screen.dart`, `lib/screens/favorit_screen.dart`, `android/app/src/main/AndroidManifest.xml`, serta verifikasi keutuhan berkas P8–P10 dan `BRIEF.md`.

---

## 2. Tabel Audit 7 Poin Wajib (Jobsheet P11 Langkah 7)

| No | Yang Diperiksa (Jobsheet P11) | Bukti Aktual pada Kode Sumber | Sudah Benar? |
| :-: | :--- | :--- | :---: |
| 1 | Package dipasang dengan `flutter pub add` | `pubspec.yaml:37-40` (`sqflite: ^2.4.6`, `path: ^1.9.1`, `provider: ^6.1.5+1`, `url_launcher: ^6.3.3`) dipasang langsung lewat `flutter pub add sqflite path provider url_launcher` tanpa menulis versi manual; tidak ada package tambahan di luar 4 package tersebut. | ✓ |
| 2 | Query SQLite memakai `whereArgs`, bukan menggabung string | `lib/data/db_helper.dart:86-93` memakai `db.delete(_namaTabel, where: 'id = ?', whereArgs: [id])`; `tambah` (baris `76-83`) memakai `db.insert(_namaTabel, {'id': id}, conflictAlgorithm: ConflictAlgorithm.ignore)`; `semuaId` (baris `69-73`) memakai `db.query(_namaTabel, columns: ['id'])`. Tidak ada penggabungan string SQL untuk nilai parameter. | ✓ |
| 3 | Database dibuka sekali, tidak di setiap fungsi | `lib/data/db_helper.dart:18-50` menerapkan singleton `DbHelper.instance` dengan cache `Database? _database` dan pengunci `Future<Database>? _openingDatabase` agar pemanggilan paralel sekalipun hanya membuka `jelajah_riau.db` satu kali. | ✓ |
| 4 | `notifyListeners()` dipanggil setelah data favorit berubah | `lib/providers/favorit_provider.dart:56-136`: `muat()` memanggil `_notifySafely()` setelah state diperbarui (`finally`), dan `toggle(id)` hanya mengubah `Set<int> _ids` **setelah** `await _storage.tambah(id)` / `hapus(id)` berhasil lalu memanggil `_notifySafely()` di `finally` (terlindungi guard `_isDisposed`). | ✓ |
| 5 | Memakai `launchUrl(Uri)`, bukan `launch()` lama | `lib/screens/detail_screen.dart:33-41, 58-70` membangun `Uri.https('id.wikipedia.org', '/wiki/$slug')` dan `Uri(scheme: 'tel', path: nomorContoh)` lalu memanggil `launchUrl(uri, mode: LaunchMode.externalApplication)`. Pemindaian `grep` menemukan **0** pemanggilan `launch(` lama. | ✓ |
| 6 | `<queries>` ada di `AndroidManifest.xml`, `CALL_PHONE` tidak ada | `android/app/src/main/AndroidManifest.xml:39-56` menambahkan `<intent>` `VIEW`/`https`, `DIAL`/`tel`, dan `VIEW`/`tel` di dalam `<queries>` eksisting tanpa menghapus `PROCESS_TEXT`. Pemindaian `CALL_PHONE` menghasilkan **0 temuan**. | ✓ |
| 7 | `flutter analyze` tidak menampilkan `deprecated` | `flutter analyze` → `No issues found!`, `dart fix --dry-run` → `Nothing to fix!`, dan inspeksi manual pada seluruh berkas `lib/` menemukan **0** API deprecated. | ✓ |

**Skor Audit Jobsheet P11 Langkah 7:** **7/7 poin terpenuhi** (batas minimum rubrik: 6/7).

---

## 3. Audit Reliabilitas, Batasan P11, & Keutuhan Fitur P8–P10

| Aspek Pemeriksaan | Hasil Verifikasi |
| :--- | :--- |
| Penyimpanan SQLite hanya menyimpan ID | Tabel `favorit` (`lib/data/db_helper.dart:62`) hanya memiliki kolom `id INTEGER PRIMARY KEY`; data lengkap tetap dibaca dari `daftarKabKota`. |
| Penanganan kegagalan SQLite & `finally` guard | `FavoritProvider.toggle(id)` & `muat()` menangkap seluruh exception (0 *unhandled async exception*), `_toggleError` dibersihkan saat `toggle()` maupun `muat()` baru dimulai dan dikonsumsi via `clearToggleError()` di `DetailScreen` setelah `SnackBar` tampil, `_ids` tidak berubah saat DB gagal, dan `_sedangDiproses.remove(id)` selalu dieksekusi di `finally`. |
| Status `isLoading` & perlindungan *anti-overwrite* | `FavoritProvider.isLoading` menonaktifkan tombol favorit di `DetailScreen`, menampilkan `CircularProgressIndicator` di `FavoritScreen`, menolak `toggle(id)` selama `muat()`, menggabungkan mutasi yang selesai selama pemuatan agar tidak tertimpa, dan menampilkan tombol `Coba lagi` saat error pemuatan awal. |
| Lifecycle Provider & persistensi saat logout | `ChangeNotifierProvider<FavoritProvider>(lazy: false, ...)` diletakkan di atas `MaterialApp` (`lib/main.dart:30-32`), memiliki guard `_isDisposed` pada `dispose()`, dan tidak menghapus favorit saat logout (`P11-W06` lulus). |
| Fitur P12 (`http`, Open-Meteo, `CuacaCard`, cuaca) | **0 temuan** di seluruh `lib/` dan `pubspec.yaml`. |
| Tantangan opsional P11 (ikon hati di `KabKotaCard`, badge jumlah favorit di tab) | **0 temuan** (tidak dikerjakan sesuai keputusan proyek). |
| Penggunaan `SharedPreferences` atau `UserProvider` | **0 temuan** (selaras Jobsheet P11). |
| Keutuhan `BRIEF.md`, `lib/models/kab_kota.dart`, & `lib/data/kab_kota_data.dart` | `git diff` **kosong** (utuh 100%). |
| Keutuhan fitur P8, P9, dan P10 | Seluruh **41/41** pengujian lama P8–P10 tetap lulus tanpa mengubah satu pun assertion fungsional. |
| Kejujuran status uji native Android | Uji manual Kasus 3 (tutup aplikasi penuh), Kasus 6 (browser Wikipedia nyata), dan Kasus 7 (dialer nyata) dicatat eksplisit sebagai **`PENDING`** di [`LAPORAN_PENGUJIAN_P11.md`](./LAPORAN_PENGUJIAN_P11.md). |
