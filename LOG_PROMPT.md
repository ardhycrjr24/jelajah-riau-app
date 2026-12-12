# Log Aktivitas & Prompt — Jelajah Riau

Catatan ini hanya merekam aktivitas nyata yang sudah dilakukan pada proyek ini.

## 2026-12-08 s.d. 2026-12-09 — Persiapan Lingkungan & Penataan Awal Workspace

1. **Setup Plugin & MCP FigCraft**
   - Plugin **Dart and Flutter** dan **Mobbin** dipasang di Antigravity.
   - Verifikasi **FigCraft v0.20.0** (`/Applications/FigCraft.app`, Universal Binary `x86_64` + `arm64`) beserta CLI resmi bawaannya (`/Applications/FigCraft.app/Contents/MacOS/figcraft-cli`).
   - Konfigurasi MCP resmi FigCraft dipasang di `~/.gemini/config/mcp_config.json` dengan root baca/tulis ke `/Users/ardhycrjr24/Documents/jelajah-riau-app` dan `/Users/ardhycrjr24/Documents/ArtCraft/Agents/FigCraft` (25 tools terdeteksi dan diuji pada canvas in-memory).
2. **Audit & Pemasangan Skills Workspace**
   - Dipasang ke `.agents/skills/`: `figcraft-design` (`dnviti/artcraft-skills`, MIT) dan `ui-ux-pro-max` (`nextlevelbuilder/ui-ux-pro-max-skill`, MIT).
   - Tidak dipasang: `flutter-ui-ux` (`ajianaz/skills-collection`, repositori archived & duplikat plugin resmi) dan `flutter-improve-design` (`kamranbekirovyz/skills`, khusus audit kode Flutter eksisting & butuh fetch eksternal).
3. **Audit Read-Only Struktur Proyek**
   - Melakukan inventarisasi direktori `jelajah-riau-app`, konfigurasi MCP/plugin/skills, file desain FigCraft, status Git, serta menemukan bahan resmi P8–P12 di folder akademik `PAK ASEP`.
4. **Penataan Awal Workspace & Inisialisasi Git**
   - Membuat struktur direktori `design/` (`scratch`, `final`, `exports`), `docs/` (`design`, `references`, `testing/P08`–`P12`), dan `assets/` (`images`, `icons`).
   - Menyalin `BRIEF.md` resmi P8 ke root proyek tanpa mengubah atau memindahkan file aslinya.
   - Membuat `.gitignore` selektif (standar Flutter + proteksi bukti pengujian P8–P12 + mempertahankan `.agents/skills/`).
   - Membuat kerangka dokumentasi awal faktual (`README.md`, `AGENTS.md`, `LOG_PROMPT.md`) dan menjalankan `git init` tanpa commit maupun remote.


## 2026-12-09 — Desain UI/UX (FigCraft) & Implementasi P8

5. **Desain UI/UX di FigCraft (`design/final/jelajah-riau.figcraft`)**
   - Membuat sistem desain Material 3 (`ColorScheme.fromSeed(seedColor: Colors.teal)`) gaya Premium Tourism dengan 4 halaman (`01 Foundations`, `02 Components`, `03 Screens — Core`, `04 States & Variations`), 38 variabel, dan 13 styles.
   - Merancang dan memverifikasi visual 7 layar utama serta 9 variasi state, mengekspor 18 PNG 2× ke `design/exports/`, dan menyusun `docs/design/DESIGN_SYSTEM.md` serta `docs/design/UI_UX_SPECIFICATION.md`.
6. **Inisialisasi Flutter & Implementasi P8**
   - Memverifikasi `Flutter 3.47.2 (stable)` dan `Dart 3.13.2`, lalu menjalankan `flutter create --project-name jelajah_riau --org id.ac.jelajahriau .` di root workspace tanpa menimpa `.gitignore`, `README.md`, `BRIEF.md`, maupun file desain.
   - Menyalin `kab_kota.dart` dan `kab_kota_data.dart` resmi dosen ke `lib/models/` dan `lib/data/`.
   - Mengimplementasikan khusus cakupan P8 (`lib/widgets/kab_kota_card.dart`, `lib/screens/detail_screen.dart`, `lib/screens/daftar_screen.dart`, `lib/main.dart`) menggunakan `setState` tanpa menambah package eksternal.
   - Menulis pengujian widget P8 (`test/widget_test.dart`, `test/p8_screenshots_test.dart`), lulus `flutter analyze` (0 issue), `dart fix --dry-run` (Nothing to fix), `flutter test` (seluruh 9 pengujian lulus), menangkap 4 screenshot aktual P8 ke `docs/testing/P08/screenshots/`, serta menyusun laporan pengujian dan audit kode di `docs/testing/P08/`.
