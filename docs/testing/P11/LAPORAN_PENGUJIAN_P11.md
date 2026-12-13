# Laporan Pengujian — Pertemuan 11 (P11): Fitur Native & SQLite

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **Lingkungan Pengujian Otomatis:** macOS Apple Silicon · Flutter `3.47.2` (stable) · Dart `3.13.2` · `flutter_test` (Dart VM)
- **Lingkungan Pengujian Live:** Emulator Android `jelajah_riau_pixel` (`emulator-5554`) · Android 16 / API 36 · 1080×2400 px @ 420 dpi · APK debug
- **Status Perangkat/Emulator Android pada Host:** **Tersedia sejak 12 Desember 2026** dan dipakai untuk uji live 13 Desember 2026. Keterangan lama ("Android SDK/AVD belum tersedia") tidak lagi berlaku.
- **Tanggal Pengujian:** 2026-12-09 (otomatis Dart VM) · pembaruan live **2026-12-13**
- **Acuan:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P11 Fitur Native dan SQLite.docx`, `P11 Fitur Native dan SQLite.pptx`, [`RENCANA_IMPLEMENTASI_P11.md`](./RENCANA_IMPLEMENTASI_P11.md)

---

## 1. Ringkasan Hasil Pengujian Otomatis (`flutter test` — Dart VM)

- `flutter analyze`: **No issues found!** (`0` error, `0` warning, `0` deprecated)
- `dart fix --dry-run`: **Nothing to fix!**
- **Pembaruan 13 Desember 2026:** `flutter test` → **97 / 97 pengujian lulus** pada seluruh suite proyek (termasuk suite Splash/Login V2.1 dan atlas V4).
- Catatan historis 9 Desember 2026: cakupan P11 saat itu **60 / 60 lulus** pada **8 berkas test** (41 pengujian P8–P10 + 19 pengujian P11):

| Berkas Test | Cakupan | Jumlah Test | Hasil |
| :--- | :--- | :---: | :---: |
| `test/widget_test.dart` | Pengujian widget P8 (daftar, pencarian, detail, tema M3 teal) | 8 | Lulus (8/8) |
| `test/p8_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P8 | 1 | Lulus (1/1) |
| `test/p9_auth_test.dart` | Unit validator & widget test autentikasi P9 | 19 | Lulus (19/19) |
| `test/p9_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P9 | 1 | Lulus (1/1) |
| `test/p10_navigation_test.dart` | Pengujian navigasi, state tab, profil, edit nama, & logout P10 | 11 | Lulus (11/11) |
| `test/p10_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P10 | 1 | Lulus (1/1) |
| `test/p11_favorit_native_test.dart` | Unit test `FavoritProvider` (9) & widget test P11 (9) pada Dart VM | 18 | Lulus (18/18) |
| `test/p11_screenshots_test.dart` | Verifikasi tampilan & perekaman 4 screenshot P11 | 1 | Lulus (1/1) |
| **Total** | **Cakupan P11 pada 9 Des 2026 (Dart VM)** | **60** | **Lulus (60/60 saat itu)** |

> **Penegasan Batasan Pengujian (Pelaporan Jujur):**
> 1. Pengujian otomatis P11 di Dart VM menggunakan `FakeFavoritStorage` (`test/helpers/fake_favorit_storage.dart`) dan callback mock peluncur URL, **bukan** plugin SQLite native (`sqflite`), browser Android nyata, atau dialer Android nyata.
> 2. Lulusnya pengujian otomatis di Dart VM **bukan** bukti bahwa SQLite native, browser Android, atau dialer Android berfungsi di perangkat. Bukti live dicatat terpisah pada §3 dan §6 berdasarkan pengujian 13 Desember 2026 di emulator.
> 3. **Seluruh 8 kasus P11 kini `PASS`** pada pengujian live Android (13 Des 2026): Kasus 3 (persistensi setelah force-stop), Kasus 6 (Chrome), Kasus 7 (dialer), serta Kasus 1, 2, 4, 5, 8 (alur favorit). Setiap status didukung screenshot live dan/atau pembacaan SQLite aktual seperti dijelaskan pada §3 dan §6.

---

