# Jelajah Riau V2.1 — Kontrak Serah Terima Implementasi (Implementation Handoff)

**Target Pembaca:** Agen & pengembang implementasi (AGY / Codex / Kiro / pengembang Flutter)
**Status Desain Final:** `Approved — Visual Review Passed (M4 rev4)`
**Master FigCraft Final:** `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft` (`SHA-256: d2369d16365067019db1ed92bef26a958ff2ab4019d1e548872c8734449a9e7b`)
**Ekspor Final Layar M4-03 (`rev4`):** `design/v2.1/exports/milestone-4-rev4/03-jelajah-browse-end-list.png` (`SHA-256: ac6423b54cd6b9730202ee0a3d1aadee09aa7679c45e6d0bd5e0b85902cc2c8b`)
**Status Kode Saat Handoff:** Branch `main` (`f86a5be`) berisi baseline fungsional V1 P8–P12.
**Status 12 Desember 2026:** implementasi antarmuka telah diterapkan; rujukan aktif per area aplikasi diatur pada [`docs/design/RUJUKAN_DESAIN_FINAL.md`](../RUJUKAN_DESAIN_FINAL.md).

---

## 1. Tujuan dan Status Desain Final

Dokumen ini merupakan **kontrak teknis implementasi** untuk menerjemahkan desain **Jelajah Riau V2.1 (*Premium Tourism Editorial — Melayu Lancang Kuning*)** ke dalam aplikasi Flutter Android secara bertahap (**P8 → P9 → P10 → P11 → P12**) dengan kepatuhan penuh terhadap `BRIEF.md` dan Jobsheet dosen.

Status seluruh artefak desain V2.1 saat serah terima:
- **Foundations & Milestone 1:** Selesai (`design/v2.1/exports/`, `DESIGN_SYSTEM.md`, `UI_UX_SPECIFICATION.md`).
- **Milestone 1.5 (Fotografi Autentik):** 13/13 foto dokumentasi asli wilayah Riau terverifikasi pada Wikimedia Commons (`design/v2.1/assets/photos/`, `PHOTO_ASSET_CREDITS.md`).
- **Milestone 2 (Home & Detail Siak):** Selesai (`design/v2.1/exports/milestone-2/`, `MILESTONE_2.md`).
- **Milestone 3 (Splash, Auth, Favorit, Profil + Revisi Branding M3):** Selesai (`design/v2.1/exports/milestone-3/`, `design/v2.1/exports/milestone-3-branding-rev/`, `MILESTONE_3.md`; catatan keputusan implementasi: Native Splash Android **dan Flutter Splash V2.1** diaktifkan menuju `LoginScreen` sejak 12 Desember 2026; rujukan Home/Direktori/Detail mengikuti V4 Concept B refined).
- **Milestone 4 (`rev4` Final — Jelajah & Exploration):** **Disetujui visual** (`design/v2.1/exports/milestone-4/` untuk layar `01`, `02`, `04–09` dan `design/v2.1/exports/milestone-4-rev4/03-jelajah-browse-end-list.png` untuk layar `03`, `MILESTONE_4.md`).

---

## 2. Sumber Acuan dan Urutan Prioritas

Bila terjadi benturan antara preferensi visual dan persyaratan akademik, agen implementasi **wajib mematuhi urutan prioritas berikut dari atas ke bawah**:

1. **`BRIEF.md`** (root proyek — aturan teknologi, tema seed teal, target Android, batas package, struktur `lib/`).
2. **Jobsheet dan Rubrik Penilaian Dosen (P8–P12)** (sumber kebenaran mutlak untuk fitur wajib, jumlah kasus uji, poin audit, dan artefak kumpul; mengalahkan ringkasan slide bila ada perbedaan angka seperti P9 12 kasus vs 10 kasus).
3. **Starter Code P8** (`lib/models/kab_kota.dart` dan `lib/data/kab_kota_data.dart` — dilarang mengubah struktur data/dataset resmi dosen tanpa alasan dan verifikasi).
4. **`docs/design/v2.1/DESIGN_SYSTEM.md`** (palet Melayu Lancang Kuning + seed teal, tipografi, spasi, radius, elevasi, audit WCAG, Anti-AI-Slop).
5. **`docs/design/v2.1/UI_UX_SPECIFICATION.md`** (spesifikasi Milestone 1: Splash Native/Animated & Home Jelajah V2.1).
6. **Dokumentasi Milestone V2.1 & Audit:**
   - Milestone 1 & 1.5: terintegrasi dalam `DESIGN_SYSTEM.md`, `UI_UX_SPECIFICATION.md`, dan `PHOTO_ASSET_CREDITS.md` *(catatan: tidak ada berkas terpisah bernama `MILESTONE_1.md`)*.
   - `docs/design/v2.1/MILESTONE_2.md`
   - `docs/design/v2.1/MILESTONE_3.md`
   - `docs/design/v2.1/MILESTONE_4.md` *(merujuk master final `rev4`)*
   - `docs/design/v2.1/FINAL_COMPLIANCE_AUDIT.md`

---

## 3. Struktur Direktori Target Flutter

Struktur direktori mengikuti `BRIEF.md` dan penambahan file yang diminta Jobsheet P11–P12 tanpa struktur baru yang bertentangan:

```text
jelajah-riau-app/
├── BRIEF.md
├── pubspec.yaml
├── .gitignore
├── env.example.json               # Contoh format key palsu (masuk Git)
├── env.json                       # API key lokal asli (WAJIB di-ignore Git)
├── LOG_PROMPT.md                  # Catatan jujur prompt & koreksi P8–P12
├── assets/
│   ├── images/                    # Salinan optimasi mobile (<= 1280 px) dari 13 foto terverifikasi V2.1
│   └── fonts/                     # Berkas .ttf lokal berlisensi OFL Playfair Display & Lato (didaftarkan di pubspec.yaml saat implementasi, tanpa google_fonts)
├── lib/
│   ├── main.dart                  # Entry point (home: LoginScreen()), MaterialApp (M3 seed teal), ChangeNotifierProvider (P11+)
│   ├── models/
│   │   ├── kab_kota.dart          # Starter code dosen (jangan diubah sembarangan)
│   │   └── cuaca.dart             # Model Cuaca + factory Cuaca.fromJson (P12)
│   ├── data/
│   │   ├── kab_kota_data.dart     # Starter code 12 wilayah resmi dosen (jangan diubah)
│   │   ├── kab_kota_photos.dart   # (V2.1) Pemetaan Map<int, String> aset foto & kredit tanpa mengubah model KabKota
│   │   ├── db_helper.dart         # SQLite jelajah_riau.db, tabel favorit(id) (P11)
│   │   └── kontak.dart            # const nomorContoh = '081234567890' (P11)
│   ├── screens/                   # Tepat satu layar per file (8 file layar utama; tanpa route Splash Flutter sebelum Login)
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── daftar_screen.dart
│   │   ├── detail_screen.dart
│   │   ├── favorit_screen.dart
│   │   ├── profil_screen.dart
│   │   └── edit_profil_screen.dart
│   ├── widgets/
│   │   ├── kab_kota_card.dart     # Reusable sejak P10 (varian Wide/Compact V2.1)
│   │   └── cuaca_card.dart        # FutureBuilder cuaca 3 state (P12)
│   ├── utils/
│   │   └── validators.dart        # Validasi reusable email, password, nama, konfirmasi (P9+)
│   ├── providers/
│   │   └── favorit_provider.dart  # ChangeNotifier Set<int> favorit sinkron SQLite (P11+)
│   └── services/
│       └── cuaca_service.dart     # Client OpenWeather REST API (P12)
├── test/                          # [REKOMENDASI TEKNIS] Unit & widget test regresi P8–P12 (quality gate proyek, bukan kewajiban dosen; jangan dihapus/di-gitignore)
├── docs/
│   ├── design/                    # Master & dokumentasi V1, V2, V2.1 (pertahankan seluruh arsip)
│   └── testing/
│       ├── P08/
│       ├── P09/
│       ├── P10/
│       ├── P11/
│       └── P12/
└── android/
    └── app/src/main/AndroidManifest.xml
```

*Catatan inisialisasi:* Workspace root bernama `jelajah-riau-app` dan proyek Flutter **sudah** terinisialisasi sebagai `name: jelajah_riau`. **Jangan menjalankan `flutter create` ulang.** Bila suatu saat perlu inisialisasi proyek baru pada folder bernama `jelajah-riau-app`, gunakan `flutter create --project-name jelajah_riau .` agar tidak terbentuk folder bersarang.

---

## 4. Daftar Layar dan Tanggung Jawab (8 File → 7 Tampilan Utama)

Kedelapan berkas di `lib/screens/` membentuk **7 tampilan utama pengguna** karena `HomeScreen` berfungsi sebagai wadah navigasi (`IndexedStack` + `NavigationBar` 3 tab) yang memuat `DaftarScreen`, `FavoritScreen`, dan `ProfilScreen`:

| No | File Screen (`lib/screens/`) | Tipe Widget | Peran & Tanggung Jawab | Modul |
| --- | --- | --- | --- | --- |
| 1 | `login_screen.dart` (`LoginScreen`) | `StatefulWidget` | Form login dummy (`admin@jelajahriau.id` / `riau123`), validasi `validators.dart`, loading 1 detik (`Future.delayed`), disable tombol saat loading, cek `mounted`, `pushReplacement` ke `DaftarScreen` (P9) → `HomeScreen(email:)` (P10+), SnackBar gagal, link ke `RegisterScreen`, `dispose()` controller. | P9+ |
| 2 | `register_screen.dart` (`RegisterScreen`) | `StatefulWidget` | Form registrasi simulasi 4 field (`Nama`, `Email`, `Password`, `Konfirmasi Password`), validasi `validators.dart`, tanpa penyimpanan akun, SnackBar `"Registrasi berhasil (simulasi)"` lalu `Navigator.pop`, `dispose()` semua controller. | P9+ |
| 3 | `home_screen.dart` (`HomeScreen`) | `StatefulWidget` | **Wadah 3 tab** (menerima `String email`): Material 3 `NavigationBar` tepat 3 tujuan (`Jelajah`, `Favorit`, `Profil`) dan body `IndexedStack` untuk menjaga state pencarian & profil lintas tab. | P10+ |
| 4 | `daftar_screen.dart` (`DaftarScreen`) | `StatefulWidget` | Tab 1 (`Jelajah`): menampilkan 12 `daftarKabKota` (Hero Istana Siak + ritme editorial V2.1 + footer 3 baris M4 `rev4` tanpa divider), pencarian real-time `setState` pada `nama` (*case-insensitive*), *Hero Search Recovery*, empty state aman, tap kartu → `Navigator.push` ke `DetailScreen`. | P8+ |
| 5 | `detail_screen.dart` (`DetailScreen`) | `StatelessWidget` | Detail satu `KabKota`: foto hero autentik & *sticky AppBar* (`kabKota.nama`), `IconButton` favorit (`FavoritProvider`, P11+), kartu info (Ibu Kota & Koordinat), `CuacaCard` tepat di bawah kartu info (P12), kartu `Tentang Wilayah`, tombol `"Baca di Wikipedia"` & `"Telepon"` (`url_launcher` + SnackBar gagal, P11+). | P8, P11, P12 |
| 6 | `favorit_screen.dart` (`FavoritScreen`) | `StatelessWidget` | Tab 2 (`Favorit`): placeholder `"Belum ada favorit"` pada P10; mulai P11 membaca `context.watch<FavoritProvider>()`, menyaring `daftarKabKota`, merender `KabKotaCard` (tap ke `DetailScreen`), atau `"Belum ada favorit"` jika kosong. | P10, P11+ |
| 7 | `profil_screen.dart` (`ProfilScreen`) | `StatefulWidget` | Tab 3 (`Profil`, terima `String email`): `CircleAvatar`, nama awal `email.split('@').first`, email, tombol `"Edit nama"` (`await Navigator.push<String>` + cek `mounted` & `null`), tombol `"Keluar"` (`AlertDialog` konfirmasi → `pushAndRemoveUntil` ke `LoginScreen` tanpa menghapus SQLite favorit), footer developer M3. | P10+ |
| 8 | `edit_profil_screen.dart` (`EditProfilScreen`) | `StatefulWidget` | Form ubah nama tampilan (terima `String nama`), 1 `TextFormField` bervalidator `validateNama`, tombol `"Simpan"` → `Navigator.pop(context, _namaController.text.trim())`, tombol Back mengembalikan `null` aman, `dispose()` controller. | P10+ |