7. **Final Review & Penutupan P8**
   - Melakukan verifikasi menyeluruh terhadap 6 file `lib/`, 2 file `test/`, `diff` terhadap berkas sumber dosen (`0` perbedaan), pemindaian manual pola API deprecated (`0` temuan aktual pada kode proyek), dan pemindaian kebocoran fitur P9–P12 (`0` temuan).
   - Menjalankan ulang `flutter pub get`, `flutter analyze` (`No issues found!`), dan `flutter test -r expanded` (`2` file test: `8` test di `test/widget_test.dart` + `1` test di `test/p8_screenshots_test.dart` = `9/9` lulus).
   - Memperbarui `docs/testing/P08/LAPORAN_PENGUJIAN_P08.md` dan `docs/testing/P08/AUDIT_KODE_P08.md` agar memisahkan temuan aktual vs latihan Slide 12, menjelaskan rincian 8 vs 9 test secara transparan, serta mencatat status **PENDING** pengujian Android langsung (emulator/HP fisik) beserta instruksi menjalankannya.


## 2026-12-09 — Implementasi & Pengujian P9 (Login & Registrasi)

8. **Implementasi P9 (`validators.dart`, `login_screen.dart`, `register_screen.dart`, `main.dart`)**
   - Membaca Jobsheet P9, PPTX P9, serta 5 desain FigCraft P9 (`01-login`, `02-registrasi`, `s01-login-loading`, `s02-login-error`, `s03-registrasi-error`).
   - Membuat fungsi validasi reusable di `lib/utils/validators.dart` (`validateEmail` dengan `trim()`, `validatePassword`, `validateNama`, `validateKonfirmasiPassword`) tanpa `value!`.
   - Mengimplementasikan `LoginScreen` (akun dummy `admin@jelajahriau.id` / `riau123`, `Future.delayed` 1 detik, `mounted` check, tombol & input nonaktif saat loading, `Navigator.pushReplacement` ke `DaftarScreen`, `SnackBar` `"Email atau password salah"`, ikon mata password, `dispose()` semua controller).
   - Mengimplementasikan `RegisterScreen` (simulasi tanpa database, `SnackBar` `"Registrasi berhasil (simulasi)"` + `Navigator.pop`, ikon mata password, `dispose()` semua 4 controller) dan mengubah `home:` di `lib/main.dart` menjadi `LoginScreen()`.
   - **Perbaikan pasca-inspeksi visual:** Menambahkan `ScaffoldMessenger.of(context).hideCurrentSnackBar();` pada `_bukaRegistrasi()` di `login_screen.dart` karena pada pemeriksaan screenshot awal ditemukan `SnackBar` error login masih bertahan saat berpindah ke `RegisterScreen`.
   - Menulis pengujian P9 (`test/p9_auth_test.dart`: 4 unit test + 15 widget test mencakup 10 kasus wajib Jobsheet + 2 kasus mandiri + integrasi P8; `test/p9_screenshots_test.dart`: 6 screenshot aktual ke `docs/testing/P09/screenshots/`) serta memperbarui alur login pada pengujian P8 (`test/widget_test.dart`, `test/p8_screenshots_test.dart`). Seluruh 29/29 test lulus dan `flutter analyze` 0 issue.


## 2026-12-09 — Perencanaan P10 (Langkah 1 Jobsheet — Tanpa Perubahan Kode)

