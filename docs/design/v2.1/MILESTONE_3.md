# Jelajah Riau V2.1 — Dokumentasi Desain Milestone 3 (Splash, Authentication & Personal Area)

**Arah Kreatif:** Premium Tourism Editorial — Melayu Lancang Kuning (kelanjutan langsung Milestone 1 & Milestone 2)
**Master FigCraft V2.1:** `design/v2.1/jelajah-riau.figcraft` (Halaman baru: `05 Splash, Authentication & Personal Area — Milestone 3`)
**Viewport Acuan Android:** `393 × 852 dp` (ekspor 2× `786 × 1704 px`, margin horizontal `18 dp`, lebar konten `357 dp`)
**Direktori Ekspor PNG (2×):** `design/v2.1/exports/milestone-3/`

---

## 1. Daftar Layar & Tujuan (18 Layar / State)

| No | Layar / State | Berkas Ekspor (`design/v2.1/exports/milestone-3/`) | Tujuan & Peran Alur |
| --- | --- | --- | --- |
| 1 | Splash Native Android | `01-splash-native-android.png` | Launch screen statis Android 12+ (`windowSplashScreenBackground` solid Riau Forest `#245447`, crest Lancang Kuning di zona aman, branding minimal — terpisah dari Flutter Animated Splash). |
| 2 | Splash Flutter Animated | `02-splash-flutter-animated.png` | Layar pembuka animasi ringan (`<= 1,3 detik`) memakai widget bawaan Flutter tanpa package tambahan (`AnimationController`, `FadeTransition`, `SlideTransition`, `ScaleTransition`) dengan foto autentik Pantai Pesona Pulau Rupat. |
| 3 | Login — Default | `03-login-default.png` | Layar autentikasi awal P9; password **tidak diisi otomatis**, informasi akun demo praktikum ditampilkan halus di bawah kartu tanpa mengganggu formulir. |
| 4 | Login — Password Visible | `04-login-password-visible.png` | State toggle ikon mata aktif (`_sembunyikanPassword == false`) dengan fokus input Material Teal `2 dp`. |
| 5 | Login — Validation Error | `05-login-validation-error.png` | State galat validasi inline menggunakan pesan persis dari `lib/utils/validators.dart` (`Format email tidak valid` & `Password minimal 6 karakter`). |
| 6 | Login — Loading | `06-login-loading.png` | State simulasi loading 1 detik (`Future.delayed`) dengan field dinonaktifkan, indikator `CircularProgressIndicator`, dan label `Memproses...`. |
| 7 | Login — Failed | `07-login-failed.png` | State gagal masuk dengan kredensial salah menampilkan SnackBar mengambang `Email atau password salah`. |
| 8 | Register — Default | `08-register-default.png` | Layar registrasi simulasi P9 (4 field: `Nama Lengkap`, `Email`, `Password`, `Konfirmasi Password`) dengan tombol kembali & keterangan simulasi lokal. |
| 9 | Register — Validation Error | `09-register-validation-error.png` | State validasi penuh 4 field menggunakan `validators.dart` (`Nama minimal 3 karakter`, `Format email tidak valid`, `Password minimal 6 karakter`, `Konfirmasi password tidak sama`). |
| 10 | Register — Success | `10-register-success.png` | Kembali ke Login via `Navigator.pop` sambil menampilkan SnackBar `Registrasi berhasil (simulasi)`. |
| 11 | Favorit — Populated | `11-favorit-populated.png` | Tab `Favorit` berisi 3 destinasi nyata dari `daftarKabKota` (**Siak**, **Bengkalis**, **Kuantan Singingi**) dengan foto asli terverifikasi, kartu interaktif menuju Detail, tombol hati Melayu Maroon, dan `NavigationBar` 3 tab (`Favorit` aktif). |
| 12 | Favorit — Empty | `12-favorit-empty.png` | State kosong saat SQLite belum memiliki ID favorit: menampilkan `Belum ada favorit` dan panduan mengetuk ikon hati di Detail. |
| 13 | Favorit — Removed Feedback | `13-favorit-removed-feedback.png` | Umpan balik penghapusan favorit: daftar menyusut dari 3 ke 2 wilayah (`2 Wilayah`) dengan SnackBar `Kabupaten Bengkalis dihapus dari Favorit` + aksi `Batal`. |
| 14 | Profil — Default | `14-profil-default.png` | Tab `Profil` menampilkan `CircleAvatar` monogram, nama awal dari bagian email sebelum `@` (`admin`), email `admin@jelajahriau.id`, status akun & jumlah favorit lokal SQLite, tombol `Edit Nama`, dan tombol destruktif `Keluar`. |
| 15 | Edit Profil — Default | `15-edit-profil-default.png` | Layar `Edit Nama` (dibuka via `await Navigator.push<String>`) dengan input terfokus `Nama Tampilan`, panduan minimal 3 karakter, dan tombol `Simpan` (`Navigator.pop(context, namaBaru)`). |
| 16 | Edit Profil — Validation Error | `16-edit-profil-validation-error.png` | State validasi `validateNama` saat nama kurang dari 3 karakter (`Ab` → `Nama minimal 3 karakter`). |
| 17 | Profil — Saved Feedback | `17-profil-saved-feedback.png` | Layar `Profil` setelah kembali dari Edit Nama menampilkan nama terbaru (`Ardy Riau`, terjaga lintas tab oleh `IndexedStack`) dengan SnackBar `Nama profil berhasil diperbarui`. |
| 18 | Profil — Logout Dialog | `18-profil-logout-dialog.png` | Dialog konfirmasi Material 3 `AlertDialog` (`Keluar dari akun?`, tombol `Batal` & `Keluar` `#BA1A1A`) sebelum `Navigator.pushAndRemoveUntil` ke `LoginScreen` tanpa menghapus favorit SQLite. |

