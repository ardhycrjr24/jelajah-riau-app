# Laporan Pengujian & Bukti Implementasi — Pertemuan 8 (P8) V2.1

**Proyek:** Jelajah Riau (`jelajah_riau`) — Implementasi UI V2.1 Tahap P8 (Non-Destruktif di atas `main` `f86a5be`)
**Tanggal:** 11 Desember 2026
**Acuan Utama:** [`BRIEF.md`](../../../../BRIEF.md), `Jobsheet P8 Widget Lanjutan dan Spesifikasi UI.docx`, [`FINAL_COMPLIANCE_AUDIT.md`](../../../design/v2.1/FINAL_COMPLIANCE_AUDIT.md), [`IMPLEMENTATION_HANDOFF.md`](../../../design/v2.1/IMPLEMENTATION_HANDOFF.md), [`DESIGN_SYSTEM.md`](../../../design/v2.1/DESIGN_SYSTEM.md), [`MILESTONE_4.md`](../../../design/v2.1/MILESTONE_4.md)
**Bukti V1 yang Dipertahankan Utuh:** [`docs/testing/P08/`](../) *(tidak ditimpa)*

---

## 1. Informasi Lingkungan & Verifikasi Aset Lokal

| Komponen | Nilai Terverifikasi |
| --- | --- |
| Flutter SDK | `3.47.2` (`channel stable`) |
| Dart SDK | `3.13.2` (`stable`, `macos_arm64`) |
| Platform Host | macOS `27.0` (Apple Silicon) |
| Tema Aplikasi | Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed(seedColor: Colors.teal)` + palet Melayu Lancang Kuning V2.1 |
| State Management P8 (`DaftarScreen`) | `StatefulWidget` + `setState` (tanpa `Provider`) |
| Package Tambahan Baru | **0** (tidak ada perubahan pada `dependencies` & `dev_dependencies` di `pubspec.yaml`) |
| Status Toolchain Android | **Belum tersedia** (`flutter devices` hanya mendeteksi `macOS` & `Chrome`; `flutter emulators` kosong; `ANDROID_HOME` tidak disetel) |

### 1.1. Verifikasi Font Lokal Berlisensi OFL (`assets/fonts/`)

Diunduh langsung dari repositori resmi Google Fonts (`github.com/google/fonts` & `fonts.gstatic.com`), diverifikasi langsung dari tabel biner `OS/2` (`usWeightClass`) dan `name`:

| Berkas TTF (`assets/fonts/`) | Lisensi | Family / Typographic Family | Bobot Aktual (`usWeightClass`) | Tipe |
| --- | --- | --- | :---: | :---: |
| `PlayfairDisplay-Regular.ttf` | SIL OFL 1.1 (`OFL-PlayfairDisplay.txt`) | `Playfair Display` | `400` | Static |
| `PlayfairDisplay-SemiBold.ttf` | SIL OFL 1.1 (`OFL-PlayfairDisplay.txt`) | `Playfair Display` | `600` | Static |
| `PlayfairDisplay-Bold.ttf` | SIL OFL 1.1 (`OFL-PlayfairDisplay.txt`) | `Playfair Display` | `700` | Static |
| `Lato-Regular.ttf` | SIL OFL 1.1 (`OFL-Lato.txt`) | `Lato` | `400` | Static |
| `Lato-Medium.ttf` | SIL OFL 1.1 (`OFL-Lato.txt`) | `Lato` (`Lato Medium`) | `500` | Static |
| `Lato-SemiBold.ttf` | SIL OFL 1.1 (`OFL-Lato.txt`) | `Lato` (`Lato SemiBold`) | `600` | Static |
| `Lato-Bold.ttf` | SIL OFL 1.1 (`OFL-Lato.txt`) | `Lato` | `700` | Static |

*Catatan pemetaan bobot:* Berkas resmi `google/fonts/ofl/lato` menyediakan static `Lato-Medium.ttf` (`500`). Pada footer baris 1 M4 `rev4` (`12 Kabupaten & Kota di Riau`), kode menggunakan `FontWeight.w700` (`Lato-Bold.ttf`, `11.5 sp`, `#4A5D56`) mengikuti desain final FigCraft `rev4` yang disetujui visual.