9. **Perencanaan Navigasi & Struktur Proyek P10 (`docs/testing/P10/RENCANA_IMPLEMENTASI_P10.md`)**
   - Tahap ini **hanya perencanaan (Langkah 1 Jobsheet P10), bukan implementasi** — tidak ada kode aplikasi di `lib/` maupun `test/` yang dibuat atau diubah.
   - Membaca `Jobsheet P10 Navigasi dan Struktur Proyek.docx`, `P10 Navigasi dan Struktur Proyek.pptx` (termasuk peta alur Slide 4 dan struktur folder Slide 5), `BRIEF.md`, `AGENTS.md`, dokumentasi desain, serta mengaudit seluruh 9 berkas kode aktual di `lib/`.
   - Menyusun rencana struktur folder `lib/` (mempertahankan `daftar_screen.dart`, `widgets/kab_kota_card.dart`, dan `utils/validators.dart` tanpa duplikasi), peta alur navigasi 7 skenario, tabel alur data 4 item (`email`, `kabKota`, `nama`, `namaBaru`), arsitektur `HomeScreen`/`FavoritScreen`/`ProfilScreen`/`EditProfilScreen`, tabel perbandingan Jobsheet, daftar file target, risiko & strategi pengujian, serta checklist implementasi menunggu persetujuan pengguna.
10. **Implementasi & Pengujian P10 (`home_screen.dart`, `favorit_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`, `login_screen.dart`)**
    - Mengimplementasikan `HomeScreen` (`StatefulWidget`, menerima `String email`, `NavigationBar` M3 3 tab: Jelajah, Favorit, Profil, dibungkus `IndexedStack` agar state tidak hilang saat pindah tab).
    - Mengimplementasikan `FavoritScreen` (placeholder AppBar `"Favorit"` + `"Belum ada favorit"` tanpa fitur penyimpanan P11).
    - Mengimplementasikan `ProfilScreen` (`StatefulWidget`, `CircleAvatar`, nama awal sebelum `@`, email, tombol `Edit Nama` via `await Navigator.push<String>` dengan cek `mounted` & `null`, tombol `Keluar` dengan `AlertDialog` konfirmasi → `Navigator.pushAndRemoveUntil` ke `LoginScreen`).
    - Mengimplementasikan `EditProfilScreen` (`Form`, 1 `TextFormField` memakai `validateNama` dari `lib/utils/validators.dart`, tombol `Simpan` mengembalikan nama ter-trim lewat `Navigator.pop(context, namaBaru)`, controller di-dispose).
    - Memperbarui `LoginScreen` agar `Navigator.pushReplacement` membuka `HomeScreen(email: email)`.
    - Menulis `test/p10_navigation_test.dart` (8 kasus wajib Jobsheet + 3 kasus mandiri) dan `test/p10_screenshots_test.dart` (menangkap 5 PNG ke `docs/testing/P10/screenshots/`), lalu menyusun `LAPORAN_PENGUJIAN_P10.md` dan `AUDIT_KODE_P10.md`. Seluruh 41/41 test lulus dan `flutter analyze` 0 issue.


## 2026-12-09 — Audit, Perencanaan, Implementasi, & Pengujian P11 (Fitur Native & SQLite)

11. **Audit Kondisi Proyek, Verifikasi `pub.dev`, & Perencanaan P11 (`docs/testing/P11/RENCANA_IMPLEMENTASI_P11.md`)**
    - Membaca `Jobsheet P11 Fitur Native dan SQLite.docx`, `P11 Fitur Native dan SQLite.pptx`, `BRIEF.md`, serta kode aktual pasca checkpoint P10 (`52e96d9`).
    - Memverifikasi langsung 4 package wajib (`sqflite`, `path`, `provider`, `url_launcher`) melalui API dan halaman README resmi `pub.dev` (2026-12-09).
    - Melakukan revisi terbatas pada `RENCANA_IMPLEMENTASI_P11.md` sebelum implementasi untuk memperjelas: (1) penanganan kegagalan SQLite (`try/catch`, mutasi `Set<int>` pasca-sukses, `finally` untuk `_sedangDiproses`, `SnackBar` di UI), (2) status pemuatan awal (`isLoading`, pemblokiran `toggle` saat `muat()`, perlindungan *anti-overwrite*, tampilan loading & error + `Coba lagi`), dan (3) batasan tegas fake in-memory Dart VM vs uji manual Android (`PENDING`).