---

## 2. Pemetaan Kontrak Implementasi Aktual (P9–P11)

Seluruh layar dirancang berdasarkan pembacaan langsung terhadap berkas sumber Flutter:

| Berkas Implementasi | Kontrak Aktual yang Dipertahankan |
| --- | --- |
| `lib/screens/login_screen.dart` | Akun dummy `admin@jelajahriau.id` / `riau123`, `Future.delayed(Duration(seconds: 1))`, disable input & tombol `Memproses...` saat loading, `Navigator.pushReplacement` ke `HomeScreen(email: email)`, SnackBar `Email atau password salah`, tombol menuju `RegisterScreen`. |
| `lib/screens/register_screen.dart` | 4 `TextFormField` (`Nama Lengkap`, `Email`, `Password`, `Konfirmasi Password`), 2 eye toggle terpisah, simulasi tanpa database akun, `Navigator.pop` kembali ke Login disertai SnackBar `Registrasi berhasil (simulasi)`. |
| `lib/utils/validators.dart` | Pesan galat persis: `Email wajib diisi`, `Format email tidak valid`, `Password wajib diisi`, `Password minimal 6 karakter`, `Nama wajib diisi`, `Nama minimal 3 karakter`, `Konfirmasi password wajib diisi`, `Konfirmasi password tidak sama`. |
| `lib/screens/home_screen.dart` | `IndexedStack` + Material 3 `NavigationBar` tepat 3 tab: **Jelajah**, **Favorit**, **Profil** (tanpa tab tambahan atau badge angka baru). |
| `lib/screens/favorit_screen.dart` & `lib/providers/favorit_provider.dart` | Membaca `FavoritProvider` (`Set<int>` tersinkronisasi SQLite), menyaring `daftarKabKota`, mengetuk kartu membuka `DetailScreen(kabKota: item)`, teks kosong `Belum ada favorit`, persistensi terjaga saat aplikasi ditutup maupun logout. |
| `lib/screens/profil_screen.dart` | Nama awal dari `email.split('@').first`, `CircleAvatar` inisial, `await Navigator.push<String>` ke `EditProfilScreen`, `AlertDialog` konfirmasi `Keluar dari akun?`, `Navigator.pushAndRemoveUntil(..., (_) => false)` menuju `LoginScreen`. |
| `lib/screens/edit_profil_screen.dart` | Judul `Edit Nama`, satu `TextFormField` bervalidator `validateNama`, tombol `Simpan` memanggil `Navigator.pop(context, _namaController.text.trim())`, tombol Back mengembalikan `null` dengan aman. |

### Catatan Koreografi Splash Tanpa Package Tambahan (Flutter Built-in)
- **Native Android Launch (`01`):** Latar solid `#245447` + ikon vektor `Lancang Kuning Crest` di zona aman `224 dp` (konfigurasi drawable/theme Android 12+, tanpa animasi atau foto).
- **Flutter Animated Splash (`02`):** Transisi mulus `0–1250 ms` memakai `SingleTickerProviderStateMixin` + `AnimationController(duration: Duration(milliseconds: 1100))`:
  - `0–350 ms`: `FadeTransition` lembut foto Pantai Pesona Pulau Rupat di bawah scrim Riau Forest.
  - `200–750 ms`: `FadeTransition` + `SlideTransition` (`Offset(0, 0.08)` → `Offset.zero`) pada wordmark `Jelajah Riau`, *Pucuk Rebung Divider*, dan tagline `Temukan Pesona Bumi Lancang Kuning`.
  - `1250 ms`: `Navigator.pushReplacement` menuju `LoginScreen` (mematuhi `MediaQuery.disableAnimations` untuk aksesibilitas *reduced motion*).