### 1.2. Optimasi 12 Foto Destinasi Autentik (`assets/images/`)

Seluruh 12 foto destinasi terverifikasi dari `design/v2.1/assets/photos/` (`PHOTO_ASSET_CREDITS.md`) disalin dan dioptimalkan (`≤ 1280 px` sisi terpanjang, total ukuran turun dari `48,97 MB` → `4,27 MB`) tanpa mengubah berkas sumber di `design/v2.1/assets/photos/`.

---

## 2. Pemetaan Persyaratan Jobsheet P8 ke Implementasi V2.1

| Persyaratan Jobsheet P8 | Implementasi Aktual P8 V2.1 | Lokasi Kode |
| --- | --- | --- |
| Dataset statis 12 kab/kota (`daftarKabKota`) & model starter `KabKota` tidak diubah | Dipertahankan 100% identik (`0 diff` vs starter dosen); metadata foto & kredit ditaruh pada map terpisah `petaFotoKabKota` | `lib/models/kab_kota.dart`, `lib/data/kab_kota_data.dart`, `lib/data/kab_kota_photos.dart` |
| Layar Daftar (`StatefulWidget` + `setState` + `TextField` + `ListView.builder`) | `DaftarScreen` menggunakan `setState`, satu `TextField` pencarian, dan `ListView.builder` (ritme kartu Wide + 2-kolom Compact + Hero Istana Siak + footer 3 baris M4 `rev4`) | `lib/screens/daftar_screen.dart`, `lib/widgets/kab_kota_card.dart` |
| Pencarian berdasarkan `nama` (*case-insensitive*) | Filter ketat `item.nama.toLowerCase().contains(query)` via `setState` + *Hero Search Recovery* (`FocusNode` di-`dispose`) | `lib/screens/daftar_screen.dart` |
| Empty state aman saat pencarian `"xyz"` | Menampilkan `0 Wilayah`, pesan `"Tidak ditemukan"`, dan tombol `"Reset pencarian"` (`48 dp`) tanpa crash | `lib/screens/daftar_screen.dart` |
| Layar Detail (`StatelessWidget DetailScreen`, `SingleChildScrollView`, Info Ibu Kota & Koordinat, Deskripsi) | Hero foto autentik + kredit fotografer, sticky AppBar (`kabKota.nama`), Kartu Info 2 `ListTile` (`Ibu Kota` & `Koordinat`), `Tentang Wilayah`, 1× `PucukRebungDivider`; fitur P11 (`FavoritProvider`, Wikipedia, Telepon) & P12 (`CuacaCard`) tetap terlindungi utuh | `lib/screens/detail_screen.dart` |
| Navigasi Daftar → Detail & tombol Back | `Navigator.push(MaterialPageRoute(...))` dan tombol Back (`48 × 48 dp`) mengembalikan ke `DaftarScreen` dengan state pencarian terjaga | `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart` |
| Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)` | `AppTheme.lightTheme` memakai `ColorScheme.fromSeed(seedColor: Colors.teal)` dengan warna `primary` identik seed teal + permukaan hangat V2.1 | `lib/theme/app_theme.dart`, `lib/main.dart` |
| Fitur opsional `List ↔ Grid` tidak dibuat | Tidak diimplementasikan sesuai aturan `FINAL_COMPLIANCE_AUDIT.md` | — |

---

## 3. Pengujian Wajib Akademik (Jobsheet P8 — 7 Kasus Uji Manual Android)

**Status Jujur:** Pengujian manual langsung pada emulator/HP Android berstatus **`PENDING`** karena Android SDK/AVD dan perangkat Android fisik belum tersedia pada mesin host macOS saat ini.

| ID | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual (Android Manual) | Status Manual Android | Bukti Visual Test Renderer |
| :---: | --- | --- | --- | :---: | --- |
| `P8-M01` | Buka aplikasi lalu masuk ke layar Daftar | 12 kab/kota Provinsi Riau tampil lengkap | Belum diuji pada emulator/HP Android | `PENDING` | [`p08-v21-01-daftar-awal.png`](screenshots/p08-v21-01-daftar-awal.png), [`p08-v21-02-daftar-akhir-footer.png`](screenshots/p08-v21-02-daftar-akhir-footer.png) |
| `P8-M02` | Ketik `"kam"` di kotak cari | Hanya **Kampar** yang tampil (`1 Wilayah`) | Belum diuji pada emulator/HP Android | `PENDING` | [`p08-v21-03-pencarian-kam.png`](screenshots/p08-v21-03-pencarian-kam.png) |
| `P8-M03` | Ketik `"PEKAN"` (huruf besar) | **Pekanbaru** tetap ditemukan (*case-insensitive*) | Belum diuji pada emulator/HP Android | `PENDING` | Diverifikasi otomatis di `widget_test.dart` (`TC-03`) |
| `P8-M04` | Hapus isi kotak cari | 12 kab/kota tampil kembali | Belum diuji pada emulator/HP Android | `PENDING` | Diverifikasi otomatis di `widget_test.dart` (`TC-04`) |
| `P8-M05` | Tap **Bengkalis** | Detail Bengkalis tampil dengan data benar | Belum diuji pada emulator/HP Android | `PENDING` | [`p08-v21-06-detail-bengkalis.png`](screenshots/p08-v21-06-detail-bengkalis.png) |
| `P8-M06` | Tekan tombol kembali (`Back`) | Kembali ke layar Daftar | Belum diuji pada emulator/HP Android | `PENDING` | Diverifikasi otomatis di `widget_test.dart` (`TC-05 & TC-06`) |
| `P8-M07` | Ketik `"xyz"` | Aplikasi tidak error (daftar kosong / empty state) | Belum diuji pada emulator/HP Android | `PENDING` | [`p08-v21-05-pencarian-kosong-xyz.png`](screenshots/p08-v21-05-pencarian-kosong-xyz.png) |

---

## 4. Rekomendasi Teknis — Pengujian Otomatis & Regresi P8–P12 (`flutter test`)

> **Klasifikasi:** Pengujian otomatis di bawah merupakan **REKOMENDASI TEKNIS (*quality gate* proyek)**, bukan kewajiban akademik Jobsheet dan bukan pengganti uji manual Android.

Perintah: `flutter test -r compact -j 1` → **`+78: All tests passed!`** (11 file test suite, 0 gagal, 0 skip):

| Suite Test | Cakupan | Jumlah Test | Hasil |
| --- | --- | :---: | :---: |
| `test/widget_test.dart` | 7 skenario wajib P8 (`TC-01`–`TC-07`), navigasi 12 wilayah (`TC-08`), tema M3 seed teal (`TC-09`), *Hero Search Recovery* + multi-hasil `"ro"` (`TC-10`), footer 3 baris M4 `rev4` (`TC-11`) | 10 | **PASS** |
| `test/p8_screenshots_test.dart` | Verifikasi regresi suite screenshot P8 V1 (tanpa menimpa PNG V1) | 1 | **PASS** |
| `test/p8_v21_screenshots_test.dart` | Verifikasi & penangkapan 6 PNG P8 V2.1 (`393 × 852 dp @ 2x`) | 1 | **PASS** |
| `test/p9_auth_test.dart` & `test/p9_screenshots_test.dart` | Regresi P9 (Login, Registrasi, validasi, loading, snackbar) | 20 | **PASS** |
| `test/p10_navigation_test.dart` & `test/p10_screenshots_test.dart` | Regresi P10 (3 tab `NavigationBar`, `IndexedStack`, Profil, Edit Profil, Logout) | 12 | **PASS** |
| `test/p11_favorit_native_test.dart` & `test/p11_screenshots_test.dart` | Regresi P11 (`FavoritProvider`, fake storage, Wikipedia & Telepon `url_launcher`) | 19 | **PASS** |
| `test/p12_cuaca_test.dart` & `test/p12_screenshots_test.dart` | Regresi P12 (`Cuaca`, `CuacaService`, `CuacaCard` 3 state di bawah Kartu Info) | 15 | **PASS** |
| **Total** | **11 suite P8–P12** | **78** | **78/78 PASS** |

---

## 5. Bukti Visual P8 V2.1 (Flutter Test Renderer)

> **Label Sumber Eksplisit:** Seluruh 6 screenshot di bawah dihasilkan oleh **Flutter Test Renderer** (`RenderRepaintBoundary.toImage` via `test/p8_v21_screenshots_test.dart`) dengan `TargetPlatform.android`, viewport **`393 × 852 dp @ 2x` (`786 × 1704 px`)**, font lokal OFL `Playfair Display` & `Lato`, serta 12 foto autentik lokal. **Screenshot ini BUKAN screenshot emulator Android maupun perangkat Android fisik.**

| No | Layar / Kondisi | Lokasi Berkas | Verifikasi Visual |
| :-: | --- | --- | --- |
| 1 | Daftar Awal (12 wilayah + Hero Istana Siak) | [`screenshots/p08-v21-01-daftar-awal.png`](screenshots/p08-v21-01-daftar-awal.png) | Masthead, pil `12 Wilayah`, Search Bar, Hero Istana Siak, *Pucuk Rebung*, Pekanbaru Wide, Dumai & Bengkalis Compact bersih tanpa terpotong |
| 2 | Akhir Direktori (Sticky Header + Footer M4 `rev4`) | [`screenshots/p08-v21-02-daftar-akhir-footer.png`](screenshots/p08-v21-02-daftar-akhir-footer.png) | Sticky header ringkas, kartu Rokan Hulu s.d. Kepulauan Meranti, dan footer tepat 3 baris (`#626F67`) tanpa divider |
| 3 | Pencarian `"kam"` (Hasil Tunggal) | [`screenshots/p08-v21-03-pencarian-kam.png`](screenshots/p08-v21-03-pencarian-kam.png) | Hero tersembunyi (*Hero Search Recovery*), pil `1 Wilayah`, hanya **Kampar**, tombol `×` & `Reset` jelas |
| 4 | Pencarian `"ro"` (Multi-Hasil) | [`screenshots/p08-v21-04-pencarian-ro.png`](screenshots/p08-v21-04-pencarian-ro.png) | Pil `2 Wilayah`, tampil **Rokan Hilir** & **Rokan Hulu** tanpa pemotongan ringkasan |
| 5 | Pencarian `"xyz"` (Empty State) | [`screenshots/p08-v21-05-pencarian-kosong-xyz.png`](screenshots/p08-v21-05-pencarian-kosong-xyz.png) | Pil netral `0 Wilayah`, medali pencarian tenang, `"Tidak ditemukan"`, tombol `"Reset pencarian"` `48 dp` |
| 6 | Detail Destinasi (Kabupaten Bengkalis) | [`screenshots/p08-v21-06-detail-bengkalis.png`](screenshots/p08-v21-06-detail-bengkalis.png) | Foto autentik Rumah Melayu Bengkalis + kredit lisensi utuh `(CC BY-SA 4.0)`, tombol Back & Favorit `48 × 48 dp`, `Ibu Kota`, `Koordinat`, `CuacaCard` jujur (`API key belum diatur`), `Tentang Wilayah`, *Pucuk Rebung* |

---

## 6. Kendala & Item Tertunda (Jujur)

1. **Uji Manual 7 Kasus P8 di Emulator / HP Android:** Berstatus **`PENDING`** sampai Android SDK/AVD atau perangkat Android fisik tersedia.
2. **Foto Sketsa Kertas P8 (Jobsheet P8 Langkah 2):** Tetap **`PENDING`** (perlu disediakan mahasiswa secara fisik).
3. **Pengujian Manual Native P11 (#3, #6, #7) & Live OpenWeather P12:** Tidak termasuk ruang lingkup P8 dan tetap berstatus **`PENDING`** sebagaimana sebelumnya.
