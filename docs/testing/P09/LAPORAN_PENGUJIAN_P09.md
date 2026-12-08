# Laporan Pengujian & Bukti Implementasi — Pertemuan 9 (P9)

- **Proyek:** Jelajah Riau (Tahap 2 dari 5 — Form & Validasi + Kriteria Uji)
- **Tanggal Pengujian:** 2026-12-09
- **Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P9 Form dan Validasi.docx`, `P9 Form dan Validasi.pptx`, [`DESIGN_SYSTEM.md`](../../design/DESIGN_SYSTEM.md), [`UI_UX_SPECIFICATION.md`](../../design/UI_UX_SPECIFICATION.md)

---

## 1. Informasi Lingkungan

| Komponen | Nilai Terverifikasi |
| :--- | :--- |
| Flutter SDK | `3.47.2` (`channel stable`) |
| Dart SDK | `3.13.2` (`stable`, `macos_arm64`) |
| Platform Host | macOS `27.0` (Apple Silicon) |
| Tema Aplikasi | Material 3 (`useMaterial3: true`), `ColorScheme.fromSeed(seedColor: Colors.teal)` |
| State Management (P9) | `setState` |
| Akun Dummy P9 | `admin@jelajahriau.id` / `riau123` (loading simulasi `Future.delayed(Duration(seconds: 1))`) |
| Package Tambahan | Tidak ada (hanya template bawaan `flutter create`) |
| Status Toolchain Android | **Belum tersedia** (`flutter doctor`: `[✗] Android toolchain - Unable to locate Android SDK`; belum ada AVD/HP Android terhubung) |

---

## 2. Tabel Aturan Validasi (Jobsheet P9 Langkah 1)

Seluruh validator diimplementasikan reusable di [`lib/utils/validators.dart`](../../../lib/utils/validators.dart) tanpa operator `value!` dan mengembalikan `null` saat valid:

| Layar | Field | Fungsi Validator | Aturan Validasi | Pesan Error |
| :--- | :--- | :--- | :--- | :--- |
| Login & Daftar | Email | `validateEmail` | Wajib diisi; spasi awal/akhir diabaikan (`trim()`); format alamat email valid | `Email wajib diisi` / `Format email tidak valid` |
| Login & Daftar | Password | `validatePassword` | Wajib diisi; minimal 6 karakter | `Password wajib diisi` / `Password minimal 6 karakter` |
| Daftar | Nama Lengkap | `validateNama` | Wajib diisi (spasi saja ditolak via `trim()`); minimal 3 karakter | `Nama wajib diisi` / `Nama minimal 3 karakter` |
| Daftar | Konfirmasi Password | `validateKonfirmasiPassword` | Wajib diisi; harus sama persis dengan kolom Password | `Konfirmasi password wajib diisi` / `Konfirmasi password tidak sama` |

---

## 3. Struktur Suite & Ringkasan Hasil `flutter test -r expanded`

Eksekusi `flutter test -r expanded` menjalankan **4 file test (suite)** dengan total **29 test** yang seluruhnya lulus (`+29: All tests passed!`):

| No | File Test (Suite) | Jumlah Test | Cakupan | Hasil |
| :-: | :--- | :-: | :--- | :---: |
| 1 | [`test/p9_auth_test.dart`](../../../test/p9_auth_test.dart) | **19** | 4 unit test validator (`V-01` s.d. `V-04`) + 15 widget test P9 (`P9-01` s.d. `P9-15`: 10 kasus wajib Jobsheet + 2 kasus mandiri + 3 uji navigasi/validasi/integrasi P8) | **19/19 lulus** |
| 2 | [`test/p9_screenshots_test.dart`](../../../test/p9_screenshots_test.dart) | **1** | Verifikasi 6 state visual P9 pada viewport Android (`412 × 917 dp @ 2x`, `TargetPlatform.android`) + ekspor PNG opsional | **1/1 lulus** |
| 3 | [`test/widget_test.dart`](../../../test/widget_test.dart) | **8** | Pengujian P8 (`TC-01` s.d. `TC-09`, dengan `TC-05 & TC-06` digabung dalam 1 blok test) yang kini berjalan setelah login akun dummy | **8/8 lulus** |
| 4 | [`test/p8_screenshots_test.dart`](../../../test/p8_screenshots_test.dart) | **1** | Verifikasi 4 state visual P8 pasca-login | **1/1 lulus** |
| — | **Total (`flutter test -r expanded`)** | **29** | **4 file test (P8 + P9)** | **29/29 lulus** |

---

## 4. Tabel Test Case P9 (Langkah 2 Jobsheet: 10 Wajib + 2 Mandiri + 3 Tambahan)

| No | Kode | Layar | Input / Aksi | Hasil yang Diharapkan | Hasil Aktual (`flutter test`) | Widget Test | Uji Manual Android |
| :-: | :---: | :--- | :--- | :--- | :--- | :-: | :---: |
| 1 | `P9-01` | Login | Email dikosongkan | Muncul `"Email wajib diisi"` | Muncul pesan `"Email wajib diisi"` di bawah kolom Email | ✓ | PENDING |
| 2 | `P9-02` | Login | Email: `budi` | Muncul `"Format email tidak valid"` | Muncul pesan `"Format email tidak valid"` | ✓ | PENDING |
| 3 | `P9-03` | Login | Password: `123` | Muncul `"Password minimal 6 karakter"` | Muncul pesan `"Password minimal 6 karakter"` | ✓ | PENDING |
| 4 | `P9-04` | Login | Email diberi spasi di akhir (`admin@jelajahriau.id   `) + password benar (`riau123`) | Tetap berhasil masuk | Lolos validasi (`trim()`), loading 1 detik, masuk ke `DaftarScreen` (`12 Wilayah`) | ✓ | PENDING |
| 5 | `P9-05` | Login | Email benar, password: `salah123` | `SnackBar` `"Email atau password salah"` | Tampil `SnackBar` `"Email atau password salah"`, tetap berada di `LoginScreen` | ✓ | PENDING |
| 6 | `P9-06` | Login | Akun benar, lalu cek tombol back | Masuk ke daftar; back tidak kembali ke login | Masuk ke `DaftarScreen` via `pushReplacement`; `Navigator.canPop() == false` & `LoginScreen` tidak ada di stack | ✓ | PENDING |
| 7 | `P9-07` | Login | Tekan Masuk dua kali dengan cepat | Tombol nonaktif saat loading | `FilledButton.onPressed == null`, tampil `CircularProgressIndicator` + `"Memproses..."`, ketukan kedua tidak memicu submit ganda | ✓ | PENDING |
| 8 | `P9-08` | Daftar | Nama: `Al` | Muncul `"Nama minimal 3 karakter"` | Muncul pesan `"Nama minimal 3 karakter"` | ✓ | PENDING |
| 9 | `P9-09` | Daftar | Konfirmasi berbeda dari password (`berbeda123`) | Muncul `"Konfirmasi password tidak sama"` | Muncul pesan `"Konfirmasi password tidak sama"` | ✓ | PENDING |
| 10 | `P9-10` | Daftar | Semua isian benar | `SnackBar` `"Registrasi berhasil (simulasi)"`, kembali ke login | Tampil `SnackBar` `"Registrasi berhasil (simulasi)"` dan kembali ke `LoginScreen` via `Navigator.pop` | ✓ | PENDING |
| 11 | `P9-11` *(Mandiri 1)* | Login | Password dikosongkan (`""`) | Muncul `"Password wajib diisi"` | Muncul pesan `"Password wajib diisi"` di bawah kolom Password | ✓ | PENDING |
| 12 | `P9-12` *(Mandiri 2)* | Login | Cek default `obscureText` & ketuk ikon mata password | Default tersembunyi (`true`), ketuk ikon mata membuka (`false`) lalu menyembunyikan lagi (`true`) | `obscureText` berubah `true` → `false` → `true`; `keyboardType` Email terverifikasi `TextInputType.emailAddress` | ✓ | PENDING |
| 13 | `P9-13` | Login ↔ Daftar | Ketuk `"Daftar"` → `"Masuk"`, lalu buka lagi → tombol Back AppBar | Navigasi bolak-balik Login ↔ Registrasi lancar | Kedua jalur navigasi berpindah mulus tanpa error | ✓ | PENDING |
| 14 | `P9-14` | Daftar | Tekan Daftar saat seluruh 4 kolom kosong | Seluruh pesan error wajib isi tampil serentak | Tampil `"Nama wajib diisi"`, `"Email wajib diisi"`, `"Password wajib diisi"`, `"Konfirmasi password wajib diisi"` | ✓ | PENDING |
| 15 | `P9-15` | Login → Daftar → Detail | Login valid → cari `"kam"` → tap Kampar | Fitur P8 tetap berfungsi penuh pasca-login | `DaftarScreen` menyaring hanya Kampar (`1 Wilayah`), tap membuka `DetailScreen` (`Kabupaten Kampar`, `Bangkinang`) | ✓ | PENDING |

Selain 15 widget test di atas, 4 unit test langsung (`V-01` s.d. `V-04`) menguji seluruh fungsi di `lib/utils/validators.dart` dan seluruh 8 widget test P8 (`test/widget_test.dart`) lulus setelah melewati alur login.

---

## 5. Bukti Visual P9 & Status Pengujian Android

> **Status Eksplisit Bukti Android:**
> - Keenam screenshot di bawah **bukan screenshot emulator Android (AVD) maupun HP Android fisik**.
> - Screenshot dihasilkan oleh **Flutter test renderer** (`RenderRepaintBoundary.toImage` via `flutter test`) dengan `TargetPlatform.android`, ukuran layar **Android Compact (`412 × 917 dp @ 2x` = `824 × 1834 px`)**, serta font `Roboto` dan `MaterialIcons` bawaan SDK Flutter `3.47.2`.
> - **Pengujian manual langsung pada emulator/HP Android masih PENDING** hingga Android SDK/AVD atau perangkat Android fisik tersedia pada host.

| Layar / Kondisi | Sumber Render | Lokasi File | Pratinjau |
| :--- | :--- | :--- | :--- |
| Login Normal | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-01-login.png`](screenshots/p09-01-login.png) | ![Login Normal](screenshots/p09-01-login.png) |
| Login Loading (1 detik, tombol nonaktif) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-02-login-loading.png`](screenshots/p09-02-login-loading.png) | ![Login Loading](screenshots/p09-02-login-loading.png) |
| Login Validasi Error (`budi` & `123`) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-03-login-validasi-error.png`](screenshots/p09-03-login-validasi-error.png) | ![Login Validasi Error](screenshots/p09-03-login-validasi-error.png) |
| Login Gagal (`SnackBar` salah) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-04-login-snackbar-salah.png`](screenshots/p09-04-login-snackbar-salah.png) | ![Login SnackBar Salah](screenshots/p09-04-login-snackbar-salah.png) |
| Registrasi Normal | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-05-registrasi.png`](screenshots/p09-05-registrasi.png) | ![Registrasi Normal](screenshots/p09-05-registrasi.png) |
| Registrasi Validasi Error (4 kolom) | Flutter test renderer (`TargetPlatform.android`) | [`screenshots/p09-06-registrasi-error.png`](screenshots/p09-06-registrasi-error.png) | ![Registrasi Error](screenshots/p09-06-registrasi-error.png) |

