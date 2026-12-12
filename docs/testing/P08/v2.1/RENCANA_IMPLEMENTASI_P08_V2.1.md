# Rencana Implementasi P8 V2.1 — Jelajah Riau (Keputusan 1A, 2A, 3A, 4, 5A)

**Tanggal:** 11 Desember 2026
**Branch & HEAD Baseline:** `main` @ `f86a5be` (`Selesaikan implementasi dan pengujian P12 Jelajah Riau`)
**Master Desain Acuan:** `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft` (`Approved — Visual Review Passed (M4 rev4)`)
**Kontrak Acuan:** `BRIEF.md`, `Jobsheet P8`, `docs/design/v2.1/FINAL_COMPLIANCE_AUDIT.md`, `docs/design/v2.1/IMPLEMENTATION_HANDOFF.md`, `docs/design/v2.1/DESIGN_SYSTEM.md`, `docs/design/v2.1/MILESTONE_2.md`, `docs/design/v2.1/MILESTONE_4.md`

---

## 1. Ringkasan Keputusan Pengguna yang Diterapkan

- **1A:** Upgrade UI V2.1 secara non-destruktif di atas branch `main` HEAD `f86a5be`, mempertahankan seluruh fitur P9–P12 yang sudah berjalan tanpa checkout/reset ke checkpoint P8.
- **2A:** Unduh font resmi berlisensi OFL (`Playfair Display` dan `Lato`) dari repositori resmi Google Fonts ke `assets/fonts/`, verifikasi lisensi OFL, nama family, dan bobot aktual; salin serta optimalkan 12 aset foto autentik V2.1 ke `assets/images/`; daftarkan pada `pubspec.yaml` tanpa menambah package baru.
- **3A:** Terapkan desain V2.1 secara penuh pada layar P8 (termasuk empty state `"Tidak ditemukan"` + `"Reset pencarian"` sesuai M4-06 tanpa `List ↔ Grid`, Hero foto pada `DetailScreen`, kartu editorial Wide/Compact, *Hero Search Recovery*, dan footer 3 baris M4 `rev4`); sesuaikan assertion visual V1 pada test P8 tanpa mengurangi 7 skenario wajib P8.
- **4:** Pengujian manual Android dicatat jujur sebagai **`PENDING`** sampai emulator/HP Android tersedia; screenshot dari Flutter Test Renderer diberi label sumber secara eksplisit (bukan screenshot emulator).
- **5A:** Simpan seluruh bukti P8 V2.1 di `docs/testing/P08/v2.1/` tanpa menimpa bukti V1 di `docs/testing/P08/`.

---

## 2. Rencana Perubahan File & Klasifikasi

### A. File Baru yang Dibuat (Khusus P8 V2.1)

| File / Direktori Baru | Fungsi |
| --- | --- |
| `assets/fonts/*.ttf` + `OFL-*.txt` | Berkas font lokal berlisensi OFL (`Playfair Display` & `Lato`) dari repositori resmi Google Fonts |
| `assets/images/*.jpg` (12 berkas) | Salinan optimasi mobile (`<= 1280 px`) dari 12 foto destinasi wilayah Riau terverifikasi (`design/v2.1/assets/photos/`) |
| `lib/theme/app_theme.dart` | Definisi token warna Melayu Lancang Kuning V2.1 & `ThemeData` Material 3 berbasis `ColorScheme.fromSeed(seedColor: Colors.teal)` + tipografi lokal |
| `lib/data/kab_kota_photos.dart` | Pemetaan non-destruktif `Map<int, KabKotaPhotoMeta>` (aset foto, overline, deskripsi singkat kartu, fotografer, lisensi) dari `PHOTO_ASSET_CREDITS.md` tanpa mengubah model `KabKota` |
| `lib/widgets/pucuk_rebung_divider.dart` | Widget `CustomPainter` ornamen *Pucuk Rebung* (maks. 1 per layar, tanpa package tambahan) |
| `test/p8_v21_screenshots_test.dart` | Suite penangkap bukti visual P8 V2.1 (`TargetPlatform.android`, `393 × 852 dp @ 2x`) via Flutter Test Renderer |
| `docs/testing/P08/v2.1/` | Rencana, laporan pengujian, audit kode, dan folder `screenshots/` khusus P8 V2.1 |

### B. File Eksisting yang Diubah (Minimal & Terkendali)

