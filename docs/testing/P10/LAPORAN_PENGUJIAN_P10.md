# Laporan Pengujian & Bukti Implementasi — Pertemuan 10 (P10)

- **Proyek:** Jelajah Riau (Tahap 3 dari 5 — Navigasi Multi-Layar & Struktur Proyek)
- **Tanggal Pengujian:** 2026-12-09
- **Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), [`RENCANA_IMPLEMENTASI_P10.md`](RENCANA_IMPLEMENTASI_P10.md), `Jobsheet P10 Navigasi dan Struktur Proyek.docx`, `P10 Navigasi dan Struktur Proyek.pptx`, [`DESIGN_SYSTEM.md`](../../design/DESIGN_SYSTEM.md)

---

## 1. Informasi Lingkungan

| Komponen | Nilai Terverifikasi |
| :--- | :--- |
| Flutter SDK | `3.47.2` (`channel stable`) |
| Dart SDK | `3.13.2` (`stable`, `macos_arm64`) |
| Platform Host | macOS `27.0` (Apple Silicon) |
| Tema Aplikasi | Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed(seedColor: Colors.teal)` |
| State Management (P10) | `StatefulWidget` + `setState` (tanpa `Provider` / `SQLite`) |
| Package Tambahan | Tidak ada (hanya template bawaan `flutter create`) |
| Status Toolchain Android | **Belum tersedia** (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`; belum ada AVD/HP Android terhubung) |

---

## 2. Tabel Alur Data Antar Layar (Jobsheet P10 Langkah 5)

Diisi langsung dengan membaca kode aktual di `lib/`:

| Data | Dikirim dari | Diterima di | Caranya | Referensi Kode Aktual |
| :--- | :--- | :--- | :--- | :--- |
| `email` (`String`) | `LoginScreen` | `HomeScreen` → `ProfilScreen` | Constructor | `lib/screens/login_screen.dart:59` (`HomeScreen(email: email)`) → `lib/screens/home_screen.dart:35` (`ProfilScreen(email: widget.email)`) |
| `kabKota` (`KabKota`) | `DaftarScreen` | `DetailScreen` | Constructor | `lib/screens/daftar_screen.dart:51-55` (`DetailScreen(kabKota: item)`) |
| `nama` (`String`) | `ProfilScreen` | `EditProfilScreen` | Constructor | `lib/screens/profil_screen.dart:41` (`EditProfilScreen(nama: _nama)`) |
| `namaBaru` (`String?`) | `EditProfilScreen` | `ProfilScreen` | `Navigator.pop` result (`await Navigator.push<String>`) | `lib/screens/edit_profil_screen.dart:42` (`Navigator.pop(context, _namaController.text.trim())`) → diterima di `lib/screens/profil_screen.dart:38-49` |

---

## 3. Struktur Suite & Ringkasan Hasil `flutter test -r expanded -j 1`

Eksekusi `flutter test -r expanded -j 1` menjalankan **6 file test (suite)** dengan total **41 test** yang seluruhnya lulus (`+41: All tests passed!`):

| No | File Test (Suite) | Jumlah Test | Cakupan | Hasil |
| :-: | :--- | :-: | :--- | :---: |
| 1 | [`test/p10_navigation_test.dart`](../../../test/p10_navigation_test.dart) | **11** | 8 kasus uji navigasi wajib Jobsheet P10 (`P10-01` s.d. `P10-08`) + 3 kasus mandiri (`P10-09` validasi Edit Profil, `P10-10` batal dialog logout, `P10-11` verifikasi `NavigationBar` M3 + `IndexedStack`) | **11/11 lulus** |
| 2 | [`test/p10_screenshots_test.dart`](../../../test/p10_screenshots_test.dart) | **1** | Verifikasi 5 state visual P10 pada viewport Android (`412 × 917 dp @ 2x`, `TargetPlatform.android`) + ekspor PNG opsional | **1/1 lulus** |
| 3 | [`test/p9_auth_test.dart`](../../../test/p9_auth_test.dart) | **19** | 4 unit test validator + 15 widget test P9 (lulus utuh tanpa perlu modifikasi) | **19/19 lulus** |
| 4 | [`test/p9_screenshots_test.dart`](../../../test/p9_screenshots_test.dart) | **1** | Verifikasi 6 state visual P9 | **1/1 lulus** |
| 5 | [`test/widget_test.dart`](../../../test/widget_test.dart) | **8** | Pengujian P8 (`TC-01` s.d. `TC-09`, lulus utuh melalui `HomeScreen` tab Jelajah) | **8/8 lulus** |
| 6 | [`test/p8_screenshots_test.dart`](../../../test/p8_screenshots_test.dart) | **1** | Verifikasi 4 state visual P8 pasca-login | **1/1 lulus** |
| — | **Total (`flutter test -r expanded -j 1`)** | **41** | **6 file test (P8 + P9 + P10)** | **41/41 lulus** |