**Keputusan Final Splash Screen V2.1:**
- Gunakan **Native Splash Android** (launch screen bawaan Android).
- Setelah Native Splash selesai, aplikasi **langsung membuka `LoginScreen`**; pertahankan `home: LoginScreen()` sebagai entry route Flutter sesuai alur P9.
- **Flutter Animated Splash tidak diaktifkan** dalam implementasi tugas V2.1 saat ini.
- Desain Flutter Animated Splash pada Milestone 1 dan Milestone 3 tetap disimpan sebagai **artefak desain** (tidak dihapus).
- **Dilarang menambahkan timer atau route Splash Flutter sebelum `LoginScreen`.**

---

## 5. Model dan Data

1. **`lib/models/kab_kota.dart` (`KabKota`):** Pertahankan tepat seperti starter code dosen (`id`, `nama`, `jenis`, `ibukota`, `deskripsi`, `lat`, `lon`, getter `namaLengkap`). **Jangan** menambah parameter wajib baru ke konstruktor `KabKota`.
2. **`lib/data/kab_kota_data.dart` (`daftarKabKota`):** Pertahankan tepat 12 entri resmi dosen beserta koordinat dan deskripsinya tanpa modifikasi.
3. **`lib/data/kab_kota_photos.dart` (tambahan V2.1 non-destruktif):** Petakan `id` wilayah (`1..12`) ke path aset `assets/images/*.jpg`, label destinasi singkat, serta atribusi fotografer & lisensi persis dari `docs/design/v2.1/PHOTO_ASSET_CREDITS.md`.
4. **`lib/data/db_helper.dart` (`DbHelper`, mulai P11):**
   - Nama database: `jelajah_riau.db`, tabel: `CREATE TABLE favorit (id INTEGER PRIMARY KEY)`.
   - Koneksi database dibuka **satu kali** (singleton / cached `Database?`).
   - Fungsi wajib: `semuaId()`, `tambah(int id)` (`ConflictAlgorithm.ignore`), `hapus(int id)` (`where: 'id = ?', whereArgs: [id]`).
   - Simpan **hanya `id`**; data lengkap tetap direferensikan dari `daftarKabKota`.
5. **`lib/data/kontak.dart` (mulai P11):** `const String nomorContoh = '081234567890';`.
6. **`lib/models/cuaca.dart` (`Cuaca`, mulai P12):** Field `suhu` (`double`), `deskripsi` (`String`), `ikon` (`String`), `kelembapan` (`int`), `kecepatanAngin` (`double`), getter `iconUrl` (`https://openweathermap.org/img/wn/$ikon@2x.png`), serta `factory Cuaca.fromJson(Map<String, dynamic> json)`.

---

## 6. Komponen Reusable

Komponen wajib dan reusable yang memetakan `02 Components V2.1` ke `lib/widgets/`:
- **`KabKotaCard` (`lib/widgets/kab_kota_card.dart`):** Menerima `KabKota kabKota` dan `VoidCallback onTap`. Pada V2.1 dapat mendukung tata letak *Wide* (foto kiri/kanan) dan *Compact* (2 kolom) dengan umpan balik tekan Material 3 (`InkWell` splash teal lembut + permukaan `#EFE9DC`, sesuai `Card / Destination — Wide Pressed`). Tetap kompatibel dipakai ulang di `DaftarScreen` maupun `FavoritScreen`.
- **`CuacaCard` (`lib/widgets/cuaca_card.dart`, mulai P12):** `StatefulWidget` menerima `double lat`, `double lon` (dan opsional `CuacaService?` untuk DI pengujian). Menyimpan `Future<Cuaca>` di `initState()` (dan memperbaruinya hanya di `didUpdateWidget` jika koordinat berubah atau saat tombol `"Coba lagi"` ditekan via `setState`). Merender 3 state (`Loading`, `Error` + `"Coba lagi"`, `Success` + `Image.network` dengan `errorBuilder` fallback).
- **Widget pendukung V2.1 (opsional di `lib/widgets/` tanpa menambah package):** `PucukRebungDivider` (`CustomPainter`, maks. 1 per layar), `EditorialSearchBar` (`50 dp`, tombol `×` `48 × 48 dp`), `JelajahStickyHeader`, `DetailStickyAppBar` (`56 dp`, tombol Back & Favorit `48 × 48 dp`), `LancangKuningCrest` (`CustomPainter`).