| File Eksisting | Perubahan yang Dilakukan | Batasan Perlindungan |
| --- | --- | --- |
| `pubspec.yaml` | Menambahkan blok `assets:` (`assets/images/`) dan `fonts:` (`PlayfairDisplay` & `Lato`) | **0 perubahan** pada `dependencies` & `dev_dependencies` |
| `lib/main.dart` | Menggunakan `AppTheme.lightTheme` pada `MaterialApp.theme` | Tetap mempertahankan `ChangeNotifierProvider<FavoritProvider>`, `favoritStorage`, dan `home: const LoginScreen()` (P9–P11) |
| `lib/widgets/kab_kota_card.dart` | Upgrade visual V2.1 mendukung varian `wide` (foto kiri/kanan) dan `compact` (2 kolom) dengan foto autentik & efek tekan M3 `#EFE9DC` | Tetap mempertahankan konstruktor wajib `kabKota` + `onTap` (kompatibel 100% dengan `FavoritScreen` P11), tanpa ikon hati opsional di kartu |
| `lib/screens/daftar_screen.dart` | Upgrade UI V2.1 (`PROVINSI RIAU` / `Jelajah Riau`, sticky search header, *Hero Search Recovery* dengan `FocusNode`, Hero Istana Siak, 1× `PucukRebungDivider`, ritme kartu 12 wilayah dalam `ListView.builder`, empty state M4-06, footer 3 baris M4 `rev4`) | Tetap menggunakan `setState` saja (tanpa Provider), pencarian hanya pada `nama` (*case-insensitive*), mempertahankan `ListView`, `TextField`, dan pil `'${hasil.length} Wilayah'` |
| `lib/screens/detail_screen.dart` | Upgrade UI V2.1 (`SliverAppBar` hero foto + kredit → sticky collapsed AppBar `kabKota.nama`, tombol Back & Favorit `48 × 48 dp`, pil kategori + `namaLengkap`, Kartu Info, `CuacaCard`, `Tentang Wilayah`, 1× `PucukRebungDivider`, tombol native) | Mempertahankan 100% fitur & kontrak P11–P12 (`Key('detail_favorit_btn')` sebagai `IconButton`, `FavoritProvider`, `CuacaCard` tepat di bawah Kartu Info, label `'Ibu Kota'`, `'Koordinat'`, `'Tentang Wilayah'`, `'Baca di Wikipedia'`, `'Telepon'`, `Key('detail_wikipedia_btn')`, `Key('detail_telepon_btn')`) |
| `test/widget_test.dart` | Menyesuaikan assertion visual V1 yang tergantikan desain V2.1 + menambah verifikasi P8 V2.1 | Mempertahankan 100% seluruh 7 skenario wajib P8 & `TC-08`/`TC-09` |
| `LOG_PROMPT.md` | Menambahkan catatan jujur aktivitas implementasi P8 V2.1 | Tidak menghapus riwayat P8–P12 V1 |

### C. File yang Dilarang Diubah (Terlindungi Baseline SHA-256)

1. `BRIEF.md`
2. Starter code dosen: `lib/models/kab_kota.dart` dan `lib/data/kab_kota_data.dart`
3. Konfigurasi native: `android/app/src/main/AndroidManifest.xml`
4. Seluruh file logika/layar P9–P12 di `lib/`: `login_screen.dart`, `register_screen.dart`, `home_screen.dart`, `favorit_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`, `validators.dart`, `db_helper.dart`, `kontak.dart`, `favorit_provider.dart`, `cuaca.dart`, `cuaca_service.dart`, `cuaca_card.dart`
5. Seluruh file test regresi P9–P12 & screenshot V1: `test/p9_*.dart`, `test/p10_*.dart`, `test/p11_*.dart`, `test/p12_*.dart`, `test/p8_screenshots_test.dart`, `test/helpers/fake_favorit_storage.dart`
6. Seluruh bukti pengujian V1 pada `docs/testing/P08/` (root), `P09/`, `P10/`, `P11/`, `P12/`
7. Seluruh desain master, arsip, foto sumber, dan dokumentasi desain di `design/` dan `docs/design/`

---

## 3. Perlindungan Kontrak Regresi P9–P12

Untuk memastikan 0 regresi pada P9–P12 tanpa mengubah satu pun baris test P9–P12:
- `JelajahRiauApp(favoritStorage: ...)` tetap membuka `LoginScreen` dan meneruskan `ThemeData(useMaterial3: true)` dengan `colorScheme.primary == ColorScheme.fromSeed(seedColor: Colors.teal).primary`.
- `DaftarScreen` tetap menggunakan `ListView.builder` (dipakai selector `p11_screenshots_test.dart`), tepat satu `TextField` (dipakai `p10_navigation_test.dart` & `p9_auth_test.dart`), teks pil `'${hasil.length} Wilayah'`, serta skala responsif agar kartu **Bengkalis** tetap terlihat dan dapat diketuk pada viewport default `WidgetTester` (`800 × 600`) tanpa mengubah test P11.
- `DetailScreen` mempertahankan `IconButton` pada `Key('detail_favorit_btn')`, `Key('detail_wikipedia_btn')` (`'Baca di Wikipedia'`), `Key('detail_telepon_btn')` (`'Telepon'`), label `'Ibu Kota'`, `'Koordinat'`, `'Tentang Wilayah'`, posisi `CuacaCard` tepat di bawah Kartu Info (`p12_cuaca_test.dart`), serta tombol Back standar yang dikenali `tester.pageBack()`.
- `KabKotaCard` tidak menambahkan ikon hati (mematuhi assertion `p11_favorit_native_test.dart` & status `OPSIONAL`).

---

## 4. Baseline & Strategi Rollback

- **Git Baseline:** Branch `main`, HEAD `f86a5be` (tidak dilakukan commit maupun push selama implementasi P8 V2.1).
- **Manifest SHA-256 Terlindungi:** Tersimpan di luar repositori pada scratch `p8_v21_protected_baseline_sha256.txt` (188 berkas baseline) dan akan diverifikasi ulang seluruh berkas terlindunginya pada gerbang penyelesaian.
- **Strategi Rollback Cepat (jika diperlukan):**
  1. Kembalikan berkas tracked yang diubah ke HEAD `f86a5be`:
     ```bash
     git checkout -- pubspec.yaml lib/main.dart lib/widgets/kab_kota_card.dart lib/screens/daftar_screen.dart lib/screens/detail_screen.dart test/widget_test.dart LOG_PROMPT.md
     ```
  2. Hapus berkas baru untracked khusus P8 V2.1:
     ```bash
     rm -rf assets/fonts assets/images/*.jpg lib/theme/app_theme.dart lib/data/kab_kota_photos.dart lib/widgets/pucuk_rebung_divider.dart test/p8_v21_screenshots_test.dart docs/testing/P08/v2.1
     ```
  3. Jalankan `flutter pub get && flutter test -r compact` untuk memverifikasi kondisi proyek kembali identik ke `f86a5be`.
