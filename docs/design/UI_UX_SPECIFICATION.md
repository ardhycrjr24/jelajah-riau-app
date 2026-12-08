# Spesifikasi UI/UX — Jelajah Riau (P8–P12)

Dokumen ini menjelaskan spesifikasi layar demi layar, alur navigasi, variasi state, keputusan fitur opsional, dan pemetaan kepatuhan terhadap kebutuhan tugas perkuliahan **P8–P12** serta [`BRIEF.md`](../../BRIEF.md).

---

## 1. Arsitektur Layar & Pemetaan File Flutter

Terdapat **7 tampilan UI** yang dirancang di FigCraft. Secara implementasi Flutter, `HomeScreen` berfungsi sebagai wadah tiga tab (`NavigationBar` + `IndexedStack`), sehingga menghasilkan **8 file layar** di `lib/screens/` dan **2 widget reusable utama** di `lib/widgets/`:

| No | Tampilan UI (FigCraft) | File Target (`lib/screens/`) | Modul P8–P12 | Ekspor PNG |
| :-: | :--- | :--- | :---: | :--- |
| 1 | `01 — Login` | `login_screen.dart` | P9, P10, P11 | [`01-login.png`](../../design/exports/01-login.png) |
| 2 | `02 — Registrasi` | `register_screen.dart` | P9, P10 | [`02-registrasi.png`](../../design/exports/02-registrasi.png) |
| — | *(Wadah 3 Tab M3)* | `home_screen.dart` | P10, P11 | *(Tampil di layar 3, 4, 5)* |
| 3 | `03 — Home / Jelajah` | `jelajah_screen.dart` | P8, P10, P11 | [`03-home-jelajah.png`](../../design/exports/03-home-jelajah.png) |
| 4 | `04 — Favorit (Terisi)` | `favorit_screen.dart` | P10, P11 | [`04-favorit-terisi.png`](../../design/exports/04-favorit-terisi.png) |
| 5 | `05 — Profil` | `profil_screen.dart` | P10, P11 | [`05-profil.png`](../../design/exports/05-profil.png) |
| 6 | `06 — Edit Profil` | `edit_profil_screen.dart` | P11 | [`06-edit-profil.png`](../../design/exports/06-edit-profil.png) |
| 7 | `07 — Detail (Bengkalis · Favorit)` | `detail_screen.dart` | P8, P10, P11, P12 | [`07-detail-bengkalis-favorit.png`](../../design/exports/07-detail-bengkalis-favorit.png) |

---

## 2. Alur Navigasi Aplikasi

```mermaid
flowchart TD
    Login["01 Login"] -->|"Belum punya akun? Daftar (push)"| Register["02 Registrasi"]
    Register -->|"Kembali / Sudah punya akun? Masuk (pop)"| Login
    Login -->|"Login valid (pushReplacement)"| Home["HomeScreen (NavigationBar 3 Tab + IndexedStack)"]

    subgraph Tabs["Tab di dalam HomeScreen"]
        Jelajah["03 Jelajah (Tab Default)"]
        Favorit["04 Favorit"]
        Profil["05 Profil"]
    end

    Home --- Jelajah
    Home --- Favorit
    Home --- Profil

    Jelajah -->|"Ketuk KabKotaCard (push)"| Detail["07 Detail Kabupaten/Kota"]
    Favorit -->|"Ketuk KabKotaCard (push)"| Detail
    Detail -->|"Ikon Hati AppBar"| Detail
    Detail -->|"Baca di Wikipedia / Telepon (url_launcher)"| External["Browser / Dialer Android"]

    Profil -->|"Ketuk Edit Nama (push)"| EditProfil["06 Edit Profil"]
    EditProfil -->|"Simpan / Kembali (pop)"| Profil
    Profil -->|"Ketuk Keluar (showDialog)"| DialogLogout["AlertDialog Konfirmasi Logout"]
    DialogLogout -->|"Batal (pop dialog)"| Profil
    DialogLogout -->|"Keluar (pushAndRemoveUntil)"| Login
```