---

## 7. Aturan State Management

- **Tahap P8, P9, dan P10:** Wajib menggunakan **`StatefulWidget` dan `setState` saja**. Dilarang memasukkan `Provider`, `Bloc`, `Riverpod`, `GetX`, atau state management pihak ketiga sebelum tahap P11.
- **Mulai Tahap P11 (dan P12):** Gunakan **`provider`** (`ChangeNotifier` + `ChangeNotifierProvider` pada `main.dart`) khusus untuk `FavoritProvider` (`Set<int>`).
  - Gunakan `context.watch<FavoritProvider>()` untuk membaca state pada `build()`.
  - Gunakan `context.read<FavoritProvider>()` untuk aksi tombol (`toggle(id)`).
  - Panggil `notifyListeners()` setelah operasi database berhasil; lindungi dari *race condition* tap cepat (`_sedangDiproses`), pemuatan awal (`isLoading`), kegagalan SQLite (`toggleError`), dan `dispose` (`_isDisposed`).
  - State lokal layar (pencarian di `DaftarScreen`, form di `LoginScreen`/`RegisterScreen`/`EditProfilScreen`, nama profil di `ProfilScreen`, future cuaca di `CuacaCard`) tetap menggunakan `setState`.

---

## 8. Package Fitur Tambahan yang Diizinkan (Tepat Lima Package)

Sesuai `BRIEF.md` dan Jobsheet P8–P12, **lima package berikut adalah package fitur tambahan yang diizinkan**: `sqflite`, `path`, `provider`, `url_launcher`, dan `http`.

Dependency bawaan Flutter (`flutter`) serta dependency pendukung proyek yang sudah diizinkan oleh `BRIEF.md` — seperti `cupertino_icons`, `flutter_test`, dan `flutter_lints` — tetap diperlakukan sesuai aturan `BRIEF.md`.

| No | Package | Tahap Pengenalan | Perintah Resmi | Fungsi Wajib |
| --- | --- | --- | --- | --- |
| 1 | `sqflite` | P11 | `flutter pub add sqflite` | Database SQLite lokal Android (`jelajah_riau.db`) |
| 2 | `path` | P11 | `flutter pub add path` | Penggabungan path lintas platform lokasi file DB |
| 3 | `provider` | P11 | `flutter pub add provider` | `ChangeNotifier` berbagi state favorit lintas layar |
| 4 | `url_launcher` | P11 | `flutter pub add url_launcher` | Membuka Wikipedia (browser eksternal) & dialer telepon |
| 5 | `http` | P12 | `flutter pub add http` | Permintaan HTTP GET ke OpenWeather REST API |

**Aturan keras:**
- Pasang hanya dengan `flutter pub add` (jangan menuliskan versi secara manual).
- **Jangan menambahkan package baru** di luar lima package fitur tambahan di atas (termasuk `google_fonts`, `flutter_svg`, `cached_network_image`, `dio`, `shared_preferences`, `lottie`, atau `go_router`) tanpa izin tertulis dosen.
- Setiap package fitur tambahan wajib diverifikasi terlebih dahulu di `pub.dev` (publisher, update terakhir, points/likes, dukungan Android, kesesuaian README vs kode).

---

## 9. Konfigurasi Android (`AndroidManifest.xml`)

Lokasi: `android/app/src/main/AndroidManifest.xml`.

- **Permission wajib (P12):**
  ```xml
  <uses-permission android:name="android.permission.INTERNET" />
  ```