## 2. Tabel Verifikasi Package (Jobsheet P11 Langkah 1)

Seluruh package diverifikasi langsung dari `https://pub.dev/packages/<nama>` pada tanggal **2026-12-09**, dipasang melalui perintah resmi `flutter pub add sqflite path provider url_launcher` tanpa menulis versi secara manual, dan dibandingkan dengan kode aktual proyek:

| Package | Sumber `pub.dev` | Versi Terpasang (`pubspec.yaml`) | Update Terakhir (UTC) | Publisher Terverifikasi & Skor | Dukungan Android | Perbandingan API README vs Kode Aktual |
| :--- | :--- | :---: | :---: | :--- | :---: | :--- |
| **`sqflite`** | `https://pub.dev/packages/sqflite` | `^2.4.6` | `2026-11-10` | `tekartik.com` (*Flutter Favorite*) · `160/160` · `5,583` likes | Ya (`minSdk 19+`) | Sesuai — `lib/data/db_helper.dart` memakai `getDatabasesPath()`, `openDatabase(..., version: 1, onCreate: ...)`, singleton `_database`, `ConflictAlgorithm.ignore`, dan `whereArgs` |
| **`path`** | `https://pub.dev/packages/path` | `^1.9.1` | `2024-10-17` | `dart.dev` · `160/160` · `1,743` likes | Ya | Sesuai — `lib/data/db_helper.dart` memakai `import 'package:path/path.dart' as p;` dan `p.join(dbPath, 'jelajah_riau.db')` |
| **`provider`** | `https://pub.dev/packages/provider` | `^6.1.5+1` | `2025-08-19` | `dash-overflow.net` (*Flutter Favorite*) · `150/160` · `11,015` likes | Ya | Sesuai — `lib/main.dart` memakai `ChangeNotifierProvider(create: ...)`, tampilan memakai `context.watch<FavoritProvider>()`, tombol memakai `context.read<FavoritProvider>()` |
| **`url_launcher`** | `https://pub.dev/packages/url_launcher` | `^6.3.3` | `2026-10-02` | `flutter.dev` (*Flutter Favorite*) · `160/160` · `8,196` likes | Ya (`API 24+`) | Sesuai — `lib/screens/detail_screen.dart` memakai `launchUrl(uri, mode: LaunchMode.externalApplication)` (bukan `launch()` lama) disertai `<queries>` `https` & `tel` di `AndroidManifest.xml` |

---

## 3. Tabel Pengujian 8 Kasus Resmi (Jobsheet P11 Langkah 6)