---

## 3. Spesifikasi 7 Layar Utama (`03 Screens — Core`)

### 3.1 `01 — Login` (`login_screen.dart`)
- **Tujuan:** Gerbang autentikasi simulasi pengguna (akun dummy: `admin@jelajahriau.id` / `riau123`).
- **Struktur Visual:**
  1. Header merek di tengah atas: lencana kompas (`primaryContainer` `#9EF2E4`), judul **Jelajah Riau**, subjudul *"Panduan 12 Kabupaten & Kota di Provinsi Riau"*.
  2. Kartu form elevated putih (`Masuk ke akun`):
     - Input **Email** (`Icons.mail_outline`, keyboard email).
     - Input **Password** (`Icons.lock_outline`, *obscureText* aktif dengan **ikon mata** `Icons.visibility_off`/`Icons.visibility`).
     - Tombol penuh **Masuk** (`FilledButton`, `height: 50 dp`).
  3. Baris tautan bawah: *"Belum punya akun? **Daftar**"* (`TextButton` menuju `RegisterScreen`).
- **Validasi & Interaksi (P9):** Email wajib diisi & format valid, password minimal 6 karakter; saat proses submit tombol dinonaktifkan dengan spinner (`S01`); jika kredensial salah tampil `SnackBar` *"Email atau password salah"* (`S02`).

### 3.2 `02 — Registrasi` (`register_screen.dart`)
- **Tujuan:** Pendaftaran akun baru (simulasi P9).
- **Struktur Visual:**
  1. `AppBar` dengan tombol kembali + judul **Daftar Akun**.
  2. Kalimat pengantar singkat.
  3. Kartu form elevated putih berisi 4 `TextFormField`:
     - **Nama Lengkap** (`Icons.person_outline`)
     - **Email** (`Icons.mail_outline`)
     - **Password** (`Icons.lock_outline` + ikon mata + teks bantu *"Minimal 6 karakter"*)
     - **Konfirmasi Password** (`Icons.lock_outline` + ikon mata)
     - Tombol penuh **Daftar** (`FilledButton`).
  4. Tautan bawah: *"Sudah punya akun? **Masuk**"*.
- **Validasi (P9):** Nama minimal 3 karakter, email wajib & valid, password minimal 6 karakter, konfirmasi harus sama (`S03`). Jika valid menampilkan `SnackBar` *"Registrasi berhasil (simulasi)"*.

### 3.3 `03 — Home / Jelajah` (`home_screen.dart` + `jelajah_screen.dart`)
- **Tujuan:** Daftar utama 12 kabupaten/kota di Provinsi Riau beserta pencarian real-time (P8, P10).
- **Struktur Visual:**
  1. `AppBar`: judul **Jelajah Riau** di kiri + pil tonal `12 Wilayah` di kanan (berubah dinamis saat pencarian aktif).
  2. Kolom pencarian pill (`Cari kabupaten atau kota...`, `Icons.search`; tombol hapus `Icons.close` muncul saat ada teks).
  3. `ListView.builder` berisi `KabKotaCard` yang memakai data nyata `kab_kota_data.dart` (Pekanbaru, Dumai, Bengkalis, Siak, Kampar, Pelalawan, Rokan Hilir, Rokan Hulu, Kuantan Singingi, Indragiri Hulu, Indragiri Hilir, Kepulauan Meranti).
     - Setiap kartu berisi `CircleAvatar` inisial (`primaryContainer`), nama wilayah, subjudul `Jenis • Ibu Kota`, dan `Icons.chevron_right`.
     - **Tanpa ikon hati di kartu**, **tanpa toggle List/Grid**, dan **tanpa Drawer**.
  4. Garis pemisah tipis + `NavigationBar` Material 3 dengan 3 tab: **Jelajah** (aktif), **Favorit** (tanpa badge angka), **Profil**.