- **Query package visibility wajib (P11, Android 11+):**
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
  </queries>
  ```
- **Larangan keras:** **JANGAN** pernah menambahkan `<uses-permission android:name="android.permission.CALL_PHONE" />`.
- **Target eksekusi:** Wajib diuji di **emulator Android atau HP Android fisik** (SQLite `sqflite` tidak berjalan pada Flutter Web). Setelah menambah plugin native, selalu lakukan **stop dan run ulang penuh** (bukan *hot reload*).

---

## 10. Pengelolaan API Key OpenWeather (P12)

1. Buat `env.json` di root proyek (hanya di mesin lokal pengembang):
   ```json
   {
     "OWM_API_KEY": "isi_api_key_openweather_asli_anda"
   }
   ```
2. Pastikan `env.json` tercantum di `.gitignore` dan **tidak muncul pada `git status`**.
3. Pertahankan `env.example.json` berisi key palsu di repositori Git sebagai dokumentasi format.
4. Baca key di `CuacaService` hanya melalui `const String.fromEnvironment('OWM_API_KEY')` (jangan pernah *hardcode* di kode Dart, dokumentasi, screenshot, atau log).
5. Jalankan aplikasi dengan:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
6. Penanganan galat wajib:
   - Key kosong → lempar `Exception('API key belum diatur')`.
   - Timeout `10 detik` → pesan ramah tanpa URL mentah/key.
   - HTTP `401` → lempar `Exception('API key salah atau belum aktif')`.
   - Status HTTP lain / `SocketException` → pesan ramah bebas kebocoran URL/key.
7. Catatan keamanan (Slide P12 #8): `--dart-define-from-file` mencegah kebocoran key di Git namun key tetap terkompilasi di APK; cukup untuk latihan praktikum memakai key gratis, sedangkan aplikasi produksi nyata membutuhkan backend proxy.

---

## 11. Ketentuan Implementasi UI, V2.1 Tokens, dan Responsivitas

1. **Tema Material 3 Wajib:** `ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal))` dengan penyesuaian permukaan hangat V2.1 (`#F5F0E5` Gading canvas, `#FCFBF7` card, `#EFE9DC` navBar/pressed, `#D4E8E2` teal container, `#172722` Charcoal, `#4A5D56` secondary ink, `#245447` Riau Forest, `#7A263A` Melayu Maroon selektif, `#C49A3A` Lancang Gold khusus emblem & motif, `#DDD5C6` hairline).
2. **Tipografi Lokal OFL (Keputusan Implementasi V2.1):**
   - Gunakan font **Playfair Display** dan **Lato** dari berkas `.ttf` lokal berlisensi OFL.
   - Simpan berkas font pada `assets/fonts/` dan daftarkan melalui `pubspec.yaml` pada fase implementasi (jangan memakai `google_fonts` atau package font eksternal).
   - Verifikasi nama *family* dan bobot aktual langsung dari berkas `.ttf` yang digunakan sebelum memakainya pada `ThemeData`.
   - **Jangan mengklaim `Lato Medium` (500) tersedia** jika berkas font yang digunakan tidak menyediakannya; apabila bobot 500 tidak tersedia, pilih bobot terdekat berdasarkan pemeriksaan visual (`FontWeight.w400` atau `FontWeight.w700`) dan dokumentasikan pemetaannya secara eksplisit.
3. **Responsivitas Viewport:** Desain acuan `393 × 852 dp` harus beradaptasi mulus pada berbagai rasio layar ponsel Android (360–430 dp) menggunakan `Expanded`, `Flexible`, `LayoutBuilder`, `SafeArea`, dan `CustomScrollView`/`SingleChildScrollView` tanpa tinggi/lebar tetap yang memicu `RenderFlex overflowed`.
4. **Target Sentuh & Aksesibilitas:** Semua kontrol interaktif (search bar, tombol hapus `×`, `Reset`, `Reset pencarian`, Back, Favorit, Wikipedia, Telepon, tombol form, tab `NavigationBar`) wajib memiliki area sentuh minimal **`48 × 48 dp`**. Seluruh label overline M4 minimal **`11 sp`**.
5. **Hero Search Recovery (M4):**
   - Fokus search (`_searchFocusNode.hasFocus`) → sembunyikan Hero Istana Siak & *Pucuk Rebung*.
   - Mengetik → tampilkan daftar hasil terfilter / empty state.
   - Query kosong **dan** fokus dilepas (`!hasFocus && query.isEmpty`) → tampilkan kembali Hero.
   - Membuka Detail lalu kembali (`pop`) → pertahankan query pencarian dan posisi gulir daftar (*scroll offset*).
6. **Footer Akhir Direktori M4 (`rev4` Disetujui):**
   - Tepat 3 baris, selalu tampil, tanpa divider, tanpa *expand/collapse*:
     1. `12 Kabupaten & Kota di Riau` (`11.5 sp`, `#4A5D56`, pada FigCraft memakai `Lato Bold`; jika bobot 500 tidak tersedia pada berkas `.ttf` lokal, gunakan bobot terdekat berdasar pemeriksaan visual dan dokumentasikan pemetaannya)
     2. `Foto Dokumentasi · Wikimedia Commons` (`10 sp`, `#4A5D56`, Regular)
     3. `© 2026 · @ardhycrjr24 · Anak Terubuk Dev` (`9 sp`, `#626F67`, Regular — kontras `4.63:1` WCAG AA)
7. **Fotografi Autentik & Aset:** Salin dan optimalkan 13 foto terverifikasi dari `design/v2.1/assets/photos/` ke `assets/images/` (`<= 1280 px`, kompresi wajar agar APK ringan), jaga rasio aspek (`BoxFit.cover`), pertahankan kredit fotografer & lisensi sesuai `PHOTO_ASSET_CREDITS.md`, dan **dilarang** memakai gambar AI.
8. **Anti-AI-Slop & Gerakan:** Nol glassmorphism dekoratif, nol glow, maksimal 1 *Pucuk Rebung* per layar, hormati `MediaQuery.disableAnimations` pada seluruh transisi/animasi.

---

## 12. Perilaku Navigasi

