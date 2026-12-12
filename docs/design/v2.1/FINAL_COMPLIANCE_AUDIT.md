# Jelajah Riau V2.1 — Audit Kepatuhan Final (P8–P12)

**Tanggal Audit:** 11 Desember 2026
**Revisi Terakhir:** 12 Desember 2026 — RT-03 dan status Splash diperbarui; ditambahkan rujukan desain per area (`docs/design/RUJUKAN_DESAIN_FINAL.md`)
**Ruang Lingkup Desain:** Jelajah Riau V2.1 (`M1`–`M4 rev4`, status visual: `Approved — Visual Review Passed (M4 rev4)`)
**Master Desain Final M4:** `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft`
**Baseline Repositori Git Saat Audit:** Branch `main`, HEAD `f86a5be` *(kode Flutter baseline V1 P8–P12 tersedia; implementasi antarmuka V2.1 belum dimulai pada saat audit awal)*

> **Catatan Revisi 12 Desember 2026:** implementasi antarmuka telah diterapkan.
> Splash/Login mengikuti V2.1 M4 `rev4` + revisi branding M3, sedangkan
> Home/Direktori/Detail/komponen tombol mengikuti V4 Concept B refined
> (`docs/design/RUJUKAN_DESAIN_FINAL.md`). Verifikasi emulator mencakup cold
> start Splash → Login → Home → Detail; pengujian manual 42 kasus Jobsheet
> secara menyeluruh tetap dicatat terpisah di `docs/testing/P08`–`P12`.

---

## 1. Tujuan dan Ruang Lingkup

Dokumen ini mengaudit **kepatuhan spesifikasi desain UI/UX Jelajah Riau V2.1 (`M1`–`M4 rev4`)** serta **kesiapan implementasi** terhadap seluruh sumber primer perkuliahan **Pemrograman Multiplatform (P8–P12)**.

Batas klaim yang wajib ditegaskan:
- Audit ini memeriksa **kepatuhan desain dan kesiapan teknis implementasi**; status implementasi aktual per 12 Desember 2026 dicatat pada catatan revisi di atas dan pada RT-03.
- Keberadaan mockup FigCraft maupun ekspor PNG tidak dapat dijadikan bukti keberfungsian runtime (navigasi, validasi, persistensi SQLite, peluncuran aplikasi native, ataupun integrasi OpenWeather REST API).
- Meskipun repositori `main` (`f86a5be`) sudah memiliki implementasi fungsional baseline V1 P8–P12 dengan pengujian Dart VM, pada saat audit awal **penerapan desain V2.1 belum dikerjakan**. Per 12 Desember 2026 antarmuka telah diterapkan dan diuji otomatis (`flutter analyze` bersih, 97 test lulus) serta diverifikasi pada emulator untuk alur Splash–Login–Home–Detail; pengujian manual 42 kasus Jobsheet secara menyeluruh dan artefak fisik (foto sketsa kertas P8) tetap berstatus tertunda (*pending*) sampai didokumentasikan.

---

## 2. Sumber Primer yang Diperiksa

Seluruh berkas sumber primer berikut telah dibuka dan diperiksa langsung isinya (bukan sekadar mengandalkan ringkasan):

| No | Sumber Primer | Lokasi Aktual | Bagian Kunci yang Menjadi Dasar |
| --- | --- | --- | --- |
| 1 | `BRIEF.md` | `BRIEF.md` *(identik byte-per-byte dengan salinan dosen di folder `P8 Widget Lanjutan dan Spesifikasi UI/BRIEF.md`)* | Teknologi Flutter 3.xx stable/Dart 3, Material 3 seed `Colors.teal`, target Android, aturan `setState` → Provider mulai P11, larangan tambah package tanpa izin, struktur folder `lib/`, aturan kode & komentar Bahasa Indonesia. |
| 2 | Starter Code P8 | `lib/models/kab_kota.dart` & `lib/data/kab_kota_data.dart` *(diverifikasi `diff` identik dengan folder dosen `P8 Widget Lanjutan dan Spesifikasi UI/`)* | Definisi `KabKota` (`id`, `nama`, `jenis`, `ibukota`, `deskripsi`, `lat`, `lon`, `namaLengkap`) dan 12 entri `daftarKabKota`. |
| 3 | Jobsheet P8 & Slide P8 | `/Users/ardhycrjr24/Documents/01-AKADEMIK-RPL/Pemrograman Multiplatform/PAK ASEP/P8 Widget Lanjutan dan Spesifikasi UI/Jobsheet P8 Widget Lanjutan dan Spesifikasi UI.docx` & `.pptx` | Langkah 1–7, sketsa & tabel widget, spesifikasi Daftar & Detail, 7 kasus uji manual, audit deprecated (min. 3 temuan diperbaiki), tantangan opsional, rubrik 100%. |
| 4 | Jobsheet P9 & Slide P9 | `.../PAK ASEP/Jobsheet P9 Form dan Validasi.docx` & `P9 Form dan Validasi.pptx` | Tabel aturan validasi, **12 kasus uji** (10 baku + 2 buatan sendiri), akun dummy `admin@jelajahriau.id`/`riau123`, loading 1 detik, `pushReplacement`, `mounted`, `dispose`, registrasi simulasi, audit 7 poin (min. 6/7), tantangan opsional, rubrik 100%. |
| 5 | Jobsheet P10 & Slide P10 | `.../PAK ASEP/Jobsheet P10 Navigasi dan Struktur Proyek.docx` & `P10 Navigasi dan Struktur Proyek.pptx` | Rencana AI pra-coding & tabel pembanding, refactor `KabKotaCard`, `HomeScreen` (`NavigationBar` 3 tab + `IndexedStack`), `FavoritScreen` placeholder, `ProfilScreen` & `EditProfilScreen` (`await push`/`pop`), `pushAndRemoveUntil`, tabel alur data, 8 kasus uji, audit 7 poin, tantangan opsional, rubrik 100%. |
| 6 | Jobsheet P11 & Slide P11 | `.../PAK ASEP/Jobsheet P11 Fitur Native dan SQLite.docx` & `P11 Fitur Native dan SQLite.pptx` | Verifikasi 4 package di `pub.dev` (`sqflite`, `path`, `provider`, `url_launcher`), `flutter pub add`, `DbHelper` (`jelajah_riau.db`, `favorit(id)`, `whereArgs`, buka sekali), `FavoritProvider`, `kontak.dart`, Wikipedia & Telepon (`LaunchMode.externalApplication`, SnackBar gagal, `<queries>`, tanpa `CALL_PHONE`), 8 kasus uji (termasuk *force-close*), catatan error, audit 7 poin, tantangan opsional, rubrik 100%. |
| 7 | Jobsheet P12 & Slide P12 | `.../PAK ASEP/Jobsheet P12 REST API dan Penilaian.docx` & `P12 REST API dan Penilaian.pptx` | Verifikasi & `flutter pub add http`, `env.json` (`.gitignore`) & `env.example.json`, `String.fromEnvironment('OWM_API_KEY')`, `--dart-define-from-file=env.json`, `Cuaca`, `CuacaService` (timeout 10 detik, 401, key kosong), `CuacaCard` (`initState` + `FutureBuilder` 3 state di bawah Card info), permission `INTERNET`, 7 kasus uji, audit 6 poin, rubrik penilaian akhir (Demo 30, Modifikasi 30, Tanya Jawab 25, Artefak 15). |
| 8 | Dokumentasi Desain V2.1 | `docs/design/v2.1/DESIGN_SYSTEM.md`, `UI_UX_SPECIFICATION.md`, `PHOTO_ASSET_CREDITS.md`, `MILESTONE_2.md`, `MILESTONE_3.md`, `MILESTONE_4.md` | Palet Melayu Lancang Kuning + seed teal, tipografi, 13 foto asli terverifikasi Wikimedia Commons, seluruh layar M1–M4 `rev4`. |
| 9 | Konfigurasi Proyek Aktual | `pubspec.yaml`, `.gitignore`, `android/app/src/main/AndroidManifest.xml` | Verifikasi 5 package terpasang, entri `env.json` pada `.gitignore`, permission `INTERNET`, dan `<queries>` tanpa `CALL_PHONE`. |