12. **Implementasi & Pengujian P11 (`db_helper.dart`, `kontak.dart`, `favorit_provider.dart`, `main.dart`, `detail_screen.dart`, `favorit_screen.dart`, `AndroidManifest.xml`)**
    - Memasang 4 package resmi melalui `flutter pub add sqflite path provider url_launcher` tanpa mengetik versi manual (`sqflite ^2.4.6`, `path ^1.9.1`, `provider ^6.1.5+1`, `url_launcher ^6.3.3`).
    - Membuat `lib/data/db_helper.dart` (kontrak `FavoritStorage` + singleton SQLite `DbHelper` untuk `jelajah_riau.db`, tabel `favorit(id INTEGER PRIMARY KEY)`, pembukaan database sekali dengan lock `_openingDatabase`, `ConflictAlgorithm.ignore`, dan `whereArgs`), `lib/data/kontak.dart` (`nomorContoh = '081234567890'`), serta `lib/providers/favorit_provider.dart` (`ChangeNotifier`, `Set<int>`, `isLoading`, `loadError`, `toggleError`, anti-overwrite, guard `_sedangDiproses` dilepas di `finally`, dan guard lifecycle `_isDisposed`).
    - Membungkus `MaterialApp` di `lib/main.dart` dengan `ChangeNotifierProvider<FavoritProvider>(lazy: false, ...)` sehingga favorit tetap bertahan lintas navigasi dan logout.
    - Memperbarui `lib/screens/detail_screen.dart` (tombol hati AppBar dengan status loading/sibuk dan `SnackBar` gagal, serta tombol `"Baca di Wikipedia"` dan `"Telepon"` menggunakan `launchUrl(uri, mode: LaunchMode.externalApplication)`) dan `lib/screens/favorit_screen.dart` (loading, error + `Coba lagi`, empty state `"Belum ada favorit"`, serta daftar `KabKotaCard` reusable).
    - Memperbarui `android/app/src/main/AndroidManifest.xml` dengan `<queries>` untuk skema `https` dan `tel` sambil mempertahankan `PROCESS_TEXT` dan tanpa menambah `CALL_PHONE`.
    - **Temuan & perbaikan selama pengujian:** (1) 3 test P10 sempat gagal di Dart VM karena `DbHelper.instance` memicu `MissingPluginException` yang ditangkap aman oleh `FavoritProvider.muat()` sehingga `FavoritScreen` menampilkan error; diselesaikan dengan menyuntikkan `test/helpers/fake_favorit_storage.dart` (khusus pengujian Dart VM) pada suite P8–P10 tanpa mengubah assertion lama. (2) `scrollUntilVisible` di `test/p11_screenshots_test.dart` sempat gagal karena menargetkan `Scrollable` milik `TextField` dan urutan `Kampar` sebelum `Siak`; diperbaiki agar menargetkan `ListView` di `DaftarScreen` dengan urutan `Bengkalis` → `Siak` → `Kampar`.
    - **Temuan audit final P11:** Pada audit baris-per-baris ditemukan `toggleError` belum dibersihkan saat `muat()` baru dimulai dan belum dikonsumsi setelah `SnackBar` ditampilkan di `DetailScreen`. Diperbaiki secara minimal pada `favorit_provider.dart` (`_toggleError = null;` di awal `muat()`) dan `detail_screen.dart` (`provider.clearToggleError()`), serta ditambahkan uji `P11-U09` dan perluasan `P11-U07` (`dispose()` saat `toggle()`) & `P11-W07`.
    - Menulis `test/p11_favorit_native_test.dart` (9 unit test + 9 widget test) dan `test/p11_screenshots_test.dart` (4 screenshot 2× di `docs/testing/P11/screenshots/`), menyusun `LAPORAN_PENGUJIAN_P11.md` & `AUDIT_KODE_P11.md` (skor 7/7 audit Langkah 7). Hasil akhir: `flutter analyze` 0 issue, `dart fix --dry-run` bersih, seluruh **60/60** pengujian otomatis P8–P11 lulus; verifikasi manual Android (Kasus 3, 6, 7 & screenshot browser Wikipedia) dicatat jujur berstatus **`PENDING`**.


## 2026-12-09 — Audit, Perencanaan, Implementasi, & Pengujian P12 (REST API Cuaca)

