# Laporan Pengujian & Bukti Implementasi — Pertemuan 8 (P8)

**Proyek:** Jelajah Riau (Tahap 1 dari 5 — Widget Lanjutan & Spesifikasi UI)  
**Tanggal Review Akhir:** 2026-12-09  
**Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P8 Widget Lanjutan dan Spesifikasi UI.docx`, [`DESIGN_SYSTEM.md`](../../design/DESIGN_SYSTEM.md), [`UI_UX_SPECIFICATION.md`](../../design/UI_UX_SPECIFICATION.md)

---

## 1. Informasi Lingkungan

| Komponen | Nilai Terverifikasi |
| :--- | :--- |
| Flutter SDK | `3.47.2` (`channel stable`) |
| Dart SDK | `3.13.2` (`stable`, `macos_arm64`) |
| Platform Host | macOS `27.0` (Apple Silicon) |
| Tema Aplikasi | Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed(seedColor: Colors.teal)` |
| State Management (P8) | `setState` |
| Package Tambahan | Tidak ada (hanya template bawaan `flutter create`) |
| Status Toolchain Android | **Belum tersedia** (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`; tidak ada AVD/HP Android terhubung) |

---

## 2. Pemetaan Widget Layar P8 (Langkah 2 Jobsheet P8)

| Layar | Bagian Layar | Widget Flutter Bawaan yang Digunakan |
| :--- | :--- | :--- |
| Daftar | Judul di atas | `AppBar` (`title: Text('Jelajah Riau')` + pil jumlah wilayah) |
| Daftar | Kotak pencarian | `TextField` (`TextEditingController`, `OutlineInputBorder` radius 24, `Icons.search`, `Icons.close`) |
| Daftar | Daftar yang bisa digulir | `ListView.builder` (di dalam `Expanded`) |
| Daftar | Satu item kab/kota | `KabKotaCard` (`Card` + `ListTile` + `CircleAvatar` + `Icons.chevron_right`) |
| Daftar | Kondisi hasil pencarian kosong | `_EmptySearchState` (`Icon(Icons.search)`, `Text('Tidak ditemukan')`, `OutlinedButton`) |
| Detail | Header nama kab/kota | `Container` (`colorScheme.primaryContainer`) + `Icon(Icons.location_city)` + `Text(kabKota.namaLengkap)` |
| Detail | Info ibu kota dan koordinat | `Card` berisi 2 `ListTile` (`Ibu Kota` dengan `Icons.place_outlined` & `Koordinat` dengan `Icons.my_location`) |
| Detail | Deskripsi | `Card` + `Text(kabKota.deskripsi)` di dalam `SingleChildScrollView` |

---

## 3. Verifikasi Pengujian Otomatis (`flutter test -r expanded`)

### 3.1 Struktur Suite & Penjelasan Jumlah Test (8 vs 9)

Eksekusi `flutter test -r expanded` menjalankan **2 file test (test suite)** dengan total **9 test (`testWidgets`)** yang seluruhnya lulus (`+9: All tests passed!`):

| No | File Test (Suite) | Jumlah `testWidgets` | Cakupan Skenario | Hasil |
| :-: | :--- | :-: | :--- | :---: |
| 1 | [`test/widget_test.dart`](../../../test/widget_test.dart) | **8** | Menguji **9 skenario (`TC-01` s.d. `TC-09`)**, dengan `TC-05` (tap Bengkalis → Detail) dan `TC-06` (tekan kembali → Daftar) digabung dalam 1 fungsi `testWidgets` (`TC-05 & TC-06`) agar menguji alur pergi-kembali secara berurutan | **8/8 lulus** |
| 2 | [`test/p8_screenshots_test.dart`](../../../test/p8_screenshots_test.dart) | **1** | Verifikasi 4 state layar pada viewport Android (`412 × 917 dp @ 2x`, `TargetPlatform.android`) serta ekspor 4 PNG opsional saat flag `--dart-define=CAPTURE_P08_SCREENSHOTS=true` diberikan | **1/1 lulus** |
| — | **Total (`flutter test -r expanded`)** | **9** | **2 file test, 9 fungsi `testWidgets` dieksekusi** | **9/9 lulus** |

> **Penjelasan angka 8 vs 9/9:** Angka **8** merujuk khusus pada jumlah fungsi `testWidgets` di dalam `test/widget_test.dart` (yang memverifikasi 9 skenario `TC-01` s.d. `TC-09` karena `TC-05` & `TC-06` berada dalam satu blok test). Ketika `flutter test -r expanded` dijalankan di seluruh folder `test/`, 1 fungsi `testWidgets` tambahan dari `test/p8_screenshots_test.dart` ikut dijalankan sehingga total eksekusi aktual adalah **9/9 lulus**.

### 3.2 Tabel Skenario Pengujian P8 (Langkah 6 Jobsheet + Ekstensi Verifikasi)

Catatan status pengujian: kolom **Widget Test** mencerminkan hasil nyata eksekusi `flutter test -r expanded`, sedangkan kolom **Uji Manual Android** mencatat status aktual perangkat/emulator Android.

| No | Kode | Yang Dicoba | Hasil yang Diharapkan | Hasil Aktual (`flutter test`) | Widget Test | Uji Manual Android |
| :-: | :---: | :--- | :--- | :--- | :-: | :---: |
| 1 | `TC-01` | Buka aplikasi | 12 kab/kota Riau tampil (`12 Wilayah`) | Seluruh 12 item dari `daftarKabKota` tampil dan dapat digulir lengkap | ✓ | PENDING |
| 2 | `TC-02` | Ketik `"kam"` di kotak cari | Hanya **Kampar** yang tampil (pencarian ketat pada field `nama`) | Tampil `1 Wilayah`: hanya `Kampar` (`Kabupaten • Bangkinang`); `Pelalawan` tidak ikut muncul | ✓ | PENDING |
| 3 | `TC-03` | Ketik `"PEKAN"` (huruf besar) | **Pekanbaru** tetap ditemukan (case-insensitive) | Tampil `1 Wilayah`: `Pekanbaru` (`Kota • Pekanbaru`) | ✓ | PENDING |
| 4 | `TC-04` | Hapus isi kotak cari (tombol `×`) | 12 kab/kota tampil lagi | Kembali tampil `12 Wilayah` lengkap | ✓ | PENDING |
| 5 | `TC-05` | Tap **Bengkalis** | Detail Bengkalis tampil dengan data benar (`Kabupaten Bengkalis`, Ibu Kota `Bengkalis`, Koordinat `1.4700, 102.1000`, deskripsi resmi) | Seluruh header, 2 `ListTile`, dan deskripsi Bengkalis tampil persis sesuai `kab_kota_data.dart` | ✓ | PENDING |
| 6 | `TC-06` | Tekan tombol kembali (`Back`) | Kembali ke layar daftar | Kembali ke `DaftarScreen` tanpa error *(diuji bersama `TC-05` dalam satu blok test)* | ✓ | PENDING |
| 7 | `TC-07` | Ketik `"xyz"` | Aplikasi tidak error (daftar kosong) & tampil empty state | Tampil `0 Wilayah`, 0 kartu, pesan `"Tidak ditemukan"`, dan tombol `"Reset pencarian"` mengembalikan 12 data | ✓ | PENDING |
| 8 | `TC-08` | Tap seluruh 12 kabupaten/kota satu per satu → Detail → Kembali | Seluruh 12 wilayah menampilkan `namaLengkap`, `ibukota`, koordinat 4 desimal, dan `deskripsi` yang benar | Semua 12/12 wilayah (Pekanbaru s.d. Kepulauan Meranti) lulus navigasi pergi-kembali | ✓ | PENDING |
| 9 | `TC-09` | Cek konfigurasi tema aplikasi | Material 3 aktif dengan `ColorScheme.fromSeed(seedColor: Colors.teal)` | `useMaterial3 == true` dan `colorScheme.primary` identik dengan seed `Colors.teal` | ✓ | PENDING |

---

## 4. Bukti Visual & Status Pengujian Android

> **Status Eksplisit Bukti Android:**
> - Keempat screenshot di bawah **bukan screenshot emulator Android (AVD) maupun perangkat Android fisik**.
> - Screenshot dihasilkan menggunakan **Flutter test renderer** (`RenderRepaintBoundary.toImage` via `flutter test`) dengan `TargetPlatform.android`, ukuran layar **Android Compact (`412 × 917 dp @ 2x` = `824 × 1834 px`)**, serta font `Roboto` dan `MaterialIcons` resmi dari SDK Flutter `3.47.2`.
> - **Pengujian langsung pada emulator Android atau HP Android fisik saat ini berstatus PENDING** karena Android SDK dan AVD belum terpasang pada mesin macOS ini (`flutter doctor` melaporkan `[✗] Android toolchain - Unable to locate Android SDK`).

| Layar / Kondisi | Sumber Render | Lokasi File | Pratinjau |
| :--- | :--- | :--- | :--- |
| Layar Daftar (12 kab/kota) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p08-01-daftar.png`](screenshots/p08-01-daftar.png) | ![Layar Daftar](screenshots/p08-01-daftar.png) |
| Layar Detail (Kabupaten Bengkalis) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p08-02-detail-bengkalis.png`](screenshots/p08-02-detail-bengkalis.png) | ![Layar Detail Bengkalis](screenshots/p08-02-detail-bengkalis.png) |
| Pencarian `"kam"` (hanya Kampar) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p08-03-pencarian-kam.png`](screenshots/p08-03-pencarian-kam.png) | ![Pencarian kam](screenshots/p08-03-pencarian-kam.png) |
| Pencarian `"xyz"` (Empty State) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p08-04-pencarian-kosong-xyz.png`](screenshots/p08-04-pencarian-kosong-xyz.png) | ![Pencarian kosong xyz](screenshots/p08-04-pencarian-kosong-xyz.png) |

### Instruksi Menjalankan Pengujian Android Langsung (Setelah SDK / Perangkat Tersedia)

1. Pasang **Android Studio** beserta **Android SDK** & **Android Emulator (AVD)**, lalu terima lisensi:
   ```bash
   flutter doctor --android-licenses
   flutter doctor
   ```
   Pastikan baris `[✓] Android toolchain` sudah hijau.
2. Jalankan emulator Android (`flutter emulators --launch <id_emulator>`) **atau** sambungkan HP Android dengan *USB Debugging* aktif, lalu pastikan perangkat terdeteksi:
   ```bash
   flutter devices
   ```
3. Jalankan aplikasi Jelajah Riau langsung pada perangkat/emulator Android tersebut:
   ```bash
   flutter run -d <device_id>
   ```
4. Lakukan uji manual langkah 1–7 (gulir 12 wilayah, ketik `"kam"`, ketik `"PEKAN"`, hapus pencarian, tap Bengkalis, tekan tombol kembali Android, ketik `"xyz"`), perbarui kolom **Uji Manual Android** pada tabel di atas menjadi `✓`, dan ambil screenshot langsung dari perangkat/emulator bila diperlukan (`flutter screenshot` atau tangkapan layar emulator/HP).

---

## 5. Catatan Keputusan Implementasi & Item Tertunda P8

### Keputusan Implementasi
1. **Batasan Cakupan P8:** Fitur P9–P12 (Login, Registrasi, `NavigationBar` 3 tab, Favorit/Provider/`SharedPreferences`, tombol Wikipedia/Telepon `url_launcher`, dan `CuacaCard` OpenWeather) **belum diimplementasikan** pada tahap ini.
2. **Pemisahan `KabKotaCard`:** Kartu item daftar ditempatkan di [`lib/widgets/kab_kota_card.dart`](../../../lib/widgets/kab_kota_card.dart) sesuai `BRIEF.md` agar dapat dipakai ulang pada tahap berikutnya tanpa mengubah perilaku `Card` + `ListTile` + `CircleAvatar` yang diminta Jobsheet P8.
3. **Pencarian Ketat pada Field `nama`:** Filter hanya memeriksa `item.nama.toLowerCase().contains(query)` sehingga `"kam"` hanya menampilkan **Kampar** (tidak menyertakan **Pelalawan**).
4. **Fitur Opsional:** Pesan `"Tidak ditemukan"` beserta tombol `"Reset pencarian"` diterapkan sesuai persetujuan; tombol toggle List/Grid tidak dibuat sesuai keputusan sebelumnya.
5. **Pengaman `BRIEF.md`:** File `BRIEF.md` asli dosen dipertahankan utuh (tidak menimpa `3.xx`), sedangkan versi aktual SDK (`Flutter 3.47.2 / Dart 3.13.2`) didokumentasikan pada laporan ini.

### Status Kelengkapan Bukti Praktikum P8 (Bagian E & F Jobsheet P8)

Dokumen ini **tidak** mengklaim seluruh bukti praktikum P8 telah lengkap. Berdasarkan **Jobsheet P8 Bagian E (*Yang Dikumpulkan*) dan Bagian F (*Penilaian*)**, berikut status aktual setiap komponen bukti P8 saat checkpoint Git:

| Komponen Bukti (Jobsheet P8) | Sifat di Jobsheet | Status Aktual | Keterangan |
| :--- | :---: | :---: | :--- |
| Implementasi layar Daftar & Detail + pencarian `nama` + `setState` + Material 3 teal (`lib/`) | Wajib (Bobot 50) | **SELESAI** | 0 issue `flutter analyze`; 9/9 test otomatis (`flutter test -r expanded`) lulus |
| Tabel widget layar Daftar & Detail (Langkah 2) | Wajib (bagian Bobot 15) | **SELESAI** | Tercatat pada Bagian 2 dokumen ini |
| **Foto sketsa layar Daftar & Detail di kertas (Langkah 2)** | **Wajib** (bagian Bobot 15) | **PENDING** | **Belum tersedia di repositori.** Jobsheet P8 Langkah 2 & Bagian E secara eksplisit mewajibkan foto sketsa di kertas; desain digital FigCraft tidak otomatis menggantikan bukti foto sketsa kertas |
| Log prompt utama & koreksi (`LOG_PROMPT.md`) | Wajib (Bobot 15) | **SELESAI** | Catatan aktivitas & prompt tersedia di [`LOG_PROMPT.md`](../../../LOG_PROMPT.md) |
| Bukti visual aplikasi (`docs/testing/P08/screenshots/`) | Wajib (Bagian E) | **SEBAGIAN / PENDING ANDROID** | 4 PNG dari **Flutter test renderer** (`TargetPlatform.android`) tersedia; **pengujian & screenshot langsung pada emulator/HP Android fisik masih PENDING** karena Android SDK/AVD belum tersedia pada host macOS saat ini |
| Tabel uji (Langkah 6) & tabel audit kode (Langkah 7) | Wajib (Bobot 20) | **SEBAGIAN (UJI MANUAL ANDROID PENDING)** | Verifikasi otomatis widget test & audit kode + latihan Slide 12 selesai ([`AUDIT_KODE_P08.md`](AUDIT_KODE_P08.md)); kolom uji manual pada perangkat/emulator Android masih **PENDING** |