| No | Yang Dicoba (Jobsheet P11) | Hasil yang Diharapkan | Status Otomatis Dart VM (`flutter test` — Fake/Mock) | Status Manual Android (Emulator / HP Fisik) |
| :-: | :--- | :--- | :---: | :---: |
| 1 | Di Detail Bengkalis, tap ikon hati | Ikon berubah penuh (`Icons.favorite`) | ✓ Lulus (`P11-W01`) | **`PASS`** (13 Des 2026, emulator) — dari baseline belum favorit (`Tambah ke favorit`), tap hati → ikon merah penuh (`Hapus dari favorit`), baris `id=3` masuk SQLite (`3,4,11,12`) — `screenshots/p11-08-kasus1-favorit-aktif.png` |
| 2 | Buka tab Favorit | Bengkalis muncul (memakai `KabKotaCard`) | ✓ Lulus (`P11-W01`, `p11_screenshots_test`) | **`PASS`** (13 Des 2026, emulator) — Bengkalis tampil sebagai item pertama daftar Favorit — `screenshots/p11-09-kasus2-favorit-tampil.png` |
| 3 | Tutup aplikasi sepenuhnya (swipe dari *Recent Apps*), lalu buka lagi | Bengkalis masih di Favorit | Simulasi logika saja (`P11-U08` pada fake storage — **bukan** bukti SQLite native) | **`PASS`** (13 Des 2026, emulator) — proses ditutup penuh dengan `adb shell am force-stop` (setara swipe *Recent Apps*), cold start 2.657 ms, login ulang, tab Favorit tetap memuat Bengkalis/Siak/Indragiri Hilir/Meranti; isi `favorit` identik sebelum–sesudah (`3,4,11,12`) — `screenshots/p11-07-favorit-persisten.png` |
| 4 | Tap hati lagi di Detail Bengkalis | Hilang dari Favorit tanpa restart | ✓ Lulus (`P11-W02`, `p11_screenshots_test`) | **`PASS`** (13 Des 2026, emulator) — tap hati → ikon kembali outline, SQLite tinggal `4,11,12`, tab Favorit langsung tanpa Bengkalis (Siak/Indragiri Hilir/Meranti) — `screenshots/p11-10-kasus4-favorit-dihapus.png` |
| 5 | Tap hati berkali-kali dengan cepat | Tidak ada data dobel, tidak error | ✓ Lulus (`P11-U02`, `P11-W03` — `_sedangDiproses` guard + `Set<int>`) | **`PASS`** (13 Des 2026, emulator) — 5× tap cepat pada ikon hati: `SELECT count(*) WHERE id=3` = **1** (tidak ada duplikat), UI konsisten, tanpa SnackBar error — `screenshots/p11-11-kasus5-tap-cepat.png` |
| 6 | Tap `"Baca di Wikipedia"` di Detail Siak | Browser membuka halaman `https://id.wikipedia.org/wiki/Kabupaten_Siak` | Verifikasi URI, `LaunchMode.externalApplication`, & `SnackBar` gagal (`P11-W04` — mock launcher) | **`PASS`** (13 Des 2026, emulator) — Chrome Android (`com.android.chrome/ChromeTabbedActivity`) membuka `id.wikipedia.org/wiki/Kabupaten_Siak`, halaman **Kabupaten Siak** tampil — `screenshots/p11-05-wikipedia-chrome.png` |
| 7 | Tap `"Telepon"` | Aplikasi telepon terbuka, nomor `081234567890` terisi, belum menelepon | Verifikasi URI `tel:081234567890`, `LaunchMode.externalApplication`, & `SnackBar` gagal (`P11-W05` — mock launcher) | **`PASS`** (13 Des 2026, emulator) — Google Dialer (`com.google.android.dialer/MainActivity`) terbuka dengan nomor `081234567890` terisi, panggilan belum dimulai, dan aplikasi tidak meminta permission `CALL_PHONE` — `screenshots/p11-06-dialer.png` |
| 8 | Keluar, lalu login lagi | Favorit masih ada | ✓ Lulus (`P11-W06` — `pushAndRemoveUntil` + login ulang) | **`PASS`** (13 Des 2026, emulator) — Profil → `Keluar` → dialog → login ulang → tab Favorit tetap memuat Bengkalis/Siak/Indragiri Hilir/Meranti, SQLite tetap `3,4,11,12` — `screenshots/p11-12-kasus8-setelah-login.png` |

---

## 4. Pengujian Otomatis Tambahan — Reliabilitas `FavoritProvider` & UI (Dart VM)

| ID Test | Skenario yang Diuji | Hasil |
| :---: | :--- | :---: |
| `P11-U01` | `muat()` mengatur `isLoading` (`true` → `false`), memuat ID awal, dan `ids` bersifat `Set.unmodifiable` | ✓ Lulus |
| `P11-U02` | `toggle(id)` hanya mengubah `Set<int>` setelah operasi storage selesai dan memblokir 4 panggilan paralel pada ID yang sama | ✓ Lulus |
| `P11-U03` | Kegagalan `storage.tambah(id)` & `storage.hapus(id)` tertangani tanpa *unhandled async exception*, state tetap utuh, guard `_sedangDiproses` dilepas di `finally`, dan percobaan ulang saat pulih berhasil | ✓ Lulus |
| `P11-U04` | Selama `muat()` berjalan (`isLoading == true`), `toggle(id)` ditolak sehingga tidak bertabrakan dengan pemuatan awal | ✓ Lulus |
| `P11-U05` | Perlindungan *anti-overwrite*: mutasi `toggle` yang selesai di tengah proses `muat()` tidak tertimpa oleh snapshot lama | ✓ Lulus |
| `P11-U06` | Error saat `muat()` ditangani aman, `isLoading` kembali `false`, `loadError` terisi, dan pemanggilan ulang `muat()` berhasil saat storage pulih | ✓ Lulus |
| `P11-U07` | Lifecycle `dispose()` saat operasi asinkron `muat()` maupun `toggle()` masih berjalan tidak melempar error *used after being disposed* | ✓ Lulus |
| `P11-U09` | `toggleError` segera dibersihkan saat operasi `muat()` maupun `toggle()` baru dimulai sebelum `await` selesai | ✓ Lulus |
| `P11-W07` | Kegagalan SQLite saat tap hati di `DetailScreen` menampilkan `SnackBar`, mengonsumsi `toggleError` (`null`), ikon hati tidak berubah palsu, dan tap ulang saat pulih berhasil | ✓ Lulus |
| `P11-W08` | Status `isLoading == true` menampilkan `CircularProgressIndicator` di `FavoritScreen` dan menonaktifkan tombol hati di `DetailScreen`, lalu aktif otomatis setelah `muat()` selesai | ✓ Lulus |
| `P11-W09` | Error pemuatan awal menampilkan tampilan error + tombol `Coba lagi` di `FavoritScreen` yang memuat ulang daftar favorit saat storage pulih | ✓ Lulus |

