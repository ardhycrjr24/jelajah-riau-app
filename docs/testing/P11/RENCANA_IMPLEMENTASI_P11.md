# Rencana Implementasi — Pertemuan 11 (P11): Fitur Native & SQLite

- **Proyek:** Jelajah Riau (Tahap 4 dari 5 — Fitur Native, SQLite, Provider, & Verifikasi Package)
- **Status Tahap Ini:** Audit & Perencanaan (Revisi 1 — klarifikasi penanganan kegagalan SQLite, status pemuatan awal, dan batasan pengujian; **belum menulis kode, belum memasang package, belum mengubah `pubspec.yaml` maupun `AndroidManifest.xml`**)
- **Basis Checkpoint Git:** Branch `main`, commit P8 `c844c3d` → P9 `c2872e9` → P10 `52e96d9`
- **Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P11 Fitur Native dan SQLite.docx`, `P11 Fitur Native dan SQLite.pptx`, [`DESIGN_SYSTEM.md`](../../design/DESIGN_SYSTEM.md), [`UI_UX_SPECIFICATION.md`](../../design/UI_UX_SPECIFICATION.md)

---

## 1. Hasil Audit Kondisi Proyek Saat Ini (Pasca-P10)

Audit dilakukan langsung terhadap berkas kode aktual pada checkpoint `52e96d9` (Flutter `3.47.2` stable, Dart `3.13.2`, Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)`):

| Berkas / Direktori | Kondisi Saat Ini | Keputusan untuk P11 |
| :--- | :--- | :--- |
| `lib/models/kab_kota.dart` | Model `KabKota` resmi dosen (`id`, `nama`, `jenis`, `ibukota`, `deskripsi`, `lat`, `lon`, `namaLengkap`) | **Dipakai ulang utuh** — `id` dipakai sebagai kunci utama tabel `favorit`, `namaLengkap` dipakai untuk URL Wikipedia |
| `lib/data/kab_kota_data.dart` | Dataset statis 12 kabupaten/kota Riau resmi dosen (`daftarKabKota`) | **Dipakai ulang utuh** — tetap menjadi sumber data lengkap untuk Tab Jelajah maupun Tab Favorit |
| `lib/widgets/kab_kota_card.dart` | Kartu reusable Material 3 (`KabKotaCard` menerima `KabKota` & `VoidCallback onTap`, tanpa ikon hati di kartu) | **Dipakai ulang langsung** di `FavoritScreen` tanpa duplikasi dan tanpa menambah ikon hati pada kartu |
| `lib/screens/home_screen.dart` | `StatefulWidget` dengan `NavigationBar` M3 (3 tab) + `IndexedStack` | **Dipakai ulang utuh** (tanpa badge jumlah favorit pada tab sesuai keputusan desain) |
| `lib/screens/daftar_screen.dart` | Daftar 12 wilayah + pencarian `nama` + navigasi ke `DetailScreen` | **Dipakai ulang utuh** — tidak perlu diubah |
| `lib/screens/login_screen.dart`, `register_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`, `utils/validators.dart` | Fitur autentikasi, profil, edit nama, dan logout (`pushAndRemoveUntil`) P9–P10 | **Dipakai ulang utuh** — tetap menggunakan `setState` sesuai cakupan P10 |
| `lib/main.dart` | Berisi `main()` dan `JelajahRiauApp` (`MaterialApp`) | **Perlu diubah:** bungkus `MaterialApp` dengan `ChangeNotifierProvider<FavoritProvider>` dan panggil `muat()` saat inisialisasi |
| `lib/screens/detail_screen.dart` | Menampilkan `AppBar(kabKota.nama)`, Header `primaryContainer`, Info Card 2 `ListTile`, dan Deskripsi Card | **Perlu diubah:** tambah `IconButton` hati di `AppBar` (toggle favorit) serta 2 tombol di bawah deskripsi (**Baca di Wikipedia** & **Telepon**) |
| `lib/screens/favorit_screen.dart` | Placeholder `AppBar("Favorit")` + empty state `"Belum ada favorit"` | **Perlu diubah:** membaca `FavoritProvider` via `context.watch`, menampilkan daftar `KabKotaCard` dari `daftarKabKota` jika terisi, dan tetap menampilkan `"Belum ada favorit"` jika kosong |
| `pubspec.yaml` | Hanya `flutter`, `cupertino_icons` (bawaan `flutter create`), `flutter_test`, `flutter_lints` | **Perlu diubah (via `flutter pub add`):** pasang `sqflite`, `path`, `provider`, dan `url_launcher` tanpa menulis versi manual |
| `android/app/src/main/AndroidManifest.xml` | Sudah memiliki blok `<queries>` bawaan Flutter (baris 39–44) untuk `ACTION_PROCESS_TEXT` (`text/plain`), belum ada `<queries>` untuk `https`/`tel`, tidak ada `CALL_PHONE` | **Perlu diubah:** tambahkan `<intent>` untuk skema `https` dan `tel` di dalam `<queries>` yang sudah ada tanpa menghapus `PROCESS_TEXT` dan tanpa menambah `CALL_PHONE` |
| `test/` (6 file, 41 test lulus) | `widget_test.dart` (8), `p8_screenshots_test.dart` (1), `p9_auth_test.dart` (19), `p9_screenshots_test.dart` (1), `p10_navigation_test.dart` (11), `p10_screenshots_test.dart` (1) | **Perlu perhatian kompatibilitas:** seluruh test P8–P10 mem-pump `JelajahRiauApp()`; perlu injeksi storage uji / fallback agar 41 test lama tetap lulus di Dart VM test tanpa plugin SQLite native |