---

## 4. Tabel Pengujian Navigasi P10 (Jobsheet P10 Langkah 6 + 3 Kasus Mandiri)

| No | Kode | Yang Dicoba | Hasil yang Diharapkan | Hasil Aktual (`flutter test`) | Widget Test | Uji Manual Android |
| :-: | :---: | :--- | :--- | :--- | :-: | :---: |
| 1 | `P10-01` | Login dengan akun benar (`admin@jelajahriau.id` / `riau123`) | Masuk ke `HomeScreen`, tab **Jelajah** aktif (`selectedIndex == 0`) | Masuk ke `HomeScreen(email: 'admin@jelajahriau.id')`, `NavigationBar.selectedIndex == 0`, `DaftarScreen` tampil dengan `12 Wilayah` | ✓ | PENDING |
| 2 | `P10-02` | Di `HomeScreen`, tekan tombol Back | Aplikasi keluar, tidak kembali ke `LoginScreen` | `Navigator.canPop() == false`, `maybePop() == false`, `LoginScreen` tidak ada di route stack | ✓ | PENDING |
| 3 | `P10-03` | Ketik `"kam"` di kotak cari → buka Detail Kampar → Back (+ pindah tab) | Kembali ke Jelajah, teks pencarian `"kam"` masih ada | Kembali ke Tab Jelajah dengan `TextField.controller.text == 'kam'` & `1 Wilayah`, tetap terjaga setelah pindah ke Favorit lalu kembali | ✓ | PENDING |
| 4 | `P10-04` | Buka tab **Favorit** | Muncul AppBar `"Favorit"` & teks `"Belum ada favorit"` | `NavigationBar.selectedIndex == 1`, `FavoritScreen` tampil dengan AppBar `"Favorit"` dan `"Belum ada favorit"` di tengah | ✓ | PENDING |
| 5 | `P10-05` | Di Profil, tap **Edit Nama** → ubah ke `"  Ardiansyah  "` → Simpan | Nama baru (`"Ardiansyah"`, ter-trim) tampil di Profil | `EditProfilScreen` mengembalikan `"Ardiansyah"` lewat `Navigator.pop`; `ProfilScreen` memperbarui state menjadi `"Ardiansyah"` | ✓ | PENDING |
| 6 | `P10-06` | Tap **Edit Nama** → ubah teks → tekan Back tanpa Simpan | Nama tidak berubah dan tidak error | `Navigator.push` menerima `null`; nama tetap `"admin"` tanpa error | ✓ | PENDING |
| 7 | `P10-07` | Ganti nama (`"Riau Explorer"`) → pindah tab Jelajah & Favorit → kembali ke Profil | Nama baru masih ada | Nama `"Riau Explorer"` dan inisial avatar `"R"` tetap bertahan berkat `IndexedStack` | ✓ | PENDING |
| 8 | `P10-08` | Tap **Keluar** (konfirmasi di dialog) → tekan Back | Tetap di `LoginScreen`, tidak kembali ke `HomeScreen` | `pushAndRemoveUntil(..., (_) => false)` menghapus seluruh route lama; `HomeScreen` hilang & `Navigator.canPop() == false` | ✓ | PENDING |
| 9 | `P10-09` *(Mandiri 1)* | Validasi `EditProfilScreen` dengan nama kosong (`"   "`) dan terlalu pendek (`"Al"`) | Muncul `"Nama wajib diisi"` dan `"Nama minimal 3 karakter"`, layar tidak `pop` | Kedua pesan error dari `validateNama` tampil sesuai aturan dan layar tetap terbuka | ✓ | PENDING |
| 10 | `P10-10` *(Mandiri 2)* | Tap **Keluar** → tap **Batal** pada `AlertDialog` konfirmasi | Dialog tertutup, pengguna tetap di Profil | `AlertDialog` tertutup, pengguna tetap berada di `HomeScreen` tab `ProfilScreen` | ✓ | PENDING |
| 11 | `P10-11` *(Mandiri 3)* | Cek widget navigasi `HomeScreen` | Memakai `NavigationBar` M3 (bukan `BottomNavigationBar`) & `IndexedStack` 3 anak | `NavigationBar` ditemukan, `BottomNavigationBar` 0, `IndexedStack` memiliki tepat 3 children | ✓ | PENDING |