---

## 5. Catatan Error & Solusi Selama Implementasi (Jobsheet P11 Langkah 7)

| No | Pesan Error (Singkat) | Penyebab | Cara Memperbaiki |
| :-: | :--- | :--- | :--- |
| 1 | `TestFailure: Expected exactly one matching candidate — Found 0 widgets with text "Belum ada favorit"` pada 3 test P10 (`test/p10_navigation_test.dart` P10-04, P10-07, dan `test/p10_screenshots_test.dart`) | Setelah `JelajahRiauApp` membungkus `MaterialApp` dengan `FavoritProvider..muat()`, `DbHelper.instance` memanggil plugin `sqflite` yang tidak tersedia di Dart VM (`MissingPluginException`). `FavoritProvider.muat()` menangkap exception tersebut dengan aman dan `FavoritScreen` menampilkan tampilan error (`Gagal memuat favorit`) alih-alih empty state `"Belum ada favorit"`. | Membuat helper uji `test/helpers/fake_favorit_storage.dart` khusus Dart VM dan menyuntikkannya via `JelajahRiauApp(favoritStorage: FakeFavoritStorage())` pada suite pengujian P8–P10 tanpa mengubah assertion lama dan tanpa menambahkan fallback palsu pada kode produksi `lib/`. |
| 2 | `StateError: Bad state: No element` pada `test/p11_screenshots_test.dart` saat `scrollUntilVisible(find.text('Siak'), 250, ...)` | Dua penyebab berurutan: (a) semula `find.byType(Scrollable).first` mengenai `Scrollable` horizontal milik `TextField` pencarian, dan (b) skrip test sempat memilih `Kampar` (`id: 5`) sebelum `Siak` (`id: 4`), sehingga menggulir `+250` ke bawah setelah `Kampar` menjauhi `Siak` yang berada di atasnya. | Menargetkan `Scrollable` milik `ListView` di dalam `DaftarScreen` dan mengurutkan alur penambahan favorit sesuai urutan `daftarKabKota` (`Bengkalis` → `Siak` → `Kampar`). |

---

## 6. Bukti Screenshot P11 & Status Kelengkapan

### Bukti Widget Test / Mock (`412×917 @ 2×`, 9 Desember 2026 — Bukan Perangkat)
1. [`p11-01-detail-bengkalis-favorit.png`](./screenshots/p11-01-detail-bengkalis-favorit.png) — Detail Kabupaten Bengkalis dengan ikon hati merah penuh, tombol **Baca di Wikipedia**, dan tombol **Telepon** (tanpa fitur cuaca P12).
2. [`p11-02-tab-favorit-terisi.png`](./screenshots/p11-02-tab-favorit-terisi.png) — Tab Favorit menampilkan 3 wilayah (Bengkalis, Siak, Kampar) menggunakan `KabKotaCard` reusable.
3. [`p11-03-tab-favorit-kosong.png`](./screenshots/p11-03-tab-favorit-kosong.png) — Tab Favorit kembali ke empty state `"Belum ada favorit"` setelah seluruh favorit dihapus.
4. [`p11-04-detail-siak-native.png`](./screenshots/p11-04-detail-siak-native.png) — Detail Kabupaten Siak dengan tombol **Baca di Wikipedia** dan **Telepon**.