### Keterbatasan Sumber yang Dicatat Secara Jujur
- **`docs/design/v2.1/MILESTONE_1.md` tidak tersedia sebagai berkas terpisah.** Dokumentasi Milestone 1 (Foundations, Splash Native/Animated, Home Jelajah awal V2.1) berada pada `docs/design/v2.1/DESIGN_SYSTEM.md` dan `docs/design/v2.1/UI_UX_SPECIFICATION.md`, sedangkan kurasi 13 foto Milestone 1.5 berada pada `docs/design/v2.1/PHOTO_ASSET_CREDITS.md`.
- **Pengujian perangkat/emulator Android langsung** belum dapat diverifikasi dalam audit dokumentasi ini karena sifat tugas hanya audit dokumen & kesiapan implementasi.

---

## 3. Klasifikasi Persyaratan

Setiap persyaratan pada audit lintas modul diklasifikasikan ketat ke dalam tiga kategori:
- **`WAJIB`:** Tertulis eksplisit pada `BRIEF.md`, langkah inti Jobsheet P8–P12, tabel uji/audit wajib, atau rubrik penilaian dosen.
- **`REKOMENDASI`:** Keputusan rekayasa/desain yang diperlukan untuk mencegah bug, memenuhi standar aksesibilitas/keamanan, atau mewujudkan maksud tugas tanpa melanggar kontrak.
- **`OPSIONAL`:** Tercantum pada bagian **D. Tantangan (opsional)** di Jobsheet atau peningkatan UX V2.1 non-wajib. Persyaratan `OPSIONAL` **tidak boleh** diubah statusnya menjadi `WAJIB`.

---

## 4. Audit Lintas Modul P8–P12

### 4.1. Modul P8 — Widget Lanjutan + Spesifikasi UI