---

## 5. Bukti Visual P10 & Status Pengujian Android

> **Status Eksplisit Bukti Android:**
> - Kelima screenshot di bawah **bukan screenshot emulator Android (AVD) maupun HP Android fisik**.
> - Screenshot dihasilkan menggunakan **Flutter test renderer** (`RenderRepaintBoundary.toImage` via `flutter test`) dengan `TargetPlatform.android`, ukuran layar **Android Compact (`412 × 917 dp @ 2x` = `824 × 1834 px`)**, serta font `Roboto` dan `MaterialIcons` resmi dari SDK Flutter `3.47.2`.
> - **Pengujian manual & screenshot langsung pada emulator/perangkat Android fisik masih PENDING** karena Android SDK/AVD belum tersedia pada host macOS saat ini (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`).

| Layar / Kondisi | Sumber Render | Lokasi File | Pratinjau |
| :--- | :--- | :--- | :--- |
| Tab 0 — Jelajah (`HomeScreen` + `NavigationBar`) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p10-01-tab-jelajah.png`](screenshots/p10-01-tab-jelajah.png) | ![Tab Jelajah](screenshots/p10-01-tab-jelajah.png) |
| Tab 1 — Favorit (`Belum ada favorit`) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p10-02-tab-favorit.png`](screenshots/p10-02-tab-favorit.png) | ![Tab Favorit](screenshots/p10-02-tab-favorit.png) |
| Tab 2 — Profil (`admin` / `admin@jelajahriau.id`) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p10-03-tab-profil.png`](screenshots/p10-03-tab-profil.png) | ![Tab Profil](screenshots/p10-03-tab-profil.png) |
| Layar Edit Profil (`Edit Nama`) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p10-04-edit-profil.png`](screenshots/p10-04-edit-profil.png) | ![Edit Profil](screenshots/p10-04-edit-profil.png) |
| Profil + Dialog Konfirmasi Logout | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p10-05-profil-dialog-logout.png`](screenshots/p10-05-profil-dialog-logout.png) | ![Dialog Logout](screenshots/p10-05-profil-dialog-logout.png) |

---

## 6. Status Kelengkapan Bukti Praktikum P10 (Bagian E Jobsheet P10)

| Komponen Bukti (Jobsheet P10) | Status Aktual | Keterangan |
| :--- | :---: | :--- |
| Rencana struktur & alur + tabel perbandingan (Langkah 1) | **SELESAI** | Tersedia di [`RENCANA_IMPLEMENTASI_P10.md`](RENCANA_IMPLEMENTASI_P10.md) |
| Implementasi 3 tab (`NavigationBar` + `IndexedStack`), Profil, Edit Profil, & Keluar | **SELESAI** | 0 issue `flutter analyze`; 41/41 test otomatis lulus |
| Tabel alur data (Langkah 5) & tabel uji navigasi 8+ kasus (Langkah 6) | **SELESAI (UJI MANUAL ANDROID PENDING)** | Verifikasi otomatis lengkap di dokumen ini; kolom uji manual Android masih PENDING |
| Tabel audit kode 7 poin (Langkah 7) & log prompt | **SELESAI** | Tersedia di [`AUDIT_KODE_P10.md`](AUDIT_KODE_P10.md) dan [`LOG_PROMPT.md`](../../../LOG_PROMPT.md) |
| Screenshot 3 tab & Edit Profil langsung dari emulator/HP Android | **PENDING** | 5 PNG dari Flutter test renderer sudah tersedia; uji manual & screenshot perangkat Android fisik/AVD masih menunggu Android SDK/perangkat |