13. **Audit Pra-Implementasi, Verifikasi `http`, & Perencanaan P12 (`docs/testing/P12/RENCANA_IMPLEMENTASI_P12.md`)**
    - Membaca `BRIEF.md`, `Jobsheet P12 REST API dan Penilaian.docx`, `P12 REST API dan Penilaian.pptx`, `LAPORAN_PENGUJIAN_P11.md`, serta mengaudit repositori pada checkpoint P11 (`680497f`).
    - Memverifikasi package `http` langsung dari `pub.dev` (`1.6.0`, publisher `dart.dev`, skor `160/160`, `8,483` likes, mendukung Android).
    - Mengidentifikasi kebutuhan penambahan `<uses-permission android:name="android.permission.INTERNET" />` pada `android/app/src/main/AndroidManifest.xml`, penambahan `env.json` ke `.gitignore`, pembuatan `env.example.json`, serta penyesuaian selektor lebih spesifik pada `P11-W08` baris `687`.
14. **Implementasi & Pengujian P12 (`cuaca.dart`, `cuaca_service.dart`, `cuaca_card.dart`, `detail_screen.dart`, `AndroidManifest.xml`, `.gitignore`, `env.example.json`)**
    - Memasang package `http` melalui `flutter pub add http` (`^1.6.0`, tanpa package lain).
    - Menambahkan `env.json` ke `.gitignore`, membuat `env.example.json` berisi key placeholder (tanpa membuat `env.json` palsu), dan menambahkan permission `INTERNET` pada `android/app/src/main/AndroidManifest.xml` (tetap mempertahankan `<queries>` P11 dan tanpa `CALL_PHONE`).
    - Mengimplementasikan `lib/models/cuaca.dart` (`Cuaca` + `Cuaca.fromJson` dengan konversi aman `num` dan validasi `FormatException`), `lib/services/cuaca_service.dart` (`CuacaService` + `ambilCuaca`, `String.fromEnvironment('OWM_API_KEY')`, timeout 10 detik, 401, key kosong, kepemilikan `http.Client` terpisah agar `MockClient` tidak ditutup, dan pesan error tanpa URL/key), serta `lib/widgets/cuaca_card.dart` (`StatefulWidget`, `Future` di `initState`, `didUpdateWidget` saat koordinat berubah, retry via `setState`, `FutureBuilder` 3 keadaan, `Image.network` + `errorBuilder` fallback).
    - Mengintegrasikan `CuacaCard` di `lib/screens/detail_screen.dart` tepat di bawah Card info tanpa memicu refetch saat ikon hati favorit ditekan.
    - **Temuan & perbaikan selama implementasi:** (1) `flutter analyze` melaporkan 2 info `prefer_initializing_formals` di `CuacaService` — diperbaiki dengan initializing formal `this.apiKey` & `this.timeout`. (2) `test/p12_screenshots_test.dart` sempat gagal karena pending timer 10 detik dari `Completer` skenario loading yang belum selesai — diperbaiki dengan menyelesaikan `Completer` setelah screenshot loading tersimpan.
    - Menulis `test/p12_cuaca_test.dart` (8 unit test + 6 widget test via `MockClient`) dan `test/p12_screenshots_test.dart` (4 screenshot 2× ke `docs/testing/P12/screenshots/`), memperketat selektor `P11-W08` pada `test/p11_favorit_native_test.dart`, serta menyusun `LAPORAN_PENGUJIAN_P12.md` & `AUDIT_KODE_P12.md` (skor 6/6 audit Langkah 6). Hasil akhir: `flutter analyze` 0 issue, `dart fix --dry-run` bersih, seluruh **75/75** pengujian otomatis P8–P12 lulus di Dart VM; pengujian live OpenWeather/Android (Kasus 1–6 P12) serta 3 kasus manual P11 (Kasus 3, 6, 7) tetap dicatat jujur berstatus **`PENDING`**.