### Penyelarasan Dokumen Desain vs Jobsheet P11
- Pada `docs/design/UI_UX_SPECIFICATION.md` sebelumnya sempat tercantum catatan `SharedPreferences` dan `UserProvider`. Berdasarkan **Jobsheet P11 & PPTX P11 (acuan utama dosen)**, penyimpanan favorit wajib memakai **SQLite (`sqflite` + `path`)** dengan satu provider (**`FavoritProvider`**), bukan `SharedPreferences` dan tanpa membuat `UserProvider`.
- Fitur opsional Jobsheet P11 (ikon hati di `KabKotaCard` dan badge jumlah favorit di tab Favorit) **tidak dikerjakan** sesuai batasan dan keputusan desain yang telah ditetapkan.

---

## 2. Hasil Verifikasi Empat Package Wajib pada `pub.dev`

Seluruh data berikut diverifikasi langsung dari API resmi dan halaman README `https://pub.dev/packages/<nama>` pada tanggal **2026-12-09** (bukan dari hafalan AI):

| Package | Sumber `pub.dev` | Publisher Terverifikasi | Versi Terbaru (Catatan Audit) | Update Terakhir (UTC) | Pub Points / Likes | Dukungan Android | Ringkasan API Terbaru di README | Kecocokan dengan Rencana Implementasi |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- | :---: |
| **`sqflite`** | `https://pub.dev/packages/sqflite` | Ya (`tekartik.com`, *Flutter Favorite*) | `2.4.6` *(SDK `^3.12.0`, Flutter `>=3.44.0`)* | `2026-11-10` | `160 / 160` · `5,583` likes | **Ya** (`platform:android`, `minSdk` 19; iOS & macOS; tidak jalan di Web tanpa `sqflite_common_ffi_web`) | `flutter pub add sqflite path`; `join(await getDatabasesPath(), '...')`; `openDatabase(path, version: 1, onCreate: ...)`; simpan instance `Database` sekali saja; pakai `db.query`, `db.insert`, `db.delete(..., where: 'id = ?', whereArgs: [id])` | **Sesuai 100%** — rencana `DbHelper` mengikuti persis pola `openDatabase` singleton & `whereArgs` di README |
| **`path`** | `https://pub.dev/packages/path` | Ya (`dart.dev`, resmi tim Dart) | `1.9.1` *(SDK `^3.4.0`)* | `2024-10-17` | `160 / 160` · `1,743` likes | **Ya** (`platform:android` + semua platform Dart/Flutter) | `import 'package:path/path.dart' as p;` (atau top-level `join`) → `p.join(databasesPath, 'jelajah_riau.db')` | **Sesuai 100%** — menyusun path file database lintas OS dengan `join()` |
| **`provider`** | `https://pub.dev/packages/provider` | Ya (`dash-overflow.net`, *Flutter Favorite*) | `6.1.5+1` *(SDK `>=2.12.0 <4.0.0`)* | `2025-08-19` | `150 / 160` · `11,015` likes | **Ya** (`platform:android` + semua platform Flutter) | Gunakan `ChangeNotifierProvider(create: (_) => ...)` (README melarang `.value` untuk membuat objek baru); baca reaktif via `context.watch<T>()`; aksi tombol via `context.read<T>()` | **Sesuai 100%** — `ChangeNotifierProvider(create: ...)` di `main.dart`, `watch` di tampilan, `read` di tombol |
| **`url_launcher`** | `https://pub.dev/packages/url_launcher` | Ya (`flutter.dev`, resmi tim Flutter, *Flutter Favorite*) | `6.3.3` *(SDK `^3.11.0`, Flutter `>=3.41.0`)* | `2026-10-02` | `160 / 160` · `8,196` likes | **Ya** (`platform:android`, Android SDK 24+ + semua platform) | Memakai `launchUrl(Uri, mode: LaunchMode.externalApplication)` (bukan `launch()` lama yang deprecated); wajib `<queries>` di `AndroidManifest.xml` untuk Android 11+ (API 30+) | **Sesuai 100%** — memakai `launchUrl(Uri)` + `LaunchMode.externalApplication` + `<queries>` Android |

> **Catatan versi:** Versi di atas dicatat semata sebagai hasil verifikasi kesesuaian SDK (`Flutter 3.47.2` / `Dart 3.13.2`). Pada tahap implementasi nanti, pemasangan **wajib** memakai `flutter pub add` tanpa mengetik nomor versi secara manual di `pubspec.yaml`.

---

## 3. Rencana Implementasi P11

### A. Instalasi Package (Tahap Implementasi Nanti)
Perintah pemasangan resmi sesuai Jobsheet P11 Langkah 2 & PPTX Slide 6 (belum dijalankan pada tahap perencanaan ini):

```bash
flutter pub add sqflite path provider url_launcher
```

Setelah pemasangan, lakukan stop penuh dan build ulang aplikasi (bukan *hot reload*) untuk mencegah `MissingPluginException`.

### B. SQLite — `lib/data/db_helper.dart`
Merancang kontrak penyimpanan lokal yang bersih dan mudah diuji:

- **Abstraksi tipis (`FavoritStorage`):** Mendefinisikan kontrak asinkron `Future<Set<int>> semuaId()`, `Future<void> tambah(int id)`, dan `Future<void> hapus(int id)` yang diimplementasikan oleh `DbHelper`.
  - Di aplikasi nyata (`main.dart`), `FavoritProvider` memakai `DbHelper.instance` (SQLite asli).
  - Di pengujian widget otomatis (`flutter test` pada Dart VM yang tidak memiliki plugin SQLite native), test dapat menyuntikkan implementasi in-memory palsu tanpa menambah package eksternal (`sqflite_common_ffi`). **Penegasan:** fake in-memory ini semata untuk pengujian otomatis di Dart VM dan tidak pernah menjadi bukti bahwa SQLite native berhasil di Android (lihat rincian batasan pada Subbagian F).
- **Implementasi `DbHelper` (`implements FavoritStorage`):**
  - **Singleton:** `DbHelper._()` + `static final DbHelper instance = DbHelper._();`.
  - **Nama database:** `'jelajah_riau.db'`, lokasi via `p.join(await getDatabasesPath(), 'jelajah_riau.db')`.
  - **Skema tabel:** `CREATE TABLE favorit (id INTEGER PRIMARY KEY)` pada `onCreate` (`version: 1`).
  - **Pembukaan database satu kali (mencegah double-open race condition):**
    - Menyimpan `Database? _database;` serta `Future<Database>? _openingDatabase;` sehingga pemanggilan paralel pertama sekalipun hanya membuka database satu kali.
  - **Fungsi wajib & query aman (`whereArgs`):**
    - `Future<Set<int>> semuaId()`: `db.query('favorit')` → memetakan `row['id'] as int` ke `Set<int>`.
    - `Future<void> tambah(int id)`: `db.insert('favorit', {'id': id}, conflictAlgorithm: ConflictAlgorithm.ignore)` — menjamin **0 duplikasi ID** dan tidak melempar error `UNIQUE constraint` saat tap cepat.
    - `Future<void> hapus(int id)`: `db.delete('favorit', where: 'id = ?', whereArgs: [id])` — wajib memakai `whereArgs`, tidak menggabung string SQL.

### C. Provider — `lib/providers/favorit_provider.dart`
- **Kelas:** `class FavoritProvider extends ChangeNotifier`.
- **State internal & getter publik:**
  - `final FavoritStorage _storage;` (bawaan: `DbHelper.instance`).
  - `final Set<int> _ids = <int>{};` (dipaparkan read-only via `Set<int> get ids => Set.unmodifiable(_ids);`).
  - `final Set<int> _sedangDiproses = <int>{};` (kunci per-ID untuk mencegah *race condition* ketika ikon hati ditekan berkali-kali dengan cepat; dipaparkan via `bool isSedangDiproses(int id) => _sedangDiproses.contains(id);`).
  - `bool _isLoading = false;` (`bool get isLoading => _isLoading;`) — menandakan proses `muat()` sedang berjalan.
  - `bool _sudahDimuat = false;` (`bool get sudahDimuat => _sudahDimuat;`) — menandakan siklus pemuatan awal sudah selesai minimal satu kali.
  - `String? _loadError;` (`String? get loadError => _loadError;`) — menyimpan pesan error apabila `muat()` gagal membaca SQLite.
  - `String? _toggleError;` (`String? get toggleError => _toggleError;`) — menyimpan pesan error terakhir apabila operasi `tambah` atau `hapus` di `toggle(id)` gagal, disertai `void clearToggleError()`.
  - `final Set<int> _ditambahSaatMuat = <int>{};` dan `final Set<int> _dihapusSaatMuat = <int>{};` — penyangga perlindungan *anti-overwrite* selama proses `muat()` berlangsung.
- **Status Pemuatan Awal — `Future<void> muat()`:**
  1. Jika `_isLoading` sudah `true`, segera `return` agar tidak terjadi dua pemuatan bersamaan.
  2. Set `_isLoading = true;`, `_loadError = null;`, bersihkan `_ditambahSaatMuat` & `_dihapusSaatMuat`, lalu panggil `notifyListeners()` agar UI segera menampilkan status loading dan menonaktifkan aksi `toggle`.
  3. Di dalam blok `try`:
     - Baca data dari database: `final dariDb = await _storage.semuaId();`.
     - **Perlindungan agar `muat()` tidak menimpa perubahan favorit selama pemuatan:**
       - Lapisan 1 (pencegahan): selama `_isLoading == true`, UI menonaktifkan tombol favorit dan `toggle(id)` langsung menolak eksekusi baru sehingga tidak ada `toggle` yang bertabrakan dengan `muat()`.
       - Lapisan 2 (penggabungan aman): apabila suatu mutasi tetap selesai ketika `muat()` sedang menunggu hasil DB (misalnya `muat()` dipanggil ulang saat operasi sebelumnya belum rampung), `muat()` menyusun state akhir secara aman dengan menggabungkan hasil DB dan jejak mutasi selama pemuatan: `final hasil = Set<int>.from(dariDb)..addAll(_ditambahSaatMuat)..removeAll(_dihapusSaatMuat);`, lalu memperbarui `_ids` dengan `hasil` (bukan langsung menimpa mentah dengan `dariDb`).
  4. Di dalam blok `catch (e)` (menangkap `Object`, tidak membiarkan *unhandled asynchronous exception*):
     - Set `_loadError = 'Gagal memuat daftar favorit. Silakan coba lagi.';`.
     - Biarkan `_ids` yang sudah ada tetap utuh (tidak dihapus/dirusak) agar aplikasi tidak crash.
  5. Di dalam blok `finally`:
     - Bersihkan `_ditambahSaatMuat` dan `_dihapusSaatMuat`.
     - Set `_isLoading = false;` dan `_sudahDimuat = true;`.
     - Panggil `notifyListeners()` agar UI pasti keluar dari kondisi loading (baik saat sukses maupun gagal).