---

## 3. Komponen Reusable (`02 Components V2.1`)

Seluruh komponen Milestone 1 & Milestone 2 dipertahankan utuh tanpa modifikasi merusak.

| Komponen | Status | Dipakai pada Layar Milestone 3 |
| --- | --- | --- |
| `Brand / Lancang Kuning Crest` (`112 × 112`) | Dipakai ulang (M1) | `01`, `02` (Splash Native & Animated) |
| `Motif / Pucuk Rebung Divider` (`176 × 12`) | Dipakai ulang (M1) | `02`, `03–07`, `10`, `11–14`, `17–18` (maks. 1 per layar) |
| `Action / Back Circle` (`44 × 44`) | Dipakai ulang (M2) | `08`, `09`, `15`, `16` (Register & Edit Profil) |
| `Brand / Lancang Kuning Crest — Compact` (`60 × 60`) | Baru (M3) | Medallion header Login (`03–07`, `10`) — skala vektor 0.536× tanpa clipping |
| `Nav / Bottom M3 — Favorit Active` (`393 × 78`) | Baru (M3) | `11`, `12`, `13` (Tab Favorit aktif `#D4E8E2`) |
| `Nav / Bottom M3 — Profil Active` (`393 × 78`) | Baru (M3) | `14`, `17`, `18` (Tab Profil aktif `#D4E8E2`) |
| `Dialog / Logout Confirmation` (`316 dp`) | Baru (M3) | `18` (`AlertDialog` M3 radius `28 dp`, aksi destruktif `#BA1A1A`) |

---

## 4. Audit Visual, Aksesibilitas & Teknis

Audit dilakukan mengacu pada `DESIGN_SYSTEM.md`, `MILESTONE_2.md`, serta prinsip aksesibilitas `ui-ux-pro-max` (`pro-rules.md` & UX domain check):

- **Font Report (`file.fontReport`):** `missing: 0`, `total: 2` (`Playfair Display` & `Lato`, bobot `Regular` & `Bold` saja).
- **Ukuran & Konsistensi Viewport:** Seluruh 18 layar seragam `393 × 852 dp` (ekspor 2× `786 × 1704 px`).
- **Koreksi Audit Visual Pra-Ekspor:**
  1. Ditemukan pemotongan vektor pada instansi crest `112 × 112` yang diperkecil ke `60 × 60` di medallion Login → diperbaiki dengan membuat komponen vektor berskala penuh `Brand / Lancang Kuning Crest — Compact` (`60 × 60`) sehingga siluet kapal tampil utuh dan tajam pada seluruh layar Login (`03–07`, `10`).
  2. Ditemukan jarak titik peringatan pada SnackBar `07 — Login Failed` terlalu rapat → diubah ke `mainAlign: min`, `gap: 10` sehingga spasi antara indikator error dan teks sejajar bersih.
  3. Penyeimbangan jarak vertikal tautan `Sudah punya akun? Masuk` pada `08 — Register Default` agar serasi dengan `09 — Register Validation Error`.
- **Aksesibilitas & Anti-AI-Slop:**
  - Target sentuh tombol utama `48–50 dp`, tombol kembali & hati `>= 40–44 dp` (dengan area ketuk Flutter `48 × 48 dp`), label form eksplisit di atas tiap field (bukan placeholder-only), pesan galat inline tepat di bawah field terkait, dan warna tidak menjadi satu-satunya penanda status (didampingi ikon & teks).
  - Nol glassmorphism dekoratif, nol glow, nol gambar AI, seluruh foto pada Splash & Favorit menggunakan aset autentik terverifikasi dari `design/v2.1/assets/photos/`.
- **Preservasi Terverifikasi:** V1 (`21/21`), V2 (`7/7`), Milestone 1 (`4/4` PNG), Milestone 2 (`7/7` PNG), halaman FigCraft 1–4, dan kode Flutter P8–P12 tetap utuh tanpa perubahan.

---

## 5. Revisi Branding Developer (Terpisah & Dapat Dipulihkan)

Revisi branding developer ditambahkan secara terpisah tanpa menimpa master V2.1 pra-branding maupun ekspor asli Milestone 3 sehingga desain sebelumnya tetap utuh dan dapat dipulihkan kapan saja.