### 3.4 `04 — Favorit (Terisi)` (`favorit_screen.dart`)
- **Tujuan:** Menampilkan daftar kabupaten/kota yang disimpan pengguna ke perangkat via `FavoritProvider` + `SharedPreferences` (P11).
- **Struktur Visual:**
  1. `AppBar`: judul **Favorit**.
  2. Teks keterangan singkat: *"Wilayah Riau yang Anda simpan di perangkat"*.
  3. Daftar `KabKotaCard` konsisten (contoh desain: Bengkalis, Siak, Kampar) — mengetuk kartu membuka `DetailScreen`.
  4. `NavigationBar` dengan tab **Favorit** aktif.
- **State Kosong:** Jika belum ada favorit, menampilkan medali hati kosong + teks *"Belum ada favorit"* (`S06`).

### 3.5 `05 — Profil` (`profil_screen.dart`)
- **Tujuan:** Menampilkan identitas pengguna aktif, akses ubah nama tampilan, dan tombol keluar aplikasi (P10, P11).
- **Struktur Visual:**
  1. `AppBar`: judul **Profil**.
  2. Kartu profil elevated: `CircleAvatar` besar inisial (`76 dp`), nama tampilan (bawaan awal dari prefix email login, mis. `admin`, lalu diperbarui via Edit Profil), email (`admin@jelajahriau.id`), garis pemisah tipis, dan baris status (`Status Akun` · `Aktif · Jelajah Riau`).
  3. Dua tombol aksi penuh:
     - **Edit Nama** (`FilledButton.icon`, `Icons.edit_outlined`) → menuju `EditProfilScreen`.
     - **Keluar** (`OutlinedButton.icon` beraksen `error` `#BA1A1A`, `Icons.logout`) → memunculkan `AlertDialog` konfirmasi logout (`S07`).
  4. `NavigationBar` dengan tab **Profil** aktif.

### 3.6 `06 — Edit Profil` (`edit_profil_screen.dart`)
- **Tujuan:** Mengubah nama tampilan pengguna pada `UserProvider` (P11).
- **Struktur Visual:**
  1. `AppBar`: tombol kembali + judul **Edit Nama**.
  2. Kartu form elevated dengan input fokus **Nama Tampilan** (contoh nilai baru: `Ardiansyah`), teks panduan *"Wajib diisi, minimal 3 karakter. Tekan kembali jika ingin membatalkan perubahan."*, serta tombol **Simpan** (`FilledButton`).
- **Alur Cerita Desain:** Dari nama bawaan `admin` pada layar Profil (`05 — Profil`), pengguna mengubah nama menjadi `Ardiansyah` pada layar ini lalu menekan **Simpan** untuk memperbarui state `UserProvider` dan kembali ke tab Profil.

### 3.7 `07 — Detail (Bengkalis · Favorit)` (`detail_screen.dart`)
- **Tujuan:** Menampilkan informasi lengkap kabupaten/kota, cuaca langsung dari OpenWeather API, status favorit, serta tautan Wikipedia dan Telepon (P8, P10, P11, P12).
- **AppBar:** Tombol kembali + nama singkat wilayah (`Bengkalis`) + tombol ikon hati (`IconButton` wajib: `Icons.favorite` warna `#BA1A1A` saat favorit, `Icons.favorite_border` saat belum favorit).
- **Urutan Vertikal Wajib (Atas ke Bawah):**
  1. **Header Banner** (`primaryContainer` `#9EF2E4`): lencana `Icons.location_city`, eyebrow `PROVINSI RIAU · KABUPATEN`, judul lengkap `namaLengkap` (*Kabupaten Bengkalis*).
  2. **Info Card:** Baris **Ibu Kota** (`Icons.place_outlined` → `Bengkalis`) + divider tipis + baris **Koordinat** (`Icons.my_location` → `1.4700, 102.1000`).
  3. **`CuacaCard` (OpenWeather):** Eyebrow `CUACA SAAT INI`, lencana ikon cuaca (`tertiaryContainer`), suhu utama (`29°C`), deskripsi (`Awan tersebar`), dan dua chip tonal (`Kelembapan 78%`, `Angin 2.1 m/s`).
  4. **Deskripsi Card:** Judul `Tentang Wilayah` + teks persis dari `kab_kota_data.dart` (*"Kabupaten pesisir di tepi Selat Malaka dengan budaya Melayu yang kuat."*).
  5. **Tombol "Baca di Wikipedia":** `FilledButton.icon` penuh (`Icons.open_in_new`) → `url_launcher` ke halaman Wikipedia wilayah.
  6. **Tombol "Telepon":** `OutlinedButton.icon` penuh (`Icons.phone_outlined`) → `url_launcher` skema `tel:`.