---

## 6. Catatan Keputusan Implementasi & Perbaikan Temuan Visual

1. **Perbaikan UX Temuan Visual (`SnackBar` lintas layar):** Pada tangkapan awal screenshot P9, `SnackBar("Email atau password salah")` yang aktif selama 4 detik tetap terlihat ketika pengguna langsung mengetuk tautan **Daftar** ke `RegisterScreen`. Diperbaiki dengan menambahkan `ScaffoldMessenger.of(context).hideCurrentSnackBar();` pada `_bukaRegistrasi()` di [`lib/screens/login_screen.dart`](../../../lib/screens/login_screen.dart).
2. **Fitur Opsional Disetujui:** Ikon mata untuk menampilkan/menyembunyikan password (`Icons.visibility_off_outlined` / `Icons.visibility_outlined`) dipasang pada Login dan Registrasi dengan kondisi awal `obscureText: true`.
3. **Normalisasi Email:** Login membandingkan `_emailController.text.trim().toLowerCase()` agar spasi awal/akhir dan huruf kapital tidak menyebabkan penolakan akun valid (memenuhi Kasus Uji No. 4 Jobsheet P9).
4. **Cakupan Terjaga (Hanya P9):** Belum ada `NavigationBar` 3 tab, `HomeScreen`, Favorit, Profil, `Provider`, `SharedPreferences`, `url_launcher`, maupun `http`/OpenWeather (bagian P10–P12).

### Status Kelengkapan Bukti Praktikum P9 (Bagian E Jobsheet P9)

| Komponen Bukti (Jobsheet P9) | Status Aktual | Keterangan |
| :--- | :---: | :--- |
| Implementasi Login, Registrasi, Validator reusable, & integrasi P8 | **SELESAI** | 0 issue `flutter analyze`; 29/29 test lulus |
| Tabel aturan (Langkah 1) & tabel uji 12+ kasus (Langkah 2) | **SELESAI** | Tersedia di dokumen ini (kolom uji manual Android masih PENDING) |
| Tabel audit kode 7 poin (Langkah 6) | **SELESAI** | Tersedia di [`AUDIT_KODE_P09.md`](AUDIT_KODE_P09.md) |
| Log prompt utama & perbaikan | **SELESAI** | Tercatat di [`LOG_PROMPT.md`](../../../LOG_PROMPT.md) |
| Bukti visual & uji manual langsung di emulator/HP Android | **PENDING** | 6 PNG dari Flutter test renderer sudah tersedia; uji manual & screenshot perangkat Android fisik/AVD masih menunggu Android SDK/perangkat |