## Aktivitas 2026-12-11 — Implementasi P8 V2.1 (UI Editorial Melayu Lancang Kuning Non-Destruktif)
- **Konteks:** Melanjutkan dari checkpoint Git P12 (`main` @ `f86a5be`) setelah persetujuan visual desain V2.1 M4 `rev4` dan keputusan pengguna (`1A`, `2A`, `3A`, `4 oke`, `5A`).
- **Langkah 0 & Perencanaan:** Menyusun rencana perubahan file, klasifikasi file terlindungi, proteksi kontrak P9–P12, baseline SHA-256 (188 berkas), dan strategi rollback pada `docs/testing/P08/v2.1/RENCANA_IMPLEMENTASI_P08_V2.1.md`.
- **Aset Lokal (0 Package Baru):**
  - Mengunduh 7 berkas font static `.ttf` berlisensi SIL OFL 1.1 (`PlayfairDisplay-Regular/SemiBold/Bold.ttf` dan `Lato-Regular/Medium/SemiBold/Bold.ttf`) beserta berkas lisensi `OFL-*.txt` dari repositori resmi Google Fonts ke `assets/fonts/` dan memverifikasi tabel biner `OS/2` & `name`.
  - Menyalin dan mengoptimalkan 12 foto destinasi autentik terverifikasi (`≤ 1280 px`, `48,97 MB → 4,27 MB`) dari `design/v2.1/assets/photos/` ke `assets/images/` serta mendaftarkan `assets:` & `fonts:` pada `pubspec.yaml`.
- **Implementasi P8 V2.1:**
  - Membuat `lib/theme/app_theme.dart`, `lib/data/kab_kota_photos.dart`, dan `lib/widgets/pucuk_rebung_divider.dart`.
  - Memperbarui `lib/main.dart`, `lib/widgets/kab_kota_card.dart` (varian `wideLeft`, `wideRight`, `compact` tanpa ikon hati opsional), `lib/screens/daftar_screen.dart` (`setState`, `ListView.builder`, sticky header, *Hero Search Recovery*, Hero Istana Siak, empty state M4-06, footer 3 baris M4 `rev4`), dan `lib/screens/detail_screen.dart` (`SingleChildScrollView`, hero foto autentik + kredit lisensi, sticky AppBar, sambil mempertahankan `FavoritProvider`, `CuacaCard`, Wikipedia, dan Telepon P11–P12).
- **Koreksi Selama Pengujian Regresi:**
  - Memperbaiki overflow 7 px pada `KabKotaCard` di viewport pendek `800×600` menggunakan `ConstrainedBox` + `IntrinsicHeight`.
  - Mengisolasi tipografi `Playfair Display` & `Lato` khusus pada komponen P8 V2.1 agar test screenshot P10 V1 lama (`profil_screen.dart`) tetap bersih tanpa mengubah file P10.
  - Menggunakan `SingleChildScrollView` + sticky top bar dan `DecorationImage(AssetImage)` pada `DetailScreen` agar `ensureVisible` P11 (`P11-W04`/`P11-W05`) serta selector `find.byType(Image)` P12 (`P12-W01`) lulus 100% tanpa mengubah test P11–P12.
  - Memperluas `maxLines: 2` pada ringkasan kartu lebar dan baris kredit foto hero Detail pasca-inspeksi visual 6 PNG agar teks & lisensi `(CC BY-SA 4.0)` tampil utuh.
- **Verifikasi Akhir:** `flutter analyze` → `No issues found!` (0 error, 0 warning relevan, 0 deprecated, 0 info); `dart fix --dry-run` → `Nothing to fix!`; regresi otomatis (`REKOMENDASI TEKNIS`) → **78/78 lulus** (11 suite P8–P12); 6 screenshot Flutter Test Renderer (`393 × 852 dp @ 2x`) tersimpan di `docs/testing/P08/v2.1/screenshots/`. Uji manual 7 kasus P8 di emulator/HP Android tetap dicatat jujur berstatus **`PENDING`**.


## 2026-12-12 — V4 Concept B, Splash V2.1, Identitas Login, dan Verifikasi Final