| ID | Persyaratan | Kategori | Bukti Sumber | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| P8-01 | Dataset statis 12 kabupaten/kota Provinsi Riau (`daftarKabKota`) | `WAJIB` | `BRIEF.md`; Jobsheet P8 Langkah 1, 4, 6 (#1); `kab_kota_data.dart` | Terwakili penuh pada M2 (`01`) dan M4 (`01–03`) mengikuti urutan resmi ID 1–12 | `READY` | Tidak ada penambahan atau pengurangan wilayah pada desain V2.1 |
| P8-02 | Model `KabKota` dan struktur starter code tidak diubah sembarangan | `WAJIB` | `kab_kota.dart` komentar baris 3; Jobsheet P8 Langkah 1 | Seluruh teks nama, jenis, ibu kota, deskripsi, dan koordinat mengacu 100% pada `kab_kota_data.dart` | `READY` | Pemetaan foto lokal V2.1 harus ditaruh di utilitas/map terpisah (`Map<int, String>`) tanpa mengubah konstruktor starter `KabKota` |
| P8-03 | Pencarian berdasarkan `nama` secara *case-insensitive* (`setState`) | `WAJIB` | `BRIEF.md`; Jobsheet P8 Langkah 4 & 6 (#2–#4) | Terwakili pada M2 (`02` `"kam"`) & M4 (`04` fokus, `05` `"ro"` → 2 wilayah, `06` `"xyz"`) | `READY` | Desain tidak menambahkan filter kategori atau urutan di luar field `nama` |
| P8-04 | Kasus pencarian `kam`, `PEKAN`, reset/hapus, dan `xyz` aman | `WAJIB` | Jobsheet P8 Langkah 6 (#2, #3, #4, #7) | `kam` (M2 `02`), `xyz` + tombol `×` & `Reset pencarian` (M2 `03`, M4 `06`); `PEKAN` dibuktikan saat runtime | `READY` | Kasus `PEKAN` (huruf besar) dan transisi reset real-time wajib diuji di aplikasi |
| P8-05 | Layar Daftar (`DaftarScreen`) & Detail (`DetailScreen`), navigasi `Navigator.push` | `WAJIB` | Jobsheet P8 Langkah 3–5; Slide P8 #5–6 | Terwakili pada M2 (`01`, `04`) & M4 (`01`, `07` pressed → `08–09` Detail Rokan Hilir) | `READY` | Detail menampilkan nama, ibu kota, koordinat, dan deskripsi dengan `SingleChildScrollView` / `CustomScrollView` |
| P8-06 | State management menggunakan `setState` (belum Provider) | `WAJIB` | `BRIEF.md`; Slide P8 #8 | Terdokumentasi pada `MILESTONE_4.md` §7 | `READY` | Wajib dipertahankan pada P8–P10 |
| P8-07 | Widget pokok Jobsheet (`Scaffold`, `AppBar`, `TextField`, `ListView.builder`, `Card`, `ListTile`, `SingleChildScrollView`) & Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)` | `WAJIB` | `BRIEF.md`; Jobsheet P8 Langkah 2–5; Slide P8 #6 | Material 3 seed teal `#006A60` dipertahankan sebagai identitas utama; V2.1 memperkaya kartu dengan fotografi autentik | `READY WITH CONDITION` | Saat implementasi V2.1, pastikan komponen M3 & semantik struktur tetap memenuhi rubrik P8 tanpa package tambahan |
| P8-08 | 7 kasus uji manual P8 pada perangkat/emulator Android | `WAJIB` | Jobsheet P8 Langkah 6 (#1–#7) | Tidak relevan pada mockup statis | `READY WITH CONDITION` | Wajib dieksekusi manual pada emulator/HP Android setelah implementasi V2.1 |
| P8-09 | Audit `flutter analyze`, pola deprecated (`withOpacity`, `WillPopScope`, `headline6`, `RaisedButton`, `{Key? key}`), dan minimal 3 temuan audit diperbaiki | `WAJIB` | Jobsheet P8 Langkah 7 & Rubrik F (20%); Slide P8 #11–13 | Tidak relevan pada tahap desain | `READY WITH CONDITION` | Target analyzer: bebas error, bebas warning yang relevan, dan bebas temuan API deprecated (pesan `info` dicatat dan dievaluasi terpisah) + minimal 3 perbaikan audit terdokumentasi |
| P8-10 | Artefak kumpul P8: screenshot Daftar & Detail, **foto sketsa kertas** + tabel widget, log prompt (2–3 prompt + koreksi), tabel uji, tabel audit | `WAJIB` | Jobsheet P8 Bagian E & Rubrik F | Desain FigCraft tidak menggantikan foto sketsa kertas Langkah 2 | `READY WITH CONDITION` | **Perhatian:** Foto sketsa kertas fisik Langkah 2 masih perlu disediakan mahasiswa secara manual |
| P8-11 | Tombol ganti List ↔ Grid (`GridView.builder`) & pesan `"Tidak ditemukan"` saat kosong | `OPSIONAL` | Jobsheet P8 Bagian D (Tantangan opsional) | Pesan `"Tidak ditemukan"` + `Reset pencarian` dipakai pada M2 (`03`) & M4 (`06`); List ↔ Grid sengaja tidak ditambahkan | `READY` | Tetap berstatus `OPSIONAL`; kasus wajib #7 cukup tidak error saat daftar kosong |

---

### 4.2. Modul P9 — Form & Validasi + Kriteria Uji

| ID | Persyaratan | Kategori | Bukti Sumber | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| P9-01 | Login dummy `admin@jelajahriau.id` / `riau123`, salah → SnackBar `"Email atau password salah"` | `WAJIB` | Jobsheet P9 Bagian B, Langkah 3, Langkah 2 (#5) | Terwakili pada M3 (`03` Default tanpa password terisi, info demo halus di bawah; `07` Failed SnackBar) | `READY` | Kredensial demo tidak diisi otomatis ke field password |
| P9-02 | Simulasi loading 1 detik (`Future.delayed`), tombol nonaktif saat loading | `WAJIB` | Jobsheet P9 Langkah 2 (#7), Langkah 3, Langkah 6 (#6) | Terwakili pada M3 (`06-login-loading.png`: field nonaktif, spinner, label `Memproses...`) | `READY` | Cegah double-tap saat `_isLoading == true` |
| P9-03 | `Navigator.pushReplacement` setelah login benar & cek `if (!mounted) return;` setelah `await` | `WAJIB` | Jobsheet P9 Langkah 2 (#6), Langkah 3, Langkah 6 (#3); Slide P9 #9, #11 | Terdokumentasi pada `MILESTONE_3.md` §2 | `READY` | Pada P9 menuju `DaftarScreen`; pada P10 diubah menuju `HomeScreen(email: email)` |
| P9-04 | Registrasi simulasi (tanpa simpan akun): SnackBar `"Registrasi berhasil (simulasi)"` lalu `Navigator.pop` ke Login | `WAJIB` | Jobsheet P9 Langkah 2 (#10), Langkah 4 | Terwakili pada M3 (`08` Register Default, `10` kembali ke Login + SnackBar simulasi) | `READY` | Tidak membangun database akun atau backend |
| P9-05 | Validasi `lib/utils/validators.dart`: Email (wajib, format, `trim`), Password (wajib, min 6), Nama (wajib, min 3), Konfirmasi (sama dengan password) | `WAJIB` | Jobsheet P9 Langkah 1, 3, 4 | Pesan galat persis terwakili pada M3 (`05-login-validation-error.png` & `09-register-validation-error.png`) | `READY` | Mencakup pesan `"Email wajib diisi"`, `"Format email tidak valid"`, `"Password minimal 6 karakter"`, `"Nama minimal 3 karakter"`, `"Konfirmasi password tidak sama"` |
| P9-06 | Validator memakai `trim()` (email ber-spasi lolos) & mengembalikan `null` jika valid (tanpa `value!`) | `WAJIB` | Jobsheet P9 Langkah 1, Langkah 2 (#4), Langkah 6 (#1); Slide P9 #4, #11 | Tidak terlihat visual; wajib dibuktikan pada kode & uji manual #4 (didukung unit test sebagai rekomendasi teknis) | `READY` | Kritis untuk lulus kasus uji #4 |
| P9-07 | Seluruh `TextEditingController` di-`dispose()`, `obscureText: true`, `TextInputType.emailAddress` | `WAJIB` | Jobsheet P9 Langkah 6 (#2, #4, #5); Slide P9 #10–11 | Password bertitik (M3 `03`), mode terlihat (M3 `04`) | `READY` | Wajib diperiksa pada audit kode P9 |
| P9-08 | **12 kasus uji** berdasarkan Jobsheet P9 (10 baku + minimal 2 buatan sendiri), bukan 10 kasus ringkasan slide | `WAJIB` | Jobsheet P9 Langkah 2 (#1–#12) & Rubrik F (25%) | Tidak relevan pada mockup | `READY WITH CONDITION` | Wajib isi kolom `✓/✗` dan alasan jujur untuk seluruh 12 kasus saat uji |
| P9-09 | Audit kode 7 poin (minimal 6/7 benar), screenshot (Login, Registrasi, min 1 error), log prompt + prompt perbaikan | `WAJIB` | Jobsheet P9 Langkah 6, Bagian E, Rubrik F | Desain M3 sudah mencakup seluruh layar referensi visual | `READY WITH CONDITION` | Bukti screenshot aplikasi berjalan pada Android tetap diperlukan saat implementasi |
| P9-10 | Ikon mata toggle password & `autovalidateMode` | `OPSIONAL` | Jobsheet P9 Bagian D (Tantangan opsional) | Ikon mata ditampilkan pada M3 (`03`, `04`) | `READY` | Tetap diklasifikasikan `OPSIONAL` sesuai Jobsheet |

---

### 4.3. Modul P10 — Navigasi + Struktur Proyek

| ID | Persyaratan | Kategori | Bukti Sumber | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| P10-01 | Rencana arsitektur & alur layar dibuat AI sebelum coding, dibandingkan terhadap tabel 5 poin Jobsheet | `WAJIB` | Jobsheet P10 Langkah 1 & Rubrik F (20%); Slide P10 #3–5 | Tidak relevan pada desain visual | `READY` | Rencana tertulis + tabel perbandingan 5 poin wajib tersedia sebelum coding tahap P10 |
| P10-02 | Refactoring item kartu menjadi `lib/widgets/kab_kota_card.dart` (`KabKotaCard`) | `WAJIB` | Jobsheet P10 Langkah 2; Slide P10 #10 | Terwakili pada komponen master `Card / Destination — Wide`, `Compact`, & `Wide Pressed` | `READY` | Dipakai ulang lintas `DaftarScreen` dan `FavoritScreen` |
| P10-03 | `HomeScreen` (`StatefulWidget`, terima `String email`) dengan Material 3 **`NavigationBar`** tepat **3 tab** (`Jelajah`, `Favorit`, `Profil`) | `WAJIB` | Jobsheet P10 Langkah 3, Langkah 7 (#1); Slide P10 #9 | Terwakili konsisten pada M1, M2, M3 (`11–14`, `17–18`), dan M4 (`01–07`) | `READY` | Dilarang memakai `BottomNavigationBar` lama atau menambah tab ke-4 |
| P10-04 | Isi tab dibungkus **`IndexedStack`** agar pencarian & nama profil tidak hilang saat pindah tab | `WAJIB` | Jobsheet P10 Langkah 3, Langkah 6 (#3, #7), Langkah 7 (#2); Slide P10 #9 | Alur persistensi pencarian terdokumentasi pada M4 (`05 → 07 → 08/09 → Back → 05`) & nama pada M3 (`17`) | `READY` | Wajib dibuktikan secara fungsional pada uji manual runtime Android (didukung widget test sebagai rekomendasi teknis) |
| P10-05 | `FavoritScreen` placeholder pada tahap P10: AppBar `"Favorit"`, teks `"Belum ada favorit"` di tengah | `WAJIB` | Jobsheet P10 Langkah 3, Langkah 6 (#4) | Terwakili pada M3 (`12-favorit-empty.png`) | `READY` | Fitur SQLite baru diaktifkan saat masuk tahap P11 |
| P10-06 | `ProfilScreen` (CircleAvatar, nama awal sebelum `@`, email, tombol `Edit nama` & `Keluar`) dan `EditProfilScreen` (Form 1 `TextFormField`, `validators.dart`, `dispose`) | `WAJIB` | Jobsheet P10 Langkah 4, Langkah 7 (#5) | Terwakili pada M3 (`14`, `15`, `16`, `17` + revisi branding M3 terpisah) | `READY` | Nama awal diambil dari `email.split('@').first` |
| P10-07 | Alur `await Navigator.push<String>` → `Navigator.pop(context, namaBaru)`, cek `null` dan `if (!mounted) return;` | `WAJIB` | Jobsheet P10 Langkah 4, Langkah 6 (#5–#6), Langkah 7 (#3–#4); Slide P10 #8 | Terdokumentasi pada `MILESTONE_3.md` §2 | `READY` | Tekan Back tanpa Simpan menghasilkan `null` dan tidak boleh error |
| P10-08 | Logout memakai **`Navigator.pushAndRemoveUntil`** ke `LoginScreen` (Back di Login tidak kembali ke Home; Back di Home tidak kembali ke Login) | `WAJIB` | Jobsheet P10 Langkah 4, Langkah 6 (#2, #8); Slide P10 #4, #6 | Terwakili pada M3 (`14` tombol Keluar, `18` dialog konfirmasi) | `READY` | Hapus seluruh riwayat rute dengan `(_) => false` |
| P10-09 | 8 kasus uji navigasi, tabel alur data (Langkah 5), audit 7 poin (termasuk `main.dart` hanya berisi `MaterialApp`), screenshot 3 tab + Edit Profil, log prompt | `WAJIB` | Jobsheet P10 Langkah 5–7, Bagian E, Rubrik F | Desain M3 & M4 memetakan seluruh layar terkait | `READY WITH CONDITION` | Wajib diverifikasi langsung pada Android (terutama Kasus #2 keluar aplikasi saat Back di Home) |
| P10-10 | Dialog konfirmasi `"Yakin ingin keluar?"` & Drawer `"Tentang Aplikasi"` | `OPSIONAL` | Jobsheet P10 Bagian D (Tantangan opsional) | Dialog konfirmasi Logout dirancang di M3 (`18`); Drawer `"Tentang Aplikasi"` sengaja tidak dibuat | `READY` | Tetap diklasifikasikan `OPSIONAL`; sesuai arahan pengguna tidak membuat halaman Tentang baru |

---

### 4.4. Modul P11 — Fitur Native & SQLite + Verifikasi Package

| ID | Persyaratan | Kategori | Bukti Sumber | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| P11-01 | Verifikasi 4 package (`sqflite`, `path`, `provider`, `url_launcher`) langsung di `pub.dev` sebelum dipasang, bandingkan README dengan kode AI | `WAJIB` | Jobsheet P11 Langkah 1 & Rubrik F (20%); Slide P11 #4–5 | Tidak relevan pada desain visual | `READY` | Tabel verifikasi pub.dev harus tetap merujuk halaman resmi `pub.dev` dan dicocokkan ulang saat implementasi V2.1 |
| P11-02 | Pemasangan memakai `flutter pub add sqflite path provider url_launcher` tanpa menulis versi manual | `WAJIB` | Jobsheet P11 Langkah 2, Langkah 7 (#1); Slide P11 #6 | Tidak relevan pada desain visual | `READY` | Keempat package fitur tambahan P11 sudah terpasang di `pubspec.yaml` (`sqflite ^2.4.6`, `path ^1.9.1`, `provider ^6.1.5+1`, `url_launcher ^6.3.3`); dependency bawaan Flutter & pendukung proyek sesuai `BRIEF.md` tetap dipertahankan tanpa menambah package baru |
| P11-03 | `lib/data/db_helper.dart`: DB `jelajah_riau.db`, tabel `favorit(id INTEGER PRIMARY KEY)`, fungsi `semuaId()`, `tambah(id)`, `hapus(id)`, koneksi dibuka sekali, query memakai `whereArgs` | `WAJIB` | Jobsheet P11 Langkah 3, Langkah 7 (#2–#3); Slide P11 #7–9 | Tidak terlihat visual; hanya ID yang disimpan (data lengkap tetap dari `daftarKabKota`) | `READY` | SQLite tidak berjalan di Web; wajib uji pada Android |
| P11-04 | `lib/providers/favorit_provider.dart`: `ChangeNotifier`, `Set<int>`, `muat()`, `isFavorit(id)`, `toggle(id)`, `notifyListeners()`, `ChangeNotifierProvider` di `main.dart`, `context.watch` & `context.read` | `WAJIB` | Jobsheet P11 Langkah 3–4, Langkah 7 (#4); Slide P11 #7, #9 | State favorit & sinkronisasi lintas Detail/Favorit terwakili di M2 (`07`) & M3 (`11–13`) | `READY` | Rekomendasi teknis: jaga guard anti double-tap, loading awal, dan error handling exception SQLite |
| P11-05 | `IconButton` hati di AppBar `DetailScreen` (penuh jika favorit) & `FavoritScreen` menampilkan daftar favorit dengan `KabKotaCard` (atau `"Belum ada favorit"`) | `WAJIB` | Jobsheet P11 Langkah 4 | Terwakili di M2 (`04`, `07`), M3 (`11–13`), dan M4 (`08–09`) | `READY` | Target sentuh tombol hati `48 × 48 dp` |
| P11-06 | Favorit persisten setelah aplikasi ditutup sepenuhnya (*force-close* via *recent apps*) dan setelah logout → login ulang | `WAJIB` | Jobsheet P11 Langkah 6 (#3, #8) & Rubrik F (30%); Slide P11 #13 | Tercatat pada keterangan M3 (`11`, `18`: daftar favorit lokal tetap tersimpan) | `NOT VERIFIED` | **Wajib uji manual di Android** (*swipe* dari *recent apps*, bukan sekadar tombol Back atau fake in-memory test) |
| P11-07 | Tombol `"Baca di Wikipedia"` (`https://id.wikipedia.org/wiki/<namaLengkap spasi→_>`, `LaunchMode.externalApplication`, memakai `launchUrl(Uri)`) | `WAJIB` | Jobsheet P11 Langkah 5, Langkah 6 (#6), Langkah 7 (#5); Slide P11 #10 | Terwakili pada M2 (`04–07`) & M4 (`08–09`) sebagai tombol filled penuh `48 dp` | `NOT VERIFIED` | Wajib uji buka browser eksternal di Android untuk Kabupaten Siak |
| P11-08 | `lib/data/kontak.dart` (`const nomorContoh = '081234567890'`) & tombol `"Telepon"` hanya membuka dialer tanpa menelepon langsung | `WAJIB` | Jobsheet P11 Langkah 5, Langkah 6 (#7); Slide P11 #10 | Terwakili pada M2 (`04–07`) & M4 (`09`) dengan label eksplisit `(Dialer Contoh)` | `NOT VERIFIED` | Wajib uji buka aplikasi dialer di Android (nomor terisi, belum memanggil) |
| P11-09 | `AndroidManifest.xml`: `<queries>` untuk `VIEW` (`https`) dan `DIAL` (`tel`); **dilarang** ada permission `CALL_PHONE` | `WAJIB` | Jobsheet P11 Langkah 5, Langkah 7 (#6); Slide P11 #11 | Tidak relevan pada desain visual | `READY` | Sudah terverifikasi di `android/app/src/main/AndroidManifest.xml` (mempertahankan `PROCESS_TEXT`, tanpa `CALL_PHONE`) |
| P11-10 | SnackBar pesan galat jika pembukaan Wikipedia atau Telepon gagal | `WAJIB` | Jobsheet P11 Langkah 5 & Rubrik F (`"ada pesan jika gagal"`) | Terdokumentasi pada kontrak M2 & M4 | `READY` | Cek `if (!context.mounted) return;` sebelum `ScaffoldMessenger` |
| P11-11 | 8 kasus uji (termasuk #3 *force-close*, #5 tap cepat, #6 Wikipedia, #7 Telepon), catatan error (Langkah 7), audit 7 poin (min. 6/7), screenshot, log prompt | `WAJIB` | Jobsheet P11 Langkah 6–7, Bagian E, Rubrik F | Tidak relevan pada mockup | `READY WITH CONDITION` | Kasus #3, #6, #7 masih `PENDING` verifikasi manual di Android |
| P11-12 | Ikon hati kecil pada setiap `KabKotaCard` yang difavoritkan & badge jumlah favorit pada tab Favorit | `OPSIONAL` | Jobsheet P11 Bagian D (Tantangan opsional) | Kartu tab Favorit M3 (`11`, `13`) menampilkan tombol hati; tab Jelajah & `NavigationBar` tanpa badge angka | `READY` | Tetap diklasifikasikan `OPSIONAL`; jangan memaksa badge pada tab `NavigationBar` |

---

### 4.5. Modul P12 — REST API + Review & Penilaian

| ID | Persyaratan | Kategori | Bukti Sumber | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| P12-01 | Verifikasi package `http` di `pub.dev` dan pasang via `flutter pub add http` | `WAJIB` | Jobsheet P12 Langkah 1; Slide P12 #3 | Tidak relevan pada desain visual | `READY` | Package fitur tambahan ke-5 (`http ^1.6.0`) sudah tercatat di `pubspec.yaml`; tidak ada penambahan package baru di luar 5 package fitur tambahan yang diizinkan (dependency bawaan Flutter dan pendukung `BRIEF.md` seperti `cupertino_icons`, `flutter_test`, dan `flutter_lints` tetap diperlakukan sesuai `BRIEF.md`) |
| P12-02 | OpenWeather Current Weather API aktual (`https://api.openweathermap.org/data/2.5/weather`) berdasarkan `lat` & `lon`, `units=metric`, `lang=id` | `WAJIB` | Jobsheet P12 Langkah 3; Slide P12 #4–5 | Mockup M2 (`04`, `07`) & M4 (`08–09`) berlabel eksplisit **`DATA CONTOH DESAIN`** | `NOT VERIFIED` | Implementasi wajib mengambil data OpenWeather aktual, bukan data statis mockup |
| P12-03 | `env.json` di-ignore Git (`.gitignore`), `env.example.json` (key palsu) masuk Git, key dibaca via `String.fromEnvironment('OWM_API_KEY')`, dijalankan dengan `--dart-define-from-file=env.json` | `WAJIB` | Jobsheet P12 Langkah 2, 3, 5 (#5, #7), 6 (#1–#2); Slide P12 #7–8 | Tidak relevan pada desain visual | `READY WITH CONDITION` | `.gitignore` baris 33 & `env.example.json` sudah ada; pengguna wajib menyediakan `env.json` lokal berisi key OpenWeather aktif saat pengujian live |
| P12-04 | Model `lib/models/cuaca.dart` (`suhu`, `deskripsi`, `ikon`, `kelembapan`, `kecepatanAngin`, `factory Cuaca.fromJson`) & `lib/services/cuaca_service.dart` (`ambilCuaca(lat, lon)`) | `WAJIB` | Jobsheet P12 Langkah 3; Slide P12 #5, #9 | Seluruh 5 informasi cuaca tampil pada `Weather / Card — Success` | `READY` | Pastikan error tidak membocorkan URL mentah atau API key |
| P12-05 | Timeout 10 detik, error key kosong (`"API key belum diatur"`), HTTP 401 (`"API key salah atau belum aktif"`), dan kegagalan jaringan tertangani | `WAJIB` | Jobsheet P12 Langkah 3, Langkah 5 (#3, #5), Langkah 6 (#4) | State galat + tombol `Coba lagi` terwakili pada M2 (`06-detail-siak-weather-error.png`) | `READY` | Tidak boleh crash saat key kosong atau mode pesawat |
| P12-06 | `lib/widgets/cuaca_card.dart` (`StatefulWidget`, terima `lat` & `lon`): `Future` dibuat di `initState` (bukan `build`), `FutureBuilder` 3 state (loading `CircularProgressIndicator`, error + `"Coba lagi"`, sukses `Image.network` + metrik), diletakkan **di bawah Card info** pada `DetailScreen` | `WAJIB` | Jobsheet P12 Langkah 4, Langkah 6 (#3); Slide P12 #6, #10 | Ketiga state terwakili pada M2 (`04`, `05`, `06`) & M4 (`08–09`) tepat di bawah Kartu Info Wilayah | `READY` | Retry wajib mengganti `Future` di dalam `setState`; tambahkan `errorBuilder` fallback untuk `Image.network` |
| P12-07 | Permission `android.permission.INTERNET` di `AndroidManifest.xml` utama | `WAJIB` | Jobsheet P12 Langkah 6 (#5); Slide P12 #10 | Tidak relevan pada desain visual | `READY` | Sudah terverifikasi di `android/app/src/main/AndroidManifest.xml` baris 2 |
| P12-08 | Perubahan state favorit (tap ikon hati beberapa kali) **tidak** memicu reload API cuaca | `WAJIB` | Jobsheet P12 Langkah 5 (#6); Slide P12 #10 | Tidak terlihat visual; dibuktikan oleh `initState` caching pada kode & uji manual #6 (didukung widget test sebagai rekomendasi teknis) | `READY` | Perlu diverifikasi tetap berlaku setelah refactoring tampilan V2.1 `DetailScreen` |
| P12-09 | 7 kasus uji (Pekanbaru, Kepulauan Meranti, mode pesawat, retry, tanpa `--dart-define-from-file`, tap hati, `git status`), audit 6 poin, screenshot, log prompt, persiapan demo/modifikasi/tanya jawab | `WAJIB` | Jobsheet P12 Langkah 5–6, Bagian D; Slide P12 #11–13 | Mockup 3 state cuaca tersedia di M2 (`04–06`) | `NOT VERIFIED` | Pengujian live OpenWeather di emulator/HP Android dengan `env.json` asli masih `PENDING` |

---

### 4.6. Rekomendasi Teknis Lintas Modul (Non-Wajib Akademik)

Item berikut diklasifikasikan secara eksplisit sebagai **`REKOMENDASI`** teknis proyek — bukan kewajiban dosen pada sumber primer dan tidak boleh menggantikan persyaratan wajib Jobsheet:

| ID | Rekomendasi Teknis | Kategori | Dasar Pertimbangan | Representasi Desain (V2.1) | Kesiapan Implementasi | Catatan |
| --- | --- | --- | --- | --- | --- | --- |
| RT-01 | Pengujian otomatis (`flutter test -r expanded`), unit test, widget test, dan uji regresi otomatis di setiap tahap | `REKOMENDASI` | Tidak diwajibkan secara eksplisit pada Jobsheet P8–P12; berfungsi sebagai *quality gate* teknis proyek | Tidak relevan pada tahap desain | `READY` | Tetap dijalankan bila lingkungan mendukung, namun **bukan** kewajiban dosen dan **tidak** menggantikan 42 kasus uji manual di Android |
| RT-02 | Tipografi V2.1 (`Playfair Display` & `Lato`) dari berkas `.ttf` lokal berlisensi OFL di `assets/fonts/` melalui `pubspec.yaml` | `REKOMENDASI` | `BRIEF.md` melarang penambahan package (termasuk `google_fonts`); `DESIGN_SYSTEM.md` menetapkan Playfair Display + Lato | Seluruh layar M1–M4 `rev4` | `READY WITH CONDITION` | Berkas `.ttf` belum diunduh pada tahap koreksi dokumen ini; saat implementasi wajib verifikasi nama family & bobot aktual, jangan mengklaim `Lato Medium` (500) tersedia bila tidak ada di berkas, dan pilih serta dokumentasikan pemetaan bobot terdekat berdasarkan pemeriksaan visual |
| RT-03 | Alur start **Native Splash Android → Flutter Splash V2.1 → `LoginScreen`** dengan intro 1.250 ms dan fade 320 ms | `REKOMENDASI` | Jobsheet P9 menetapkan `LoginScreen` sebagai entry route Flutter; splash tidak melewati autentikasi dan tetap berakhir di `LoginScreen` | Native Splash aktif; Flutter Animated Splash V2.1 aktif sejak 12 Desember 2026 (`design/v2.1/exports/milestone-3-branding-rev/02-splash-flutter-animated.png`) | `DONE` | Diaktifkan setelah verifikasi emulator: native splash tanpa layar putih, intro selesai di bawah 2 detik, transisi ke Login mulus, dan `test/splash_v21_test.dart` lulus. Seluruh artefak desain tetap dipertahankan (tidak dihapus) |

---

## 5. Audit Desain V2.1 terhadap Persyaratan Wajib

Pemetaan jujur antara artefak desain V2.1 (`M1`–`M4 rev4`) dan pemenuhan kontrak fungsional P8–P12:

| Kategori Keterwakilan | Item Spesifik | Catatan Kejujuran Audit |
| --- | --- | --- |
| **Terwakili dalam desain** | - **M1 / M1.5:** Palet Melayu Lancang Kuning + seed teal `#006A60`, tipografi Playfair Display + Lato, crest *Lancang Kuning*, *Pucuk Rebung* (maks. 1/layar), 13 foto asli Wikimedia Commons terverifikasi (`PHOTO_ASSET_CREDITS.md`).<br>- **M2:** Strip penuh Home 12 wilayah, pencarian `"kam"` & `"xyz"`, seluruh 3 state `CuacaCard` (Success berlabel `DATA CONTOH DESAIN`, Loading, Error+`Coba lagi`), Detail Siak + Favorit aktif.<br>- **M3 (+ M3 branding rev):** Native Splash Android dan Flutter Splash V2.1 (diaktifkan 12 Desember 2026 menuju `LoginScreen`), Login (default, password visible, validasi, loading, failed), Register (default, validasi, success), Favorit (populated, empty, removed feedback), Profil (default, Edit Nama, validasi, saved feedback, dialog konfirmasi Logout).<br>- **M4 (`rev4` final):** Viewport aktual `393 × 852 dp`, *sticky search header*, gulir tengah & akhir direktori (footer 3 baris `rev4` tanpa divider), pencarian fokus (*Hero Search Recovery*), multi-hasil `"ro"`, empty `"xyz"` (`48 dp`), interaksi kartu *pressed*, kesinambungan Detail Rokan Hilir + *sticky AppBar* & aksi native.<br>- **NavigationBar Home:** Konsisten tepat **3 tab** (`Jelajah`, `Favorit`, `Profil`) di semua layar Home/Favorit/Profil. | Seluruh representasi visual tersebut membuktikan kelengkapan rancangan UI/UX, **bukan** bukti bahwa fitur sudah berjalan di perangkat Android. Status implementasi aktual per 12 Desember 2026 dijelaskan pada catatan revisi di bagian atas. |
| **Belum terlihat pada desain** | - Kasus pencarian huruf kapital `"PEKAN"` (P8 #3) & penelusuran dari tab Favorit ke Detail.<br>- State loading awal `FavoritProvider.isLoading` pada AppBar Detail (`CircularProgressIndicator` kecil) & SnackBar gagal simpan/hapus SQLite.<br>- SnackBar galat saat `url_launcher` gagal membuka Wikipedia atau Telepon.<br>- State galat spesifik OpenWeather: `"API key belum diatur"` (tanpa `env.json`) dan HTTP 401 `"API key salah atau belum aktif"`. | State error/edge-case tersebut merupakan variasi pesan pada komponen yang sama (SnackBar / `Weather / Card — Error`) sehingga tidak memerlukan layar FigCraft baru, namun **wajib diimplementasikan dan diuji**. |
| **Harus dibuktikan pada implementasi** | - Pengambilan data OpenWeather **sungguhan** menggantikan `DATA CONTOH DESAIN` pada mockup.<br>- Persistensi SQLite setelah aplikasi ditutup penuh (*force-close* via *recent apps*) & setelah logout → login ulang.<br>- Peluncuran browser eksternal (Wikipedia Siak) & dialer Android (`081234567890`, tanpa menelepon).<br>- `IndexedStack` mempertahankan query pencarian, scroll offset, dan nama profil lintas tab & Back.<br>- `pushReplacement` & `pushAndRemoveUntil` (Back di Home keluar aplikasi; Back di Login tidak kembali ke Home).<br>- `dispose()` semua controller & `FocusNode`, cek `mounted`, `whereArgs`, `initState` future caching (tap hati tidak mengulang HTTP cuaca).<br>- Kepatuhan `flutter analyze` (bebas error, bebas warning yang relevan, dan bebas temuan API deprecated; pesan `info` dicatat dan dievaluasi terpisah), **42 kasus uji manual wajib** Jobsheet di Android, serta pengujian otomatis `flutter test -r expanded` sebagai *quality gate* teknis (`REKOMENDASI TEKNIS`). | Mockup tidak dapat memverifikasi perilaku memori, lifecycle, SQLite, intent Android, atau REST API. |
| **Tidak relevan pada tahap desain** | - Verifikasi langsung 5 package fitur tambahan di `pub.dev` dan pemasangan `flutter pub add`.<br>- Konfigurasi `.gitignore` (`env.json`) dan flag `--dart-define-from-file=env.json`.<br>- Permission `INTERNET` & `<queries>` `AndroidManifest.xml`.<br>- Foto sketsa kertas P8 Langkah 2, catatan error P11 Langkah 7, log prompt, dan demo/tanya jawab P12. | Ditangani pada fase implementasi, konfigurasi proyek, dan penyusunan bukti praktikum. |

---

## 6. Ketidaksesuaian, Ambiguitas, dan Keputusan Implementasi

Seluruh ketidaksesuaian, ambiguitas sumber, dan keputusan final implementasi dicatat secara transparan:

| No | Topik Ketidaksesuaian / Ambiguitas | Temuan Sumber Primer | Keputusan / Arahan yang Ditetapkan |
| --- | --- | --- | --- |
| 1 | **Jumlah kasus uji P9 (12 vs 10)** | Jobsheet P9 Langkah 2 & Rubrik F (25%) mewajibkan **12 kasus** (10 baku + 2 buatan sendiri), sedangkan PPT P9 Slide 7 & 13 menyebut `"10 kasus"`. | **Ikuti Jobsheet P9 (12 kasus uji)** sebagai rujukan penilaian resmi. |
| 2 | **Ikon hati pada kartu Favorit & badge tab** | Jobsheet P11 Bagian D menempatkan ikon hati kecil di `KabKotaCard` dan badge jumlah di tab Favorit sebagai **Tantangan (opsional)**; M3 menampilkan tombol hati di kartu tab Favorit (`11`, `13`), sedangkan M2/M4 tidak menaruhnya di kartu tab Jelajah dan tidak memakai badge tab. | Klasifikasikan tetap **OPSIONAL**; pada implementasi jangan menambahkan badge tab tanpa izin, dan pastikan tombol hati wajib tetap berada di AppBar `DetailScreen`. |
| 3 | **Empty-state `"Tidak ditemukan"` P8** | Jobsheet P8 Kasus #7 hanya mewajibkan aplikasi tidak error (daftar kosong); pesan `"Tidak ditemukan"` masuk **Tantangan (opsional)**. | Tetap dicatat sebagai peningkatan UX opsional yang diadopsi di desain M2/M4, selama perilaku aman saat hasil kosong terpenuhi. |
| 4 | **Error handling tombol Telepon P11** | PPT P11 Slide 10 hanya menampilkan contoh SnackBar pada Wikipedia dan memanggil `launchUrl(Uri(scheme: 'tel', ...))` satu baris untuk Telepon, sedangkan Jobsheet P11 Langkah 5 & Rubrik F menuntut pesan gagal pada **kedua** tombol. | **Ikuti Jobsheet P11:** wajib tampilkan SnackBar jika Wikipedia **maupun** Telepon gagal dibuka. |
| 5 | **Urutan vertikal `DetailScreen`** | Jobsheet P8 menetapkan `Header → Card info → Deskripsi`; Jobsheet P12 mengunci `CuacaCard` **di bawah Card info**; Jobsheet P11 tidak mengunci urutan tombol Wikipedia/Telepon terhadap Deskripsi. | Urutan V2.1 (`Hero Foto → Nama/Kategori → Card Info → CuacaCard → Deskripsi → Pucuk Rebung → Wikipedia → Telepon`) dicatat sebagai **keputusan desain** yang memenuhi aturan eksplisit P12. |
| 6 | **URL ikon OpenWeather & fallback gambar** | Jobsheet & PPT P12 hanya menyebut `Image.network` tanpa URL pola ikon maupun perilaku saat gambar gagal dimuat. | Dicatat sebagai **keputusan implementasi:** `https://openweathermap.org/img/wn/${ikon}@2x.png` disertai `errorBuilder` fallback `Icons.cloud_outlined`. |
| 7 | **Format pembulatan koordinat & cuaca** | Sumber primer tidak mengunci jumlah digit desimal koordinat, suhu, atau kecepatan angin. | Dicatat sebagai **keputusan implementasi:** koordinat 4 desimal (`toStringAsFixed(4)`), suhu bilangan bulat (`round()`), angin 1 desimal (`toStringAsFixed(1)`). |
| 8 | **Kewajiban `env.json` di `.gitignore` sebelum P12** | Jobsheet P12 Langkah 2 & Audit #2 mewajibkan `env.json` tidak terdeteksi di `git status`. | Wajib diverifikasi ada di `.gitignore` sebelum membuat `env.json` lokal; jangan pernah commit key asli. |
| 9 | **Perintah `flutter create jelajah_riau` vs nama folder workspace** | Jobsheet P8 Langkah 1 menulis `flutter create jelajah_riau && cd jelajah_riau`, sedangkan workspace saat ini bernama `jelajah-riau-app`. | Jika inisialisasi dilakukan pada root workspace `jelajah-riau-app`, gunakan `flutter create --project-name jelajah_riau .` (catatan: proyek sudah terinisialisasi sebagai `name: jelajah_riau`, sehingga **jangan** menjalankan `flutter create` ulang). |
| 10 | **Perbedaan isi folder `lib/data/` antara `BRIEF.md` dan Jobsheet P11** | `BRIEF.md` hanya mencontohkan `data/ -> data statis (kab_kota_data.dart)`, sementara Jobsheet P11 Langkah 3 & 5 secara eksplisit meminta `lib/data/db_helper.dart` dan `lib/data/kontak.dart`. | Dicatat sebagai penambahan berkas sah yang diminta langsung oleh Jobsheet P11. |
| 11 | **Ketersediaan bobot `Lato Medium` & pembundelan font V2.1 tanpa package tambahan** | `BRIEF.md` melarang penambahan package (termasuk `google_fonts`). Selain itu, berkas distribusi Lato tidak selalu menyediakan bobot `Medium` (500). | **KEPUTUSAN FINAL (`REKOMENDASI`):** Gunakan font `Playfair Display` dan `Lato` dari berkas `.ttf` lokal berlisensi OFL yang disimpan di `assets/fonts/` dan didaftarkan melalui `pubspec.yaml` (dilarang memakai `google_fonts` atau package font eksternal). Saat implementasi, verifikasi nama *family* dan bobot aktual dari berkas `.ttf` yang dipakai; jangan mengklaim `Lato Medium` (500) tersedia jika berkas tidak menyediakannya; jika bobot 500 tidak tersedia, pilih bobot terdekat berdasarkan pemeriksaan visual dan dokumentasikan pemetaannya. |
| 12 | **Integrasi Splash Screen V2.1 terhadap alur awal P9 (`LoginScreen`)** | Jobsheet P9 menetapkan `home: LoginScreen()` tanpa layar Splash; V2.1 M1/M3 merancang konsep Native Splash dan Flutter Animated Splash. | **KEPUTUSAN FINAL:** Gunakan **Native Splash Android**; setelah Native Splash selesai, aplikasi **langsung membuka `LoginScreen`** (`home: LoginScreen()` sesuai alur P9). **Flutter Animated Splash tidak diaktifkan** pada implementasi tugas V2.1 saat ini (desainnya tetap disimpan sebagai artefak desain, bukan dihapus). Jangan menambahkan timer atau route Splash Flutter sebelum Login. |
| 13 | **Kewajiban atribusi 13 foto terbuka (`PHOTO_ASSET_CREDITS.md`)** | 13/13 foto terverifikasi berasal dari Wikimedia Commons dengan 4 lisensi berbeda (`9× CC BY-SA 4.0`, `2× CC BY-SA 3.0`, `1× CC BY 4.0`, `1× CC0 1.0`). | Saat implementasi V2.1, optimalkan salinan foto mobile (`<= 1280 px`) di `assets/images/` dan pertahankan dokumentasi atribusi lengkap (`PHOTO_ASSET_CREDITS.md` + kredit fotografer di layar Detail). |
| 14 | **Batas 5 package fitur tambahan vs dependency bawaan/pendukung proyek** | `BRIEF.md` melarang penambahan package tanpa izin dosen, sementara Jobsheet P11–P12 mengizinkan 5 package fitur dan proyek Flutter memiliki dependency bawaan/pendukung standar. | **KEPUTUSAN FINAL:** Lima package fitur tambahan yang diizinkan adalah **`sqflite`, `path`, `provider`, `url_launcher`, dan `http`**. Dependency bawaan Flutter serta dependency pendukung proyek yang sudah diizinkan `BRIEF.md` (seperti `cupertino_icons`, `flutter_test`, dan `flutter_lints`) tetap diperlakukan sesuai aturan `BRIEF.md`. Jangan menambahkan package baru. |
| 15 | **Pengujian otomatis (`flutter test`) vs kewajiban pengujian manual Jobsheet** | Sumber primer Jobsheet P8–P12 hanya mewajibkan secara eksplisit **42 kasus uji manual** beserta artefak praktikum; `flutter test`, unit test, dan widget test tidak disebutkan sebagai kewajiban dosen. | **KEPUTUSAN FINAL:** Pisahkan secara eksplisit: 42 kasus uji manual + artefak Jobsheet = **`WAJIB AKADEMIK`**; `flutter test -r expanded`, unit test, widget test, dan pengujian regresi otomatis per tahap = **`REKOMENDASI TEKNIS`** (*quality gate* proyek bila lingkungan mendukung, tidak diklaim sebagai kewajiban dosen dan tidak menggantikan uji manual Android). |

---

## 7. Matriks Kesiapan Implementasi

Definisi status: `READY` (spesifikasi & keputusan cukup), `READY WITH CONDITION` (dapat dikerjakan setelah prasyarat dipenuhi), `NOT VERIFIED` (memerlukan bukti eksekusi/uji tambahan), `BLOCKED` (keputusan/sumber belum tersedia).

| Area / Modul | Status Kesiapan | Ringkasan Alasan & Prasyarat |
| --- | --- | --- |
| **Desain Visual V2.1 (`M1`–`M4 rev4`)** | `READY` | Master final `jelajah-riau-m4-branding-rev4.figcraft` & seluruh ekspor PNG `786 × 1704 px` sudah lulus tinjauan visual (`0 missing fonts`, kontras `rev4` `4.63:1` AA). |
| **Aset Fotografi Autentik (13 Foto)** | `READY WITH CONDITION` | 13/13 foto terverifikasi di `design/v2.1/assets/photos/`; perlu disalin/dioptimalkan (`<= 1280 px`) ke `assets/images/` dan didaftarkan di `pubspec.yaml` saat fase implementasi V2.1 dimulai. |
| **Tipografi V2.1 (`Playfair Display` + `Lato`)** | `READY WITH CONDITION` | Keputusan final ditetapkan: gunakan berkas `.ttf` lokal berlisensi OFL di `assets/fonts/` melalui `pubspec.yaml` tanpa `google_fonts` atau package font eksternal. Prasyarat implementasi: mengunduh/menambahkan berkas `.ttf` lokal pada fase implementasi, memverifikasi nama family & bobot aktual, serta mendokumentasikan pemetaan bobot terdekat bila `Lato Medium` (500) tidak tersedia. |
| **Modul P8 (Daftar, Cari, Detail)** | `READY WITH CONDITION` | Spesifikasi & desain lengkap; prasyarat artefak: lengkapi foto sketsa kertas fisik Langkah 2, audit `flutter analyze` bebas error/warning relevan/deprecated, dan verifikasi manual 7 kasus uji di Android saat implementasi V2.1. |
| **Modul P9 (Login & Registrasi)** | `READY WITH CONDITION` | Aturan validasi, akun dummy, 12 kasus uji, serta keputusan entry route sudah final (**Native Splash Android → langsung `LoginScreen`**, tanpa Flutter Animated Splash/timer). Prasyarat tersisa: implementasi V2.1 dan verifikasi manual 12 kasus di Android. |
| **Modul P10 (Navigasi 3 Tab & Profil)** | `READY WITH CONDITION` | Peta navigasi, `IndexedStack`, dan desain 3 tab lengkap; prasyarat: verifikasi manual tombol Back sistem Android pada Home & Login. |
| **Modul P11 (SQLite Favorit & Native)** | `NOT VERIFIED` | Desain & spesifikasi lengkap, `AndroidManifest.xml` siap; namun kasus uji #3 (*force-close* SQLite), #6 (browser Wikipedia), dan #7 (dialer Android) wajib dibuktikan langsung pada emulator/HP Android. |
| **Modul P12 (OpenWeather REST API)** | `NOT VERIFIED` | Desain 3 state cuaca & `.gitignore` siap; namun pengujian live pada Android membutuhkan `env.json` lokal berisi API key OpenWeather aktif milik pengguna serta koneksi internet perangkat. |
| **Lingkungan Emulator / Perangkat Android** | `READY WITH CONDITION` | Pengujian live Android SDK/AVD atau HP fisik ber-USB debugging harus tersedia untuk memverifikasi 42 kasus uji manual P8–P12 sebelum penilaian akhir. |

---

## 8. Checklist Artefak Pengumpulan (P8–P12)

### 8.1. WAJIB AKADEMIK — 42 Kasus Uji Manual & Artefak Jobsheet P8–P12

Total kasus uji manual wajib sesuai Jobsheet lintas seluruh pertemuan: **42 kasus uji** (`7 + 12 + 8 + 8 + 7`).

#### P8 — Widget Lanjutan & Spesifikasi UI
- [ ] Screenshot layar Daftar dan Detail berjalan di Android.
- [ ] Foto sketsa kertas dua layar (Daftar & Detail) + tabel pilihan widget (Langkah 2).
- [ ] Log prompt (2–3 prompt utama + koreksi yang diminta).
- [ ] Tabel uji manual terisi jujur (**7 kasus uji**, Langkah 6).
- [ ] Tabel audit `flutter analyze` (bebas error, bebas warning yang relevan, dan bebas temuan API deprecated; pesan `info` dicatat dan dievaluasi terpisah) & pola deprecated dengan minimal 3 temuan diperbaiki (Langkah 7).

#### P9 — Form & Validasi + Kriteria Uji
- [ ] Screenshot Login, Registrasi, dan minimal satu tampilan pesan error validasi.
- [ ] Tabel aturan validasi (Langkah 1).
- [ ] Tabel uji manual terisi jujur (**12 kasus uji** — 10 baku + 2 buatan sendiri, Langkah 2).
- [ ] Tabel audit kode 7 poin (minimal 6/7 benar, Langkah 6).
- [ ] Log prompt utama + prompt perbaikan yang menyebut nomor kasus uji.

#### P10 — Navigasi & Struktur Proyek
- [ ] Screenshot ketiga tab (`Jelajah`, `Favorit`, `Profil`) dan layar `Edit Profil`.
- [ ] Rencana arsitektur AI sebelum coding + tabel perbandingan 5 poin (Langkah 1).
- [ ] Tabel alur data (`email`, `kabKota`, `nama`, `namaBaru`) sesuai kode aktual (Langkah 5).
- [ ] Tabel uji navigasi terisi jujur (**8 kasus uji**, Langkah 6).
- [ ] Tabel audit kode 7 poin (minimal 6/7 benar, Langkah 7) + log prompt.

#### P11 — Fitur Native & SQLite + Verifikasi Package
- [ ] Screenshot Detail (ikon hati penuh), tab Favorit terisi, dan halaman Wikipedia terbuka di browser Android.
- [ ] Tabel verifikasi 4 package fitur tambahan (`sqflite`, `path`, `provider`, `url_launcher`) langsung dari `pub.dev` dan perbandingan README vs kode AI (Langkah 1).
- [ ] Tabel uji manual terisi jujur (**8 kasus uji**, termasuk *force-close* #3, Wikipedia #6, Telepon #7, Langkah 6).
- [ ] Catatan error & solusi (Langkah 7) + tabel audit kode 7 poin (minimal 6/7 benar) + log prompt.

#### P12 — REST API + Review & Penilaian
- [ ] Screenshot cuaca sukses, loading, dan error + `Coba lagi` dari OpenWeather live di Android.
- [ ] Verifikasi package fitur tambahan ke-5 (`http`) di `pub.dev` (Langkah 1).
- [ ] Tabel uji manual terisi jujur (**7 kasus uji**, termasuk mode pesawat, retry, tanpa `env.json`, tap hati, `git status`, Langkah 5).
- [ ] Tabel audit kode 6 poin (Langkah 6) + log prompt.
- [ ] Kesiapan penilaian akhir (Demo 30%, Modifikasi Langsung 30%, Tanya Jawab Lisan 25%, Artefak P8–P12 dalam satu folder 15%).

### 8.2. REKOMENDASI TEKNIS — Quality Gate Proyek (Bukan Kewajiban Dosen)

- [ ] Menjalankan `flutter test -r expanded` (unit test, widget test, dan pengujian regresi otomatis pada setiap tahap) apabila lingkungan mendukung.
- [ ] Catatan klasifikasi: pengujian otomatis **tidak** disebutkan secara eksplisit sebagai kewajiban dosen dalam sumber primer Jobsheet P8–P12, sehingga tidak boleh diklaim sebagai syarat wajib akademik maupun pengganti verifikasi manual 42 kasus uji di perangkat/emulator Android.

---

## 9. Kesimpulan dan Gerbang Implementasi

1. **Yang Sudah Siap & Keputusan Final yang Ditetapkan:**
   - Desain visual **Jelajah Riau V2.1 (`M1`–`M4 rev4`)** telah **disetujui secara visual** (`Approved — Visual Review Passed (M4 rev4)`) pada master final `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft`.
   - Seluruh 13 aset fotografi autentik Wikimedia Commons telah terverifikasi secara individual (`PHOTO_ASSET_CREDITS.md`).
   - Seluruh persyaratan telah dipisahkan secara tegas antara `WAJIB` (42 kasus uji manual & artefak Jobsheet P8–P12), `REKOMENDASI` (termasuk pengujian otomatis `flutter test -r expanded` sebagai *quality gate* proyek), dan `OPSIONAL` (tantangan opsional Jobsheet tidak dinaikkan menjadi wajib).
   - **Keputusan Splash Screen (Final):** Gunakan **Native Splash Android** yang langsung membuka `LoginScreen` (`home: LoginScreen()` sesuai alur P9); Flutter Animated Splash tidak diaktifkan pada implementasi tugas V2.1 saat ini (desain tetap disimpan sebagai artefak, tanpa timer atau route Splash Flutter sebelum Login).
   - **Keputusan Font (Final):** Gunakan `Playfair Display` dan `Lato` dari berkas `.ttf` lokal berlisensi OFL di `assets/fonts/` melalui `pubspec.yaml` (tanpa `google_fonts` atau package font eksternal), dengan verifikasi nama family/bobot aktual dan dokumentasi pemetaan bobot terdekat bila `Lato Medium` (500) tidak tersedia.
   - **Batas Package (Final):** Lima package fitur tambahan yang diizinkan adalah `sqflite`, `path`, `provider`, `url_launcher`, dan `http`; dependency bawaan Flutter dan pendukung `BRIEF.md` (`cupertino_icons`, `flutter_test`, `flutter_lints`) tetap sesuai `BRIEF.md`; tidak menambah package baru.
2. **Prasyarat Operasional pada Fase Implementasi & Pengujian Live:**
   - Pengunduhan/penambahan berkas `.ttf` lokal OFL (`assets/fonts/`) serta salinan optimasi 13 foto autentik (`assets/images/`) dilaksanakan saat fase implementasi V2.1 dimulai (belum dilakukan pada tahap koreksi dokumentasi ini).
   - Ketersediaan emulator/HP Android dan file `env.json` lokal berisi API key OpenWeather aktif untuk verifikasi manual 42 kasus uji P8–P12.
   - Penyediaan foto sketsa kertas fisik P8 Langkah 2 oleh mahasiswa.
3. **Gerbang Wajib Memasuki Implementasi:**
   - Desain V2.1 **bukan** bukti implementasi; setiap modul wajib dibuktikan melalui kode aktual, `flutter analyze` (tanpa error, tanpa warning yang relevan, dan tanpa temuan API deprecated; pesan `info` dicatat dan dievaluasi terpisah), serta uji manual 42 kasus di Android (`WAJIB AKADEMIK`), didukung pengujian otomatis `flutter test -r expanded` sebagai *quality gate* teknis (`REKOMENDASI TEKNIS`) bila lingkungan mendukung.
   - Implementasi wajib berjalan **bertahap: P8 → P9 → P10 → P11 → P12** sesuai `docs/design/v2.1/IMPLEMENTATION_HANDOFF.md`.
   - Setiap tahap harus selesai diuji, diaudit, dan didokumentasikan buktinya sebelum melangkah ke tahap berikutnya.