---

## 4. Spesifikasi 9 Variasi State (`04 States & Variations`)

Seluruh variasi state di bawah merupakan representasi kondisi antarmuka dari 7 layar utama (bukan halaman tambahan):

| Kode | Nama Frame | Kondisi yang Ditampilkan | Ekspor PNG |
| :---: | :--- | :--- | :--- |
| `S01` | Login (Loading) | Input nonaktif (`surfaceContainerLow`), tombol `Memproses...` dengan spinner arc M3 (`CircularProgressIndicator`). | [`s01-login-loading.png`](../../design/exports/s01-login-loading.png) |
| `S02` | Login (Validasi & Error) | Error inline (`Format email tidak valid`, `Password minimal 6 karakter`) + `SnackBar` mengambang *"Email atau password salah"*. | [`s02-login-error.png`](../../design/exports/s02-login-error.png) |
| `S03` | Registrasi (Validasi Error) | Seluruh 4 pesan validasi error P9 tampil jelas tanpa terpotong (`Nama minimal 3 karakter`, `Email wajib diisi`, `Password minimal 6 karakter`, `Konfirmasi password tidak sama`). | [`s03-registrasi-error.png`](../../design/exports/s03-registrasi-error.png) |
| `S04` | Jelajah (Pencarian `"kam"`) | Input fokus `"kam"` + tombol clear `×`, badge `1 Wilayah`, menampilkan hanya kartu **Kampar** (`Kabupaten • Bangkinang`). | [`s04-jelajah-pencarian.png`](../../design/exports/s04-jelajah-pencarian.png) |
| `S05` | Jelajah (Kosong `"xyz"`) | Input fokus `"xyz"`, badge `0 Wilayah`, empty state **"Tidak ditemukan"** + tombol `Reset pencarian`. | [`s05-jelajah-kosong.png`](../../design/exports/s05-jelajah-kosong.png) |
| `S06` | Favorit (Kosong) | Empty state tab Favorit dengan medali hati outline + judul **"Belum ada favorit"** + panduan singkat. | [`s06-favorit-kosong.png`](../../design/exports/s06-favorit-kosong.png) |
| `S07` | Profil (Dialog Logout) | Layar Profil di balik scrim gelap 45% dengan `AlertDialog` M3 (`Keluar dari akun?`, `Batal`, `Keluar` merah). | [`s07-profil-dialog-logout.png`](../../design/exports/s07-profil-dialog-logout.png) |
| `S08` | Detail (Belum Favorit · Cuaca Loading) | **Kabupaten Siak** (`Siak Sri Indrapura`, `0.8000, 102.0500`), ikon hati outline di AppBar, dan `CuacaCard` state Loading (*"Memuat data cuaca terkini..."*). | [`s08-detail-siak-cuaca-loading.png`](../../design/exports/s08-detail-siak-cuaca-loading.png) |
| `S09` | Detail (Cuaca Error · Coba Lagi) | **Kota Pekanbaru** (`Pekanbaru`, `0.5071, 101.4478`), ikon hati outline di AppBar, dan `CuacaCard` state Error (*"Gagal memuat cuaca"* + tombol **`Coba lagi`**). | [`s09-detail-pekanbaru-cuaca-error.png`](../../design/exports/s09-detail-pekanbaru-cuaca-error.png) |

---

## 5. Kepatuhan Keputusan Fitur Opsional