- **Identitas Developer:** `@ardhycrjr24` · `By Anak Terubuk Dev`
- **Master Revisi Branding (Terpisah):** `design/v2.1/jelajah-riau-branding-rev.figcraft` (hanya mengubah halaman `05 Splash, Authentication & Personal Area — Milestone 3`; halaman 1, 2, 3, 4, dan 6 tidak diubah)
- **Master Pra-Branding yang Dipertahankan Utuh:** `design/v2.1/jelajah-riau.figcraft` (beserta seluruh 18 PNG asli di `design/v2.1/exports/milestone-3/`)
- **Direktori Ekspor PNG Revisi (2× `786 × 1704 px`):** `design/v2.1/exports/milestone-3-branding-rev/`

### 5.1. Penempatan & Keputusan Kontrak
1. **Splash Screen Flutter Animated (`02-splash-flutter-animated.png`):**
   - Menambahkan blok kredit tenang di bagian bawah (`y: 782`, di bawah `12 KABUPATEN & KOTA · PROVINSI RIAU` dan di atas bilah gestur `y: 836`) dengan pergeseran mikro `Bottom Anchor S2` (`y: 740 → 716`).
   - Logo/crest *Lancang Kuning*, wordmark `Jelajah Riau`, *Pucuk Rebung Divider*, tagline, foto Pantai Pesona Pulau Rupat, dan koreografi animasi tidak diubah.
   - **Native Android Splash (`01`) tidak diubah:** sesuai keterbatasan Android 12+ SplashScreen API yang hanya menyediakan satu slot branding statis tanpa tata letak teks kustom multi-baris.
2. **Halaman Profil (`14-profil-default.png`, `17-profil-saved-feedback.png`, `18-profil-logout-dialog.png`):**
   - Menambahkan blok footer di bawah tombol `Keluar` (`y: 604`, jarak `58 dp` di bawah tombol `Keluar` dan `50 dp` di atas `SnackBar` pada layar `17`) yang diawali garis pemisah tipis `120 × 1 dp` (`#DDD5C6`) agar jelas berperan sebagai footer dan bukan menu baru.
   - Fungsi `Edit Nama`, `Keluar`, dialog konfirmasi Logout, dan 3 tab `NavigationBar` tidak diubah.
3. **Halaman Tentang Aplikasi:**
   - Tidak ditambahkan halaman Tentang baru maupun tab navigasi tambahan karena berada di luar kontrak P8–P12; kredit developer cukup ditempatkan pada Splash Flutter Animated dan footer Profil.

### 5.2. Spesifikasi Node, Tipografi, Warna & Kontras

| Layar (`05 Milestone 3`) | Node yang Diubah / Ditambahkan | Teks | Tipografi | Warna & Kontras | Berkas Ekspor (`milestone-3-branding-rev/`) |
| --- | --- | --- | --- | --- | --- |
| `02 — Splash Flutter Animated` (`1155`) | Geser `Bottom Anchor S2` (`1167`: `y: 740 → 716`); tambah `Developer Credit S2` (`2960`: `2961`, `2962`) | `@ardhycrjr24` / `By Anak Terubuk Dev` | `Lato Bold 10.5 sp` (`+0.3 px`) / `Lato Regular 10.5 sp` (`+0.25 px`) | `#F5F0E5D6` & `#F5F0E5B8` di atas scrim gelap `#122922F2` (terbaca jelas, kontras > 7:1) | `02-splash-flutter-animated.png` (`786 × 1704 px`) |
| `14 — Profil — Default` (`1899`) | Tambah `Developer Footer P14` (`2963`: divider `2964`, teks `2966`, `2967`, `2968`) | `Developer` / `@ardhycrjr24` / `By Anak Terubuk Dev` | `Lato Bold 10.5 sp` (`+0.8 px`) / `Lato Bold 11 sp` (`+0.2 px`) / `Lato Regular 10.5 sp` (`+0.2 px`) | Divider `#DDD5C6`; `#4A5D56` (**6.17:1 AA**) & `#245447` (**7.59:1 AAA**) di atas Gading `#F5F0E5` | `14-profil-default.png` (`786 × 1704 px`) |
| `17 — Profil — Saved Feedback` (`2011`) | Tambah `Developer Footer P17` (`2969`: `2970`, `2972`, `2973`, `2974`) | Sama dengan `14` (bebas tabrakan `50 dp` di atas SnackBar) | Sama dengan `14` | Sama dengan `14` | `17-profil-saved-feedback.png` (`786 × 1704 px`) |
| `18 — Profil — Logout Dialog` (`2075`) | Tambah `Developer Footer P18` (`2975`, `index: 6` di belakang `Modal Scrim 18`: `2976`, `2978`, `2979`, `2980`) | Sama dengan `14` (terlihat konsisten di balik scrim modal) | Sama dengan `14` | Sama dengan `14` | `18-profil-logout-dialog.png` (`786 × 1704 px`) |