| Layar Asal | Aksi | Layar Tujuan | Metode Navigasi | Data Dikirim / Kembali | Perilaku Tombol Back |
| --- | --- | --- | --- | --- | --- |
| `Native Splash Android` | Buka aplikasi | `LoginScreen` | Entry route Flutter (`home: LoginScreen()`, tanpa route/timer Splash Flutter) | — | Keluar aplikasi |
| `LoginScreen` | Tap `Belum punya akun? Daftar` | `RegisterScreen` | `Navigator.push` | — | Kembali ke `LoginScreen` |
| `RegisterScreen` | Tap `Daftar` (valid) | `LoginScreen` | `Navigator.pop` (+ SnackBar simulasi) | — | Tutup form, kembali ke `LoginScreen` |
| `LoginScreen` | Login benar (P9) / (P10+) | `DaftarScreen` (P9) / `HomeScreen` (P10+) | `Navigator.pushReplacement` | `email` (mulai P10) via constructor | **Tidak kembali ke `LoginScreen`**; di `HomeScreen` keluar aplikasi |
| `DaftarScreen` / `FavoritScreen` | Tap `KabKotaCard` / Hero Siak | `DetailScreen` | `Navigator.push` | `KabKota` via constructor | Kembali ke tab asal; teks pencarian & posisi gulir tetap terjaga |
| `ProfilScreen` | Tap `Edit nama` | `EditProfilScreen` | `await Navigator.push<String>` | Kirim `nama` via constructor | Tanpa simpan → mengembalikan `null` dengan aman (nama tidak berubah) |
| `EditProfilScreen` | Tap `Simpan` (valid) | `ProfilScreen` | `Navigator.pop(context, namaBaru)` | Kembali `String namaBaru` (sudah `trim()`) | Cek `if (!mounted) return;` & `if (hasil != null)` lalu `setState` |
| `ProfilScreen` | Konfirmasi `Keluar` | `LoginScreen` | `Navigator.pushAndRemoveUntil(..., (_) => false)` | — (favorit SQLite tetap dipertahankan) | Tetap di `LoginScreen` / keluar aplikasi; **tidak kembali ke `HomeScreen`** |

---

## 13. Pengujian Manual, Bukti, dan Quality Gate Teknis

Klasifikasi pengujian dipisahkan secara tegas antara **kewajiban akademik Jobsheet** dan **rekomendasi teknis proyek**:

### 13.1. WAJIB AKADEMIK (Jobsheet P8–P12 — Total 42 Kasus Uji Manual)