15. **Penyelarasan antarmuka Home/Direktori/Detail ke V4 Concept B refined (13.16–13.56)**
    - Memperbarui `lib/screens/home_screen.dart`, `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart`, `lib/widgets/kab_kota_card.dart` (varian `atlasRow`), serta menambahkan `lib/widgets/atlas_buttons.dart` dan `lib/data/kab_kota_koridor.dart`.
    - Menambahkan `test/concept_b_atlas_test.dart` sebagai pengujian struktur atlas (koridor, kartu direktori, tombol).
    - Rujukan visual yang dipakai adalah *V4 Concept B refined* (`design/v4-hybrid-melayu/exports/14`–`16`), bukan V4 Tahap C hybrid (`08`–`12`) maupun V2.1 M4 Home/Detail. Keputusan ini dicatat pada `docs/design/RUJUKAN_DESAIN_FINAL.md`.

16. **Splash Screen V2.1 (Flutter + native Android)**
    - Menambahkan `lib/screens/splash_screen.dart` dengan komposisi: foto Pantai Pesona, scrim hijau hutan, crest Lancang Kuning, wordmark Playfair, motif songket, tagline, lokasi, dan progress intro.
    - Menambahkan `lib/widgets/jelajah_crest.dart` sebagai satu-satunya widget logo bersama untuk Splash dan Login (`assets/images/splash-crest.png`).
    - Aset baru: `assets/images/splash-crest.png`, `assets/images/splash-motif.png`, `assets/images/bengkalis-pantai-pesona-rupat.jpg`.
    - Resource native splash: `res/drawable-nodpi/` (5 PNG), `res/values-v31/styles.xml`, `res/values-night-v31/styles.xml`, `res/values/colors.xml`, serta pembaruan `res/drawable*/launch_background.xml` dan `res/values*/styles.xml`.
    - `lib/main.dart` menjalankan `JelajahRiauApp(showSplash: true)`; alur: native splash → intro 1.250 ms (+ jeda handoff 120 ms) → fade 320 ms → `LoginScreen`. `windowSplashScreenAnimationDuration = 0` pada Android 12+.

17. **Identitas LoginScreen V2.1**
    - `lib/screens/login_screen.dart` memakai crest kapal layar yang sama, latar Gading `#F4EBDD` (`ConceptBColors.ivoryBg`), judul Playfair Display hijau hutan, dan subjudul lama dipertahankan.
    - Ikon kompas generik dan kotak turquoise lama dihapus dari header. Proporsi crest responsif (`min(width × 0.27, height × 0.14)`, 84–112 dp) dengan komposisi ringkas pada layar < 700 dp.
    - Validasi, ikon mata, tombol `Masuk`, loading, dan navigasi `Daftar` tidak diubah.

18. **Pengujian dan Verifikasi**
    - Menambahkan `test/splash_v21_test.dart` dan `test/login_v21_test.dart`; memperbarui harness screenshot P8/P9 agar memuat font Playfair/Lato dan mem-*precache* crest.
    - `flutter analyze` → **No issues found**; `flutter test` → **97/97 lulus**.
    - Screenshot bukti P09 diregenerasi agar sesuai header login baru.
    - Verifikasi emulator `jelajah_riau_pixel` (Android 16/API 36, 1080×2400): cold start 2,6–3,8 detik, native splash tanpa layar putih, intro → Login → Home → Detail berjalan, toggle password dan navigasi `Daftar` berfungsi, `#F4EBDD` terverifikasi dari piksel, tidak ada overflow pada logcat.
    - Bukti lokal (di-*ignore* Git): `demo-output/final-verification/`, `demo-output/splash-v2.1/`, `demo-output/login-v21/`.

19. **Audit dan Pembersihan Repository (dokumentasi saja, tanpa mengubah kode)**
    - Menetapkan dua rujukan desain resmi (Splash/Login: V2.1 M4 `rev4` + branding M3; Home/Direktori/Detail/tombol: V4 Concept B refined) pada `docs/design/RUJUKAN_DESAIN_FINAL.md`.
    - Memperbarui `FINAL_COMPLIANCE_AUDIT.md` (RT-03 dan status Splash), `README.md`, `LOG_PROMPT.md`, `IMPLEMENTATION_HANDOFF.md`, dan `TAHAP_C_FINAL_SPECIFICATION.md` agar sesuai implementasi aktual.
    - Mempertahankan seluruh arsip desain V1–V4 beserta semua revisi `.figcraft` dan `assets/photos/`; `demo-output/` tetap di-*ignore*.
    - Tidak melakukan staging, commit, atau push.
