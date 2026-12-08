# Laporan Pengujian — Pertemuan 11 (P11): Fitur Native & SQLite

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **Lingkungan Pengujian:** macOS Apple Silicon · Flutter `3.47.2` (stable) · Dart `3.13.2` · `flutter_test` (Dart VM)
- **Status Perangkat/Emulator Android pada Host:** Belum tersedia (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`)
- **Tanggal Pengujian:** 2026-12-09
- **Acuan:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P11 Fitur Native dan SQLite.docx`, `P11 Fitur Native dan SQLite.pptx`, [`RENCANA_IMPLEMENTASI_P11.md`](./RENCANA_IMPLEMENTASI_P11.md)

---

## 1. Ringkasan Hasil Pengujian Otomatis (`flutter test` — Dart VM)

- `flutter analyze`: **No issues found!** (`0` error, `0` warning, `0` deprecated)
- `dart fix --dry-run`: **Nothing to fix!**
- `flutter test -r compact -j 1`: **60 / 60 pengujian otomatis lulus** di seluruh **8 berkas test** (41 pengujian P8–P10 tetap lulus utuh + 19 pengujian baru P11):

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
| **Total** | **Seluruh suite otomatis P8–P11 (Dart VM)** | **60** | **Lulus (60/60)** |

> **Penegasan Batasan Pengujian (Pelaporan Jujur):**
> 1. Pengujian otomatis P11 di Dart VM menggunakan `FakeFavoritStorage` (`test/helpers/fake_favorit_storage.dart`) dan callback mock peluncur URL, **bukan** plugin SQLite native (`sqflite`), browser Android nyata, atau dialer Android nyata.
> 2. Lulusnya 60/60 pengujian otomatis di Dart VM **tidak dilaporkan sebagai bukti bahwa SQLite native, browser Android, atau dialer Android telah diverifikasi di perangkat**.
> 3. **Kasus 3** (menutup aplikasi sepenuhnya dari *Recent Apps* lalu membuka ulang), **Kasus 6** (membuka halaman Wikipedia di browser Android nyata beserta screenshot-nya), dan **Kasus 7** (membuka dialer Android nyata) **tetap berstatus `PENDING`** sampai diverifikasi langsung pada emulator atau perangkat Android fisik.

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
| 1 | Di Detail Bengkalis, tap ikon hati | Ikon berubah penuh (`Icons.favorite`) | ✓ Lulus (`P11-W01`) | **`PENDING`** |
| 2 | Buka tab Favorit | Bengkalis muncul (memakai `KabKotaCard`) | ✓ Lulus (`P11-W01`, `p11_screenshots_test`) | **`PENDING`** |
| 3 | Tutup aplikasi sepenuhnya (swipe dari *Recent Apps*), lalu buka lagi | Bengkalis masih di Favorit | Simulasi logika saja (`P11-U08` pada fake storage — **bukan** bukti SQLite native) | **`PENDING`** *(wajib force-close/swipe Recent Apps pada Android)* |
| 4 | Tap hati lagi di Detail Bengkalis | Hilang dari Favorit tanpa restart | ✓ Lulus (`P11-W02`, `p11_screenshots_test`) | **`PENDING`** |
| 5 | Tap hati berkali-kali dengan cepat | Tidak ada data dobel, tidak error | ✓ Lulus (`P11-U02`, `P11-W03` — `_sedangDiproses` guard + `Set<int>`) | **`PENDING`** *(wajib uji langsung di SQLite Android)* |
| 6 | Tap `"Baca di Wikipedia"` di Detail Siak | Browser membuka halaman `https://id.wikipedia.org/wiki/Kabupaten_Siak` | Verifikasi URI, `LaunchMode.externalApplication`, & `SnackBar` gagal (`P11-W04` — mock launcher) | **`PENDING`** *(wajib verifikasi browser Android nyata + screenshot)* |
| 7 | Tap `"Telepon"` | Aplikasi telepon terbuka, nomor `081234567890` terisi, belum menelepon | Verifikasi URI `tel:081234567890`, `LaunchMode.externalApplication`, & `SnackBar` gagal (`P11-W05` — mock launcher) | **`PENDING`** *(wajib verifikasi dialer Android nyata)* |
| 8 | Keluar, lalu login lagi | Favorit masih ada | ✓ Lulus (`P11-W06` — `pushAndRemoveUntil` + login ulang) | **`PENDING`** |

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

### Screenshot yang Sudah Terekam & Diverifikasi Visual (`412×917 @ 2×`)
1. [`p11-01-detail-bengkalis-favorit.png`](./screenshots/p11-01-detail-bengkalis-favorit.png) — Detail Kabupaten Bengkalis dengan ikon hati merah penuh, tombol **Baca di Wikipedia**, dan tombol **Telepon** (tanpa fitur cuaca P12).
2. [`p11-02-tab-favorit-terisi.png`](./screenshots/p11-02-tab-favorit-terisi.png) — Tab Favorit menampilkan 3 wilayah (Bengkalis, Siak, Kampar) menggunakan `KabKotaCard` reusable.
3. [`p11-03-tab-favorit-kosong.png`](./screenshots/p11-03-tab-favorit-kosong.png) — Tab Favorit kembali ke empty state `"Belum ada favorit"` setelah seluruh favorit dihapus.
4. [`p11-04-detail-siak-native.png`](./screenshots/p11-04-detail-siak-native.png) — Detail Kabupaten Siak dengan tombol **Baca di Wikipedia** dan **Telepon**.

### Bukti Manual Android yang Masih `PENDING`
- [ ] **Kasus 3 (Manual Android):** Verifikasi persistensi file SQLite `jelajah_riau.db` setelah aplikasi ditutup penuh lewat *Recent Apps* (swipe) / `adb shell am force-stop id.ac.jelajahriau.jelajah_riau` lalu dibuka ulang.
- [ ] **Kasus 6 (Manual Android + Screenshot):** Verifikasi browser Android nyata membuka `https://id.wikipedia.org/wiki/Kabupaten_Siak` dari Detail Siak, beserta tangkapan layar browser terbuka.
- [ ] **Kasus 7 (Manual Android):** Verifikasi dialer Android nyata terbuka dengan nomor `081234567890` terisi dan belum melakukan panggilan langsung.

### Langkah Uji Manual Begitu Perangkat / Emulator Android Tersedia
1. Pasang Android SDK & AVD (atau sambungkan perangkat Android dengan USB Debugging aktif), lalu pastikan `flutter devices` mendeteksi target Android.
2. Jalankan build penuh (bukan *hot reload*): `flutter run -d <android_device_id>`.
3. Eksekusi Kasus 1–8 sesuai tabel Langkah 6 di atas, ambil screenshot halaman Wikipedia yang terbuka di browser Android, lalu perbarui status **`PENDING`** pada dokumen ini.