Seluruh 42 kasus uji manual berikut wajib dieksekusi pada emulator/HP Android dan dicatat secara jujur bersama artefak praktikum yang diminta Jobsheet:
- **P8:** 7 kasus uji manual (Daftar 12, `kam`, `PEKAN`, hapus cari, tap Bengkalis, Back, `xyz`).
- **P9:** **12 kasus uji manual** (10 baku Jobsheet + minimal 2 buatan sendiri).
- **P10:** 8 kasus uji manual navigasi & tombol Back.
- **P11:** 8 kasus uji manual (termasuk **#3 *force-close* via *recent apps***, **#5 tap cepat**, **#6 Wikipedia browser**, **#7 Telepon dialer**, **#8 logout → login**).
- **P12:** 7 kasus uji manual (Pekanbaru, Kepulauan Meranti, mode pesawat, retry, tanpa `--dart-define-from-file`, tap hati tidak reload cuaca, `git status` tanpa `env.json`).
- **Artefak wajib lainnya sesuai Jobsheet:** screenshot layar berjalan di Android, tabel pengujian terisi jujur, tabel audit kode & deprecated, foto sketsa kertas & tabel widget (P8), rencana AI & tabel alur data (P10), tabel verifikasi `pub.dev` & catatan error (P11–P12), serta log prompt aktual (`LOG_PROMPT.md`).

### 13.2. REKOMENDASI TEKNIS (Quality Gate Proyek — Bukan Kewajiban Dosen)

- `flutter test -r expanded`
- Unit test dan widget test.
- Pengujian regresi otomatis pada setiap tahap implementasi.

Pengujian otomatis **tidak** disebutkan secara eksplisit sebagai kewajiban dosen dalam sumber primer Jobsheet P8–P12, sehingga tidak boleh diklaim sebagai kewajiban akademik. Namun demikian, pengujian otomatis tetap dijalankan sebagai *quality gate* proyek apabila lingkungan mendukungnya.

### 13.3. Aturan Kejujuran Bukti

- Pengujian otomatis Dart VM (`FakeFavoritStorage`, `MockClient`, screenshot test renderer) **tidak boleh** diklaim sebagai pengganti pengujian manual SQLite native, intent browser/dialer, atau OpenWeather live pada perangkat/emulator Android.
- Simpan seluruh bukti per tahap di `docs/testing/P08/` sampai `docs/testing/P12/` dan catat prompt aktual pada `LOG_PROMPT.md`.

---

## 14. Prosedur Audit Deprecated dan `flutter analyze`

Jalankan setiap selesai mengimplementasikan atau merevisi satu modul:
1. `flutter pub get`
2. `flutter analyze` — target konsisten lintas seluruh modul:
   - Tidak ada **error** (`0 error`).
   - Tidak ada **warning yang relevan**.
   - Tidak ada penggunaan **API deprecated** yang menjadi temuan audit.
   - Catat pesan **`info`** secara terpisah dan evaluasi relevansinya (**jangan menyebut `"0 issue"`** jika maksudnya hanya bebas error, bebas warning relevan, dan bebas temuan deprecated).
3. `dart fix --dry-run` — tinjau usulan sebelum menjalankan `dart fix --apply` (jangan menggantikan audit manual!).
4. Periksa manual seluruh pola usang dari Slide P8 #11 & Jobsheet P8–P12:
   - `withOpacity(...)` → `withValues(alpha: ...)`
   - `WillPopScope` → `PopScope`
   - `MaterialStateProperty` → `WidgetStateProperty`
   - `headline6` / `bodyText1` → `titleLarge` / `bodyLarge`
   - `RaisedButton` / `FlatButton` → `ElevatedButton` / `TextButton`
   - `primarySwatch` → `ColorScheme.fromSeed`
   - `{Key? key} : super(key: key)` → `{super.key}`
   - `launch(...)` / `canLaunch(...)` → `launchUrl(Uri)` / `canLaunchUrl(Uri)`
   - `BottomNavigationBar` → Material 3 `NavigationBar`
5. **`[REKOMENDASI TEKNIS — Quality Gate Proyek]`** Jalankan `flutter test -r expanded` (atau `flutter test -r expanded -j 1` bila perlu eksekusi serial) apabila lingkungan mendukung untuk memastikan unit test, widget test, dan regresi otomatis tahap lama dan baru tetap lulus.

---

## 15. Aturan Git dan Keamanan

- **Jangan pernah** meng-commit `env.json`, API key asli, keystore (`.jks`/`.keystore`), `local.properties`, atau cache build.
- **Jangan menghapus atau meng-gitignore** folder `test/`, `integration_test/`, `docs/testing/P08`–`P12/`, `design/` (termasuk arsip V1, V2, dan riwayat revisi V2.1 `rev1`–`rev4`), maupun `.agents/skills/`.
- Jalankan `git diff --check` sebelum membuat checkpoint commit.
- Buat checkpoint commit hanya setelah tahap selesai diverifikasi dan disetujui pengguna; jangan melakukan `git push` tanpa instruksi eksplisit.

---

## 16. Urutan Implementasi Bertahap

Setiap tahap bersifat gerbang (*gated*) — **tahap berikutnya tidak boleh dimulai sebelum tahap berjalan lulus uji, diaudit, dan didokumentasikan**:

1. **Pra-Implementasi V2.1 (Persiapan Aset & Konfigurasi — Keputusan Sudah Final):**
   - Siapkan berkas `.ttf` lokal berlisensi OFL (`Playfair Display` dan `Lato`) di `assets/fonts/`, daftarkan melalui `pubspec.yaml` (tanpa `google_fonts`), verifikasi nama *family* dan bobot aktual berkas font, serta dokumentasikan pemetaan bobot terdekat bila `Lato Medium` (500) tidak tersedia.
   - Pertahankan **Native Splash Android** yang langsung membuka `LoginScreen` (`home: LoginScreen()`); jangan mengaktifkan Flutter Animated Splash atau menambahkan timer/route Splash Flutter sebelum Login.
   - Optimalkan salinan 13 foto terverifikasi ke `assets/images/` (`<= 1280 px`) dan daftarkan `assets:` di `pubspec.yaml`.
2. **Tahap P8 (Daftar & Detail Editorial):** Terapkan tema M3 seed teal + palet V2.1, `DaftarScreen` (Hero Istana Siak, *Hero Search Recovery*, pencarian `nama`, ritme kartu 12 wilayah, footer 3 baris M4 `rev4`), dan `DetailScreen` dasar. Verifikasi **7 kasus uji manual** + `flutter analyze` (bebas error, warning relevan, dan deprecated; evaluasi `info` terpisah) + audit deprecated + artefak `docs/testing/P08/` (+ `flutter test -r expanded` sebagai *quality gate* teknis).
3. **Tahap P9 (Login & Registrasi):** Terapkan desain M3 pada `LoginScreen` (langsung terbuka setelah Native Splash Android), `RegisterScreen`, dan `validators.dart` (dummy auth, loading 1 detik, `pushReplacement`, `mounted`, `dispose`). Verifikasi **12 kasus uji manual** + audit 7 poin + artefak `docs/testing/P09/` (+ regresi otomatis sebagai *quality gate* teknis).
4. **Tahap P10 (Navigasi 3 Tab, `KabKotaCard`, Profil & Edit Profil):** Pastikan `KabKotaCard` reusable, `HomeScreen` (`NavigationBar` 3 tab + `IndexedStack`), `FavoritScreen`, `ProfilScreen` (+ footer developer M3 & dialog Logout), dan `EditProfilScreen`. Verifikasi **8 kasus uji manual** + tabel alur data + audit 7 poin + artefak `docs/testing/P10/` (+ regresi otomatis sebagai *quality gate* teknis).
5. **Tahap P11 (SQLite Favorit & Fitur Native):** Pastikan verifikasi 4 package fitur tambahan, `DbHelper` (`whereArgs`, single open), `FavoritProvider`, tombol hati Detail, `FavoritScreen` hidup, Wikipedia & Telepon `url_launcher` + SnackBar gagal, dan `<queries>` tanpa `CALL_PHONE`. Verifikasi **8 kasus uji manual di Android** (termasuk #3 *force-close*, #6, #7) + catatan error + audit 7 poin + artefak `docs/testing/P11/` (+ regresi otomatis sebagai *quality gate* teknis).
6. **Tahap P12 (OpenWeather REST API & Penilaian Akhir):** Pastikan verifikasi package fitur tambahan ke-5 (`http`), `env.json` lokal ter-ignore Git, `Cuaca`, `CuacaService` (timeout 10 detik, 401, key kosong), `CuacaCard` (`initState` + `FutureBuilder` 3 state di bawah Kartu Info), dan `INTERNET`. Verifikasi **7 kasus uji manual di Android dengan `env.json` aktif** + audit 6 poin + artefak `docs/testing/P12/` + persiapan demo & tanya jawab (+ regresi otomatis sebagai *quality gate* teknis).

---

## 17. Acceptance Criteria per Modul

### 17.1. WAJIB AKADEMIK (Jobsheet P8–P12)

- **AC-P8:** 12 wilayah resmi tampil dengan foto autentik & urutan benar; `kam` → Kampar; `PEKAN` → Pekanbaru; reset → 12 wilayah; `xyz` → aman tanpa crash; Daftar → Detail lancar; `setState` dipakai; `flutter analyze` bebas error, bebas warning yang relevan, dan bebas temuan API deprecated (pesan `info` dicatat dan dievaluasi terpisah); **7 kasus uji manual** + foto sketsa kertas + tabel audit lengkap.
- **AC-P9:** Setelah Native Splash Android, aplikasi langsung membuka `LoginScreen` (tanpa Flutter Animated Splash, timer, atau route Splash Flutter sebelum Login); `admin@jelajahriau.id` / `riau123` lolos setelah loading 1 detik dengan tombol nonaktif; email ber-spasi lolos via `trim()`; kredensial salah tampilkan SnackBar; Back setelah login tidak kembali ke Login; registrasi simulasi tampilkan SnackBar & `pop`; seluruh controller di-`dispose()` dan ada cek `mounted`; **12 kasus uji manual** + minimal 6/7 poin audit benar.
- **AC-P10:** Rencana AI & tabel 5 poin ada; `KabKotaCard` terpisah; `NavigationBar` M3 tepat 3 tab + `IndexedStack`; teks pencarian & nama profil bertahan saat pindah tab & kembali dari Detail; Edit nama `await push`/`pop` cek `null` & `mounted`; Logout `pushAndRemoveUntil` hapus riwayat; **8 kasus uji manual** + tabel alur data + minimal 6/7 poin audit benar.
- **AC-P11:** 4 package fitur tambahan terverifikasi dari `pub.dev` & dipasang via `flutter pub add`; SQLite `jelajah_riau.db` (`favorit(id)`, `whereArgs`, buka sekali); `FavoritProvider` sinkron Detail ↔ Favorit dan bertahan setelah *force-close* & logout/login; Wikipedia & Telepon (dialer tanpa memanggil) bekerja di Android dengan SnackBar gagal; `<queries>` ada dan `CALL_PHONE` tidak ada; **8 kasus uji manual** + catatan error + minimal 6/7 poin audit benar.
- **AC-P12:** Package fitur tambahan ke-5 (`http`) terverifikasi & terpasang; `env.json` tidak muncul di `git status`; `env.example.json` ada; cuaca Pekanbaru & Kepulauan Meranti tampil dari OpenWeather live (`units=metric`, `lang=id`); mode pesawat tampil error & `Coba lagi` berhasil saat online; tanpa `--dart-define-from-file` tampil `"API key belum diatur"` tanpa crash; tap ikon hati berulang tidak mengulang request HTTP; permission `INTERNET` ada; **7 kasus uji manual** + 6/6 poin audit benar.

### 17.2. REKOMENDASI TEKNIS — Quality Gate Proyek (Bukan Kewajiban Dosen)

- **QG-AUTO (Lintas Tahap P8–P12):** Menjalankan `flutter test -r expanded` (unit test, widget test, dan uji regresi otomatis) pada setiap tahap apabila lingkungan mendukung; hasil pengujian otomatis dicatat terpisah sebagai *quality gate* proyek dan **tidak** diklaim sebagai kewajiban akademik Jobsheet maupun pengganti 42 kasus uji manual di Android.
- **QG-ANALYZE (Lintas Tahap P8–P12):** Di setiap tahap, `flutter analyze` bebas error, bebas warning yang relevan, dan bebas temuan API deprecated, dengan catatan evaluasi terpisah untuk pesan `info`.

---

## 18. Daftar Hal yang Dilarang

1. **Jangan menambahkan backend sendiri** (tidak membuat server autentikasi, database akun, atau proxy API kustom).
2. **Jangan menambah package baru tanpa izin dosen** (batas package fitur tambahan yang diizinkan tepat 5 package: `sqflite`, `path`, `provider`, `url_launcher`, `http`; termasuk dilarang menambah `google_fonts` atau package font eksternal; dependency bawaan Flutter dan pendukung proyek seperti `cupertino_icons`, `flutter_test`, dan `flutter_lints` tetap diperlakukan sesuai `BRIEF.md`).
3. **Jangan mengganti state management sebelum tahapnya** (P8–P10 wajib `setState`; `Provider` baru diperkenalkan pada P11).
4. **Jangan mengubah model/data starter code** (`KabKota` dan `daftarKabKota`) tanpa alasan sah dan verifikasi.
5. **Jangan mengganti fitur wajib dengan mockup** (khususnya `DATA CONTOH DESAIN` pada Cuaca, data favorit palsu, atau peluncuran URL fiktif pada build produksi).
6. **Jangan memasukkan API key ke Git**, kode sumber, komentar, dokumentasi, maupun screenshot.
7. **Jangan membuat fitur opsional tanpa persetujuan** (filter kategori, sorting, peta GPS, rating, tab ke-4, halaman Tentang baru, badge tab, atau List ↔ Grid).
8. **Jangan mengerjakan P9 sebelum bukti P8 selesai**, P10 sebelum bukti P9 selesai, P11 sebelum bukti P10 selesai, dan P12 sebelum bukti P11 selesai.
9. **Jangan mengaktifkan Flutter Animated Splash atau menambahkan timer/route Splash Flutter sebelum `LoginScreen`** pada implementasi tugas V2.1 saat ini (gunakan Native Splash Android langsung menuju `LoginScreen`; simpan desain Flutter Animated Splash hanya sebagai artefak desain).
10. **Jangan mengklaim pengujian otomatis sebagai kewajiban dosen atau pengganti uji manual Android**, dan **jangan menyebut `"0 issue"`** pada `flutter analyze` apabila maksudnya hanya bebas error, bebas warning relevan, dan bebas temuan API deprecated.