- **Pembacaan Status — `bool isFavorit(int id)`:**
  - Mengembalikan `_ids.contains(id)`.
- **Penanganan Kegagalan SQLite & Mutasi Aman — `Future<bool> toggle(int id)`:**
  - Mengembalikan `Future<bool>`: `true` jika operasi DB + pembaruan state berhasil; `false` jika diblokir oleh guard atau jika operasi SQLite gagal.
  - Urutan eksekusi wajib:
    1. **Guard pemuatan awal & anti-duplikasi:** jika `_isLoading || _sedangDiproses.contains(id)` → segera `return false;` tanpa memodifikasi `_ids` maupun menulis ke database.
    2. Tambahkan `id` ke `_sedangDiproses`, reset `_toggleError = null;`, dan panggil `notifyListeners()` (tombol pada ID tersebut terkunci sementara selama operasi asinkron berjalan).
    3. Catat kondisi awal `final sedangFavorit = _ids.contains(id);` di dalam blok `try`:
       - Jika `sedangFavorit`: jalankan `await _storage.hapus(id);`, dan **hanya setelah `await` berhasil**, lakukan `_ids.remove(id);` (serta jika `_isLoading`, catat ke `_dihapusSaatMuat`).
       - Jika belum favorit: jalankan `await _storage.tambah(id);`, dan **hanya setelah `await` berhasil**, lakukan `_ids.add(id);` (serta jika `_isLoading`, catat ke `_ditambahSaatMuat`).
       - Kembalikan `true`.
    4. Di dalam blok `catch (e)` (menangkap seluruh exception dari `tambah` maupun `hapus`, tanpa membiarkan *unhandled asynchronous exception*):
       - **State `_ids` tidak diubah sama sekali** karena mutasi hanya terjadi setelah `await` sukses, sehingga state memori dan SQLite tidak pernah tidak sinkron.
       - Set `_toggleError = sedangFavorit ? 'Gagal menghapus favorit. Coba lagi.' : 'Gagal menyimpan favorit. Coba lagi.';`.
       - Kembalikan `false`.
    5. Di dalam blok `finally`:
       - **Selalu** lepaskan kunci `_sedangDiproses.remove(id);` (tidak mungkin macet meskipun exception terjadi).
       - Panggil `notifyListeners()` agar `DetailScreen` dan `FavoritScreen` selalu mencerminkan state terbaru dan melepas status sibuk tombol.

### D. Integrasi Tampilan
1. **`lib/main.dart`:**
   - Tambahkan parameter opsional `final FavoritStorage? favoritStorage;` pada `JelajahRiauApp` (default `null` → otomatis memakai `DbHelper.instance` di aplikasi produksi; tetap bersih, `main()` tetap `runApp(const JelajahRiauApp())`).
   - Bungkus `MaterialApp` dengan `ChangeNotifierProvider<FavoritProvider>(create: (_) => FavoritProvider(storage: favoritStorage)..muat(), child: MaterialApp(...))`.
   - Karena `ChangeNotifierProvider` berada di atas `MaterialApp`, instance `FavoritProvider` tetap hidup saat navigasi `push`, `pushReplacement`, maupun logout `pushAndRemoveUntil`.
2. **`lib/screens/detail_screen.dart`:**
   - **AppBar:** Tambahkan `actions` berisi 1 `IconButton` hati (`key: const Key('detail_favorit_btn')`):
     - Membaca provider via `final favorit = context.watch<FavoritProvider>();`, `final isFav = favorit.isFavorit(kabKota.id);`, dan `final sedangSibuk = favorit.isLoading || favorit.isSedangDiproses(kabKota.id);`.
     - **Status loading / terkunci:**
       - Selama `favorit.isLoading`: tombol dinonaktifkan (`onPressed: null`), menampilkan indikator loading ringkas `SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))` dengan tooltip `'Memuat status favorit...'` sehingga pengguna tidak dapat menjalankan `toggle` yang bertabrakan dengan `muat()`.
       - Selama `favorit.isSedangDiproses(kabKota.id)`: tombol dinonaktifkan sementara (`onPressed: null`) dengan ikon hati saat ini agar tidak terjadi tap beruntun menumpuk.
     - **Status siap:**
       - Ikon: `isFav ? Icons.favorite : Icons.favorite_border`, warna `isFav ? colorScheme.error : colorScheme.onSurfaceVariant`, tooltip `'Hapus dari favorit'` / `'Tambah ke favorit'`.
       - **Aksi tap + mekanisme umpan balik kegagalan SQLite (`SnackBar`):**
         ```dart
         final provider = context.read<FavoritProvider>();
         final berhasil = await provider.toggle(kabKota.id);
         if (!context.mounted) return;
         if (!berhasil && provider.toggleError != null) {
           ScaffoldMessenger.of(context)
             ..hideCurrentSnackBar()
             ..showSnackBar(
               SnackBar(content: Text(provider.toggleError!)),
             );
         }
         ```
   - **Urutan vertikal isi `SingleChildScrollView`** (selaras desain FigCraft `07-detail-bengkalis-favorit.png`, **tanpa `CuacaCard` P12**):
     1. Header Banner (`primaryContainer`, `Icons.location_city`, `kabKota.namaLengkap`).
     2. Info Card (2 `ListTile`: Ibu Kota & Koordinat).
     3. Deskripsi Card (`Tentang Wilayah` + `kabKota.deskripsi`).
     4. Tombol penuh **`Baca di Wikipedia`** (`FilledButton.icon`, `Icons.open_in_new`, `StadiumBorder`, `height: 48–50 dp`).
     5. Tombol penuh **`Telepon`** (`OutlinedButton.icon`, `Icons.phone_outlined`, `StadiumBorder`, `height: 48–50 dp`).