| Fitur Opsional | Keputusan | Status di Desain FigCraft |
| :--- | :---: | :--- |
| Pesan `"Tidak ditemukan"` saat pencarian kosong | **Disetujui** | Diterapkan pada `S05 — Jelajah (Kosong "xyz")` |
| Ikon mata tampil/sembunyi password | **Disetujui** | Diterapkan pada Login (`01`, `S01`, `S02`) & Registrasi (`02`, `S03`) |
| Dialog konfirmasi sebelum logout | **Disetujui** | Diterapkan pada `02 Components` & `S07 — Profil (Dialog Logout)` |
| Ikon hati di AppBar halaman Detail | **Wajib** | Diterapkan aktif (`07 — Detail`) & nonaktif (`S08`, `S09`) |
| Toggle List/Grid | **Ditiadakan** | Tidak dibuat |
| Drawer Tentang Aplikasi | **Ditiadakan** | Tidak dibuat |
| Badge jumlah favorit pada NavigationBar | **Ditiadakan** | Tidak dibuat |
| Ikon hati pada setiap kartu kabupaten/kota | **Ditiadakan** | Tidak dibuat (`KabKotaCard` hanya menampilkan avatar, nama, jenis·ibukota, chevron) |

---

## 6. Matriks Kepatuhan Kebutuhan P8–P12

| Modul | Persyaratan Wajib Dosen | Pemenuhan pada Desain |
| :---: | :--- | :--- |
| **P8** | Material 3 (`seedColor: Colors.teal`), 12 data nyata `kab_kota_data.dart`, `KabKotaCard`, pencarian real-time, halaman Detail (`namaLengkap`, Ibu Kota, Koordinat, Deskripsi). | `01 Foundations`, `02 Components`, `03 — Home / Jelajah`, `07 — Detail`, `S04`, `S05`. |
| **P9** | Form Login (`admin@jelajahriau.id` / `riau123`) & Registrasi, validasi (`TextFormField` + `GlobalKey<FormState>`), loading state, error `SnackBar`. | `01 — Login`, `02 — Registrasi`, `S01`, `S02`, `S03`. |
| **P10** | `HomeScreen` dengan `NavigationBar` 3 tab (Jelajah, Favorit, Profil) + `IndexedStack`, `DetailScreen` dengan tombol **Baca di Wikipedia** & **Telepon** (`url_launcher`), alur `push`/`pushReplacement`/`pop`. | `03`–`07`, seluruh tab `NavigationBar`, blok tombol 5 & 6 di Detail. |
| **P11** | State bersama via `Provider` (`UserProvider`, `FavoritProvider`), persistensi favorit via `SharedPreferences`, ikon favorit di AppBar Detail, tab Favorit (terisi & kosong), `EditProfilScreen` (`Edit Nama`), Logout. | `04 — Favorit (Terisi)`, `S06 — Favorit (Kosong)`, `05 — Profil`, `06 — Edit Profil`, `S07 — Dialog Logout`, `07`/`S08`/`S09`. |
| **P12** | Integrasi OpenWeather API (`CuacaService`), widget `CuacaCard` dengan 3 kondisi (Loading, Sukses menampilkan suhu/deskripsi/kelembapan/angin, Error + tombol **`Coba lagi`**). | `02 Components` (3 state `CuacaCard`), `07 — Detail` (Sukses), `S08` (Loading), `S09` (Error). |

---

## 7. Catatan Handoff Implementasi Flutter

- Seluruh gaya warna cukup diinisialisasi di `main.dart` melalui:
  `ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal))` — warna token pada `DESIGN_SYSTEM.md` otomatis ter-generate oleh Flutter Material 3.
- Jangan menambahkan package UI eksternal di luar izin dosen (`provider`, `shared_preferences`, `url_launcher`, `http` sesuai modul P10–P12).
- Desain ini siap ditinjau pengguna sebelum tahap inisialisasi proyek Flutter (`flutter create`) dan implementasi kode dimulai.