### Screenshot Live Android (13 Desember 2026, Emulator `jelajah_riau_pixel`, 1080×2400)

1. [`p11-05-wikipedia-chrome.png`](./screenshots/p11-05-wikipedia-chrome.png) — Kasus 6: Chrome Android membuka halaman **Kabupaten Siak** (`id.wikipedia.org/wiki/Kabupaten_Siak`).
2. [`p11-06-dialer.png`](./screenshots/p11-06-dialer.png) — Kasus 7: Google Dialer terbuka dengan nomor `081234567890` terisi; panggilan belum dimulai.
3. [`p11-07-favorit-persisten.png`](./screenshots/p11-07-favorit-persisten.png) — Kasus 3: tab Favorit **setelah** `am force-stop`, cold start, dan login ulang; Bengkalis, Siak, Indragiri Hilir, dan Kepulauan Meranti tetap tersimpan.
4. [`p11-08-kasus1-favorit-aktif.png`](./screenshots/p11-08-kasus1-favorit-aktif.png) — Kasus 1: ikon hati berubah merah penuh setelah tap.
5. [`p11-09-kasus2-favorit-tampil.png`](./screenshots/p11-09-kasus2-favorit-tampil.png) — Kasus 2: Bengkalis tampil di tab Favorit.
6. [`p11-10-kasus4-favorit-dihapus.png`](./screenshots/p11-10-kasus4-favorit-dihapus.png) — Kasus 4: Bengkalis hilang dari tab Favorit tanpa restart.
7. [`p11-11-kasus5-tap-cepat.png`](./screenshots/p11-11-kasus5-tap-cepat.png) — Kasus 5: kondisi UI setelah 5× tap cepat; SQLite tetap satu baris (`count id=3 = 1`).
8. [`p11-12-kasus8-setelah-login.png`](./screenshots/p11-12-kasus8-setelah-login.png) — Kasus 8: favorit tetap utuh setelah logout dan login ulang.

Bukti tambahan (tidak disalin ke repositori, di-*ignore* Git): salinan database `favorit` dari `demo-output/live-p11/` — sebelum/sesudah `am force-stop` identik (`3,4,11,12`), setelah Kasus 1 bertambah menjadi `3,4,11,12`, setelah Kasus 4 menjadi `4,11,12`, dan setelah Kasus 5 kembali `3,4,11,12` dengan `count(id=3) = 1` (tanpa duplikasi). Nomor telepon pada screenshot adalah nomor contoh latihan, bukan data pribadi.

### Status Uji Manual Android

- **Seluruh 8 kasus: `PASS`** (13 Des 2026) — rincian bukti ada pada tabel §3 dan daftar screenshot live di atas.
- **Metode penutupan aplikasi:** `adb shell am force-stop id.ac.jelajahriau.jelajah_riau` (setara swipe *Recent Apps*), dilanjutkan cold start dan login ulang.
- **Verifikasi data:** pembacaan langsung tabel `favorit` dari `jelajah_riau.db` pada emulator sebelum dan sesudah setiap operasi.

### Cara Mengulang Pengujian Live
1. Pastikan emulator/perangkat terdeteksi: `flutter devices` (emulator `jelajah_riau_pixel` tersedia sejak 12 Desember 2026).
2. Pasang build penuh (bukan *hot reload*): `flutter run -d <android_device_id>` atau `adb install -r build/app/outputs/flutter-apk/app-debug.apk`.
3. Jalankan Kasus 1–8 sesuai tabel §3; untuk Kasus 3 gunakan force-stop, untuk Kasus 5 gunakan beberapa tap cepat berturut-turut.
4. Verifikasi isi SQLite dengan `adb exec-out run-as id.ac.jelajahriau.jelajah_riau cat databases/jelajah_riau.db` (salinan lokal), lalu perbarui laporan hanya bila hasilnya sesuai.