3. **`lib/screens/favorit_screen.dart`:**
   - Membaca state via `final favorit = context.watch<FavoritProvider>();`.
   - Menyaring data lengkap dari sumber resmi dosen:
     `final daftarFavorit = daftarKabKota.where((item) => favorit.isFavorit(item.id)).toList();`
   - **Empat kondisi tampilan yang ditangani secara eksplisit:**
     1. **Sedang memuat awal (`favorit.isLoading`):** tampilkan `Center` berisi `CircularProgressIndicator` dan teks singkat `'Memuat daftar favorit...'` (`colorScheme.onSurfaceVariant`).
     2. **Gagal memuat awal (`favorit.loadError != null && daftarFavorit.isEmpty`):** tampilkan `Center` berisi ikon `Icons.error_outline`, pesan `favorit.loadError!`, dan tombol `OutlinedButton.icon` **`Coba lagi`** yang memanggil `context.read<FavoritProvider>().muat()` sehingga kegagalan SQLite saat startup tetap tertangani ramah tanpa crash.
     3. **Kosong tanpa error (`daftarFavorit.isEmpty`):** tampilkan empty state `"Belum ada favorit"` di tengah layar (`s06-favorit-kosong.png`).
     4. **Terisi (`04-favorit-terisi.png`):** tampilkan teks keterangan singkat `"Wilayah Riau yang Anda simpan di perangkat"` + `ListView.builder` menggunakan **`KabKotaCard`** yang sudah ada (`lib/widgets/kab_kota_card.dart`), dengan `onTap` menuju `DetailScreen(kabKota: item)` via `Navigator.push`.

### E. Integrasi Native (`url_launcher`, `kontak.dart`, & `AndroidManifest.xml`)
1. **`lib/data/kontak.dart` (baru):**
   ```dart
   // lib/data/kontak.dart
   const String nomorContoh = '081234567890'; // nomor contoh untuk latihan
   ```
2. **Pembentukan URI & Pemanggilan `url_launcher` di `DetailScreen`:**
   - **Wikipedia:**
     ```dart
     final slug = kabKota.namaLengkap.replaceAll(' ', '_');
     final uri = Uri.https('id.wikipedia.org', '/wiki/$slug');
     final berhasil = await launchUrl(uri, mode: LaunchMode.externalApplication);
     ```
     Contoh untuk Siak (`namaLengkap: 'Kabupaten Siak'`) → `https://id.wikipedia.org/wiki/Kabupaten_Siak`.
   - **Telepon (hanya membuka dialer, tidak langsung menelepon):**
     ```dart
     final uri = Uri(scheme: 'tel', path: nomorContoh);
     final berhasil = await launchUrl(uri, mode: LaunchMode.externalApplication);
     ```
   - **Penanganan gagal + `mounted` check:**
     Jika `!berhasil` (atau terjadi `PlatformException`), periksa `if (!context.mounted) return;` lalu tampilkan `SnackBar` (mis. `'Tidak bisa membuka halaman Wikipedia'` / `'Tidak bisa membuka aplikasi telepon'`).
   - Untuk mendukung pengujian unit/widget tanpa bergantung pada OS, fungsi peluncur URL dapat menerima opsional `Future<bool> Function(Uri, LaunchMode)?` atau diuji dengan `UrlLauncherPlatform.instance` mock di test (namun tetap dicatat tegas bahwa verifikasi browser & dialer asli wajib dilakukan di perangkat/emulator Android).
3. **`android/app/src/main/AndroidManifest.xml`:**
   - Menambahkan `<intent>` baru ke dalam blok `<queries>` yang sudah ada (mempertahankan `ACTION_PROCESS_TEXT` bawaan Flutter):
     ```xml
     <queries>
         <intent>
             <action android:name="android.intent.action.PROCESS_TEXT"/>
             <data android:mimeType="text/plain"/>
         </intent>
         <intent>
             <action android:name="android.intent.action.VIEW" />
             <data android:scheme="https" />
         </intent>
         <intent>
             <action android:name="android.intent.action.DIAL" />
             <data android:scheme="tel" />
         </intent>
         <intent>
             <action android:name="android.intent.action.VIEW" />
             <data android:scheme="tel" />
         </intent>
     </queries>
     ```
   - **DILARANG** menambahkan `<uses-permission android:name="android.permission.CALL_PHONE" />` karena tombol Telepon hanya membuka dialer (`ACTION_DIAL` / `tel:`), bukan langsung melakukan panggilan otomatis.

### F. Rencana Pengujian (8 Kasus Resmi Jobsheet P11 Langkah 6)

#### Batasan Pengujian & Prinsip Pelaporan Jujur
1. **Batas penggunaan fake in-memory:** Implementasi fake in-memory `FavoritStorage` **hanya** digunakan untuk pengujian otomatis di Dart VM (`flutter test`) guna menguji logika `FavoritProvider`, status `isLoading`, guard `_sedangDiproses`, penanganan kegagalan SQLite + `SnackBar`, tampilan widget, dan alur navigasi.
2. **Larangan klaim SQLite native dari pengujian fake:** Lulusnya pengujian otomatis dengan fake in-memory **tidak boleh** dilaporkan atau diklaim sebagai bukti bahwa SQLite native (`sqflite`, pembukaan file `jelajah_riau.db`, insert/delete nyata) berfungsi pada Android.
3. **Kewajiban uji manual Kasus 3 (persistensi aplikasi):** **Kasus 3** tetap wajib diuji secara manual di emulator atau perangkat Android nyata dengan **menutup aplikasi sepenuhnya** (swipe dari *Recent Apps* / force-stop) lalu membukanya kembali untuk membuktikan data di `jelajah_riau.db` benar-benar bertahan.
4. **Kewajiban uji manual Kasus 6 dan 7 (browser & dialer nyata):** **Kasus 6** (*Baca di Wikipedia*) dan **Kasus 7** (*Telepon*) tetap wajib diverifikasi secara manual menggunakan **browser Android nyata** dan **dialer Android nyata**. Mock `url_launcher` di Dart VM hanya memverifikasi URI, `LaunchMode.externalApplication`, dan `SnackBar` kegagalan.
5. **Status `PENDING` wajib dicatat jujur:** Karena host macOS saat ini belum memiliki Android SDK / AVD (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`), seluruh pengujian manual Android yang belum dapat dijalankan pada host ini **wajib dicatat secara eksplisit berstatus `PENDING`** di `LAPORAN_PENGUJIAN_P11.md` sampai diverifikasi langsung pada Android.

#### Matriks 8 Kasus Pengujian Jobsheet P11

| No | Yang Dicoba (Jobsheet P11) | Hasil yang Diharapkan | Cakupan Otomatis di Dart VM (`flutter test` — Fake/Mock) | Cakupan Wajib Manual Android (Emulator/HP) | Status Target pada Host Tanpa Android SDK |
| :-: | :--- | :--- | :--- | :--- | :---: |
| 1 | Di Detail Bengkalis, tap ikon hati | Ikon berubah penuh (`Icons.favorite`) | Verifikasi widget `Icons.favorite_border` → `Icons.favorite` + state `FavoritProvider` (fake in-memory) | Verifikasi visual, sentuhan, dan penulisan nyata ke SQLite di Android | Otomatis: diuji / Manual Android: **`PENDING`** |
| 2 | Buka tab Favorit | Bengkalis muncul (memakai `KabKotaCard`) | Verifikasi `FavoritScreen` menampilkan `KabKotaCard` Bengkalis via `context.watch` (fake in-memory) | Verifikasi tampilan & baca dari SQLite di Android | Otomatis: diuji / Manual Android: **`PENDING`** |
| 3 | Tutup aplikasi sepenuhnya (swipe dari *Recent Apps*), lalu buka lagi | Bengkalis masih ada di Favorit | Hanya simulasi logika muat ulang `FavoritProvider` terhadap fake storage (**bukan** bukti persistensi SQLite native) | **WAJIB manual Android:** tutup aplikasi sepenuhnya (swipe dari *Recent Apps* / force-stop) → buka ulang → verifikasi SQLite `jelajah_riau.db` benar-benar persisten | Otomatis: simulasi logika saja / Manual Android: **`PENDING`** |
| 4 | Tap hati lagi di Detail Bengkalis | Hilang dari Favorit tanpa restart | Verifikasi toggle off menghapus ID, memanggil `notifyListeners()`, dan tab Favorit kembali `"Belum ada favorit"` (fake in-memory) | Verifikasi penghapusan nyata di SQLite Android | Otomatis: diuji / Manual Android: **`PENDING`** |
| 5 | Tap hati berkali-kali dengan cepat | Tidak ada data dobel, tidak error | Verifikasi tap cepat beruntun dengan delay asinkron tiruan (`_sedangDiproses` guard + `Set<int>`) menghasilkan 0 duplikasi & 0 error (fake in-memory) | Verifikasi langsung di Android terhadap SQLite `jelajah_riau.db` (`ConflictAlgorithm.ignore`) | Otomatis: diuji / Manual Android: **`PENDING`** |
| 6 | Tap `"Baca di Wikipedia"` di Detail Siak | Browser membuka halaman `https://id.wikipedia.org/wiki/Kabupaten_Siak` | Verifikasi URI `https://id.wikipedia.org/wiki/Kabupaten_Siak`, `LaunchMode.externalApplication`, dan `SnackBar` saat gagal (mock launcher) | **WAJIB manual Android:** verifikasi `<queries>` di Android 11+ dan **browser Android nyata** benar-benar membuka halaman Kabupaten Siak | Otomatis: mock URI saja / Manual Android: **`PENDING`** |
| 7 | Tap `"Telepon"` | Aplikasi telepon (dialer) terbuka, nomor `081234567890` terisi, belum menelepon | Verifikasi URI `tel:081234567890`, `LaunchMode.externalApplication`, dan `SnackBar` saat gagal (mock launcher) | **WAJIB manual Android:** verifikasi **dialer Android nyata** terbuka dengan nomor `081234567890` terisi, belum menelepon, tanpa permission `CALL_PHONE` | Otomatis: mock URI saja / Manual Android: **`PENDING`** |
| 8 | Keluar (logout), lalu login lagi | Favorit masih ada | Verifikasi alur `ProfilScreen` → Keluar (`pushAndRemoveUntil`) → `LoginScreen` → login ulang → tab Favorit masih menampilkan Bengkalis (fake in-memory) | Verifikasi end-to-end dengan SQLite nyata di Android | Otomatis: diuji / Manual Android: **`PENDING`** |

#### Pengujian Otomatis Tambahan untuk Reliabilitas `FavoritProvider` (Dart VM)
- Kegagalan `storage.tambah(id)` dan `storage.hapus(id)` melempar exception → tidak ada *unhandled asynchronous exception*, `Set<int>` tidak berubah, `_sedangDiproses` dilepas melalui `finally` (percobaan berikutnya tetap bisa berjalan), `toggle(id)` mengembalikan `false`, dan `DetailScreen` menampilkan `SnackBar`.
- Status pemuatan awal (`isLoading == true`) selama `muat()` berlangsung → `FavoritScreen` menampilkan `CircularProgressIndicator`, tombol hati `DetailScreen` nonaktif, dan `toggle(id)` ditolak agar tidak bertabrakan dengan `muat()`.
- Perlindungan *anti-overwrite* saat `muat()` selesai → perubahan favorit yang terjadi selama pemuatan tidak tertimpa oleh hasil snapshot lama.
- Kegagalan `storage.semuaId()` saat `muat()` → tidak crash, `isLoading` kembali `false`, `loadError` terisi, dan `FavoritScreen` menampilkan pesan error + tombol `Coba lagi` yang berhasil memuat ulang ketika storage pulih.

---

## 4. Daftar File yang Akan Dibuat dan Diubah (Saat Implementasi Disetujui)

### File Baru
1. `lib/data/db_helper.dart` — kontrak `FavoritStorage` + singleton SQLite `DbHelper` (`jelajah_riau.db`, tabel `favorit`, `semuaId`, `tambah`, `hapus` dengan `whereArgs`).
2. `lib/data/kontak.dart` — konstanta `const String nomorContoh = '081234567890';`.
3. `lib/providers/favorit_provider.dart` — `ChangeNotifier` dengan `Set<int>`, `isLoading`, `loadError`, `toggleError`, `muat()` (anti-overwrite & tangkap error), `isFavorit(id)`, `Future<bool> toggle(id)` (tangkap exception `tambah`/`hapus`, mutasi state hanya setelah DB sukses, lepas `_sedangDiproses` di `finally`), dan proteksi race condition.
4. `test/p11_favorit_native_test.dart` — pengujian otomatis unit & widget di Dart VM (fake in-memory & mock launcher) untuk `FavoritProvider` (termasuk status `isLoading`, error handling `muat`/`tambah`/`hapus`, pelepasan `_sedangDiproses`, anti-overwrite), `DetailScreen` (`SnackBar` gagal & tombol nonaktif saat loading), `FavoritScreen` (loading, error + `Coba lagi`, kosong, terisi), rapid tap, logout/login persistence, serta URI Wikipedia/Telepon.
5. `test/p11_screenshots_test.dart` — perekaman screenshot tampilan P11 (`docs/testing/P11/screenshots/`: Detail hati penuh + tombol Wikipedia/Telepon, Tab Favorit terisi, Tab Favorit kosong).
6. `docs/testing/P11/LAPORAN_PENGUJIAN_P11.md` & `docs/testing/P11/AUDIT_KODE_P11.md` (termasuk tabel verifikasi package pub.dev, catatan error, pemisahan tegas hasil Dart VM vs status `PENDING` uji manual Android untuk Kasus 3, 6, 7, dan tabel audit 7 poin Langkah 7).

### File yang Akan Diubah
1. `pubspec.yaml` & `pubspec.lock` — melalui `flutter pub add sqflite path provider url_launcher` (tanpa mengetik versi manual).
2. `android/app/src/main/AndroidManifest.xml` — menambahkan `<intent>` `https` dan `tel` di dalam `<queries>` yang sudah ada (tanpa `CALL_PHONE`).
3. `lib/main.dart` — membungkus `MaterialApp` dengan `ChangeNotifierProvider<FavoritProvider>` + memanggil `muat()`.
4. `lib/screens/detail_screen.dart` — menambahkan `IconButton` hati di `AppBar` (termasuk kondisi nonaktif/loading saat `isLoading`/`isSedangDiproses` dan `SnackBar` bila toggle SQLite gagal) + tombol `"Baca di Wikipedia"` dan `"Telepon"` + penanganan gagal `SnackBar`.
5. `lib/screens/favorit_screen.dart` — menghubungkan `context.watch<FavoritProvider>()` untuk menampilkan tampilan loading (`isLoading`), tampilan error + tombol `Coba lagi` (`loadError`), `KabKotaCard` dari `daftarKabKota`, atau `"Belum ada favorit"`.
6. Penyesuaian kompatibilitas minimal pada `test/` P8–P10 (`test/widget_test.dart`, `test/p8_screenshots_test.dart`, `test/p9_auth_test.dart`, `test/p9_screenshots_test.dart`, `test/p10_navigation_test.dart`, `test/p10_screenshots_test.dart`) bila `JelajahRiauApp()` membutuhkan injeksi fake `FavoritStorage` pada lingkungan `flutter test` Dart VM.
7. `LOG_PROMPT.md` — catatan faktual implementasi, error yang muncul (jika ada), dan hasil pengujian P11.

---

## 5. Analisis Risiko & Strategi Mitigasi

| No | Risiko | Dampak | Strategi Mitigasi |
| :-: | :--- | :--- | :--- |
| 1 | **SQLite (`sqflite`) tidak berjalan di Web maupun Dart VM `flutter test`** | Error `databaseFactory not initialized` atau `MissingPluginException` jika dijalankan di Chrome atau saat `flutter test` mem-pump `JelajahRiauApp()` | Targetkan eksekusi aplikasi nyata ke **Android** (emulator/HP) sesuai `BRIEF.md` & Jobsheet P11; sediakan injeksi opsional `FavoritStorage` di `JelajahRiauApp`/`FavoritProvider` agar test otomatis memakai fake in-memory tanpa package tambahan |
| 2 | **Host macOS saat ini belum memiliki Android SDK / AVD** | `flutter doctor` melaporkan `[✗] Android toolchain - Unable to locate Android SDK`; pengujian SQLite fisik pasca-restart, browser Wikipedia, dan dialer telepon belum bisa diverifikasi langsung di host ini | Pisahkan status **Widget Test Otomatis** vs **Uji Manual Android (PENDING)** secara jujur di laporan P11; siapkan langkah uji manual Android yang jelas begitu Android Studio/AVD atau HP Android terhubung |
| 3 | **Konfigurasi `AndroidManifest.xml` tidak lengkap atau salah** | Di Android 11+ (API 30+), `canLaunchUrl` / `launchUrl` untuk `https`/`tel` bisa gagal, atau penambahan `CALL_PHONE` melanggar audit Jobsheet | Gabungkan `<intent>` `VIEW`/`https`, `DIAL`/`tel`, dan `VIEW`/`tel` ke dalam blok `<queries>` eksisting tanpa menghapus `PROCESS_TEXT` dan **tanpa** `CALL_PHONE` |
| 4 | **Konflik dengan navigasi & state P10 (`IndexedStack` + `pushAndRemoveUntil`)** | Jika `ChangeNotifierProvider` diletakkan di dalam `HomeScreen`, logout (`pushAndRemoveUntil`) akan menghancurkan `FavoritProvider` sehingga state favorit hilang atau harus dibangun ulang | Letakkan `ChangeNotifierProvider<FavoritProvider>` di **atas `MaterialApp`** pada `lib/main.dart`, dan simpan data permanen di SQLite `jelajah_riau.db` (tidak dihapus saat logout), sehingga Kasus 8 (logout → login ulang) otomatis mempertahankan favorit |
| 5 | **Race condition saat pengguna mengetuk ikon hati berulang cepat (Kasus 5) atau saat pemuatan awal (`muat()`)** | Insert ganda, error `UNIQUE constraint failed`, state UI tertimpa `muat()`, atau guard terkunci permanen saat terjadi exception | Gunakan `isLoading` untuk memblokir `toggle()` selama `muat()`, penyangga mutasi selama pemuatan agar tidak tertimpa, guard per-ID `_sedangDiproses` yang selalu dilepas di `finally`, `try/catch` tanpa unhandled async exception, pembaruan `Set<int>` hanya setelah `await` DB sukses, `SnackBar` kegagalan di UI, dan `ConflictAlgorithm.ignore` di `DbHelper.tambah(id)` |
| 6 | **Kegagalan operasi SQLite saat pemuatan awal (`muat()`) atau simpan/hapus (`tambah`/`hapus`)** | Aplikasi crash akibat *unhandled async exception*, indikator loading macet selamanya, atau ikon hati tidak sinkron dengan isi database | Tangkap seluruh exception di `muat()` dan `toggle(id)`; pertahankan `_ids` tidak berubah saat DB gagal; pastikan `isLoading = false` & `_sedangDiproses.remove(id)` di `finally`; tampilkan error + tombol `Coba lagi` di `FavoritScreen` dan `SnackBar` kegagalan di `DetailScreen` |
| 7 | **Pengujian persistensi setelah proses aplikasi dihentikan penuh (Kasus 3) & batas fake in-memory** | Fake in-memory hanya memvalidasi logika Dart VM dan tidak membuktikan SQLite native bekerja; menekan tombol Back kadang hanya mengirim app ke background tanpa mematikan proses VM | Jangan pernah mengklaim pengujian fake sebagai bukti SQLite native berhasil; catat Kasus 3, 6, 7 sebagai `PENDING` di host tanpa Android SDK; saat perangkat/emulator Android tersedia, tutup penuh lewat *Recent Apps* (swipe) atau `adb shell am force-stop` lalu luncurkan ulang aplikasi untuk memverifikasi `jelajah_riau.db` |
| 8 | **`MissingPluginException` setelah `flutter pub add`** | Plugin native `sqflite` / `url_launcher` belum ter-register bila hanya melakukan *hot reload* | Wajib lakukan stop penuh lalu `flutter run` ulang (atau `flutter clean && flutter pub get` jika cache build lama bermasalah) |

---

## 6. Checklist Persetujuan Sebelum Implementasi P11

- [ ] Persetujuan rencana arsitektur `DbHelper` (`FavoritStorage`), `FavoritProvider`, `kontak.dart`, `DetailScreen`, `FavoritScreen`, dan `AndroidManifest.xml`.
- [ ] Jalankan `flutter pub add sqflite path provider url_launcher` (setelah disetujui).
- [ ] Implementasikan `db_helper.dart`, `kontak.dart`, `favorit_provider.dart`, pembaruan `main.dart`, `detail_screen.dart`, `favorit_screen.dart`, dan `AndroidManifest.xml`.
- [ ] Tulis `test/p11_favorit_native_test.dart` & `test/p11_screenshots_test.dart`, serta pastikan seluruh test P8–P11 lulus dan `flutter analyze` 0 issue.
- [ ] Susun laporan pengujian, catatan error, dan audit 7 poin P11 di `docs/testing/P11/`.
