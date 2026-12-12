# Jelajah Riau V2.1 — Spesifikasi UI/UX (Milestone 1)

**Cakupan Dokumen:** Hanya **Milestone 1** — Splash Screen (Native & Animated) dan Home Screen (`Jelajah`). Layar lain (Login, Registrasi, Detail, Favorit, Profil, Edit Profil) belum dirancang pada tahap ini menunggu persetujuan visual Milestone 1.
**Master FigCraft:** `design/v2.1/jelajah-riau.figcraft`
**Ekspor PNG (2×):**
- `design/v2.1/exports/00-foundations-v2.1.png`
- `design/v2.1/exports/01a-splash-native-v2.1.png`
- `design/v2.1/exports/01b-splash-animated-v2.1.png`
- `design/v2.1/exports/02-home-jelajah-v2.1.png`

---

## 1. Layar 01A — Splash Native V2.1 (Android 12+ Launch)

**Tujuan:** Memberi bingkai peluncuran instan bebas layar putih sebelum mesin Flutter selesai merender frame pertama, lalu menyambung mulus ke Splash Animated V2.1.

### Struktur Visual (`412 × 917 dp`)
- **Latar belakang solid:** Riau Forest `#245447` (100% realistis untuk `windowSplashScreenBackground` Android 12+ tanpa foto atau gradien).
- **Zona aman ikon Android 12:** Lingkaran panduan halus `240 × 240 dp` (hanya penanda desain; saat implementasi menggunakan adaptive icon/drawable transparan `Brand / Lancang Kuning Crest` `112 × 112 dp` tepat di tengah).
- **Penanda merek bawah:** `Jelajah Riau` (`Playfair Display` Bold 20 sp, `#F5F0E5`) + `PROVINSI RIAU` (`Lato` Bold 10 sp, `#E6D3A3`) sesuai slot `windowSplashScreenBrandingImage`.
- **Anti-klise:** Nol glow, nol partikel, nol spinner berat.

---

## 2. Layar 01B — Splash Animated V2.1 (Flutter Animated Splash)

**Tujuan:** Memperkenalkan identitas Melayu Riau secara tenang, singkat, dan berkesan dalam waktu **≤ 1,3 detik** sebelum berpindah ke layar awal aplikasi (`LoginScreen` sesuai P9–P12).

### Struktur Visual (`412 × 917 dp`)
- **Fotografi autentik penuh:** `bengkalis-pantai-pesona-rupat.jpg` — foto dokumentasi asli fajar di **Pantai Pesona, Pulau Rupat, Kabupaten Bengkalis** (`CC BY-SA 4.0`, Dea Paramita, Wikimedia Commons).
- **Scrim atmosferik Riau Forest:** Satu gradien vertikal terkendali (`#193C33EB` atas → `#1D463BC2` 36% → `#193C334D` 60% agar semburat fajar, ombak, dan perahu kayu pesisir Rupat tetap terlihat jelas → `#16332BA8` 79% → `#122922F2` bawah demi kontras teks AAA).
- **Lockup tengah-atas (`y: 196`):**
  1. `Brand / Lancang Kuning Crest` (`112 × 112 dp`) — posisi selaras dari Native Splash untuk kontinuitas gerakan.
  2. `Jelajah Riau` (`Playfair Display` Bold `38 sp`, `#F5F0E5`).
  3. `Motif / Pucuk Rebung Divider` (`176 × 12 dp`, `#C49A3A` + inti `#7A263A`).
  4. Tagline wajib: **`Temukan Pesona Bumi Lancang Kuning`** (`Lato` Regular `15 sp`, `#F5F0E5EE`).
- **Jangkar bawah (`y: 804`):**
  1. Keterangan lokasi autentik: `Pantai Pesona, Pulau Rupat · Kabupaten Bengkalis` (`Lato` Regular `11 sp`).
  2. Garis progres tipis `132 × 3 dp` (jalur `#F5F0E533`, isian aktif `#C49A3A`).
  3. Label `12 KABUPATEN & KOTA · PROVINSI RIAU` (`Lato` Bold `10 sp`, `#E6D3A3`).

### Koreografi Transisi Realistis (≤ 1,3 Detik)
| Waktu | Tahap | Gerakan |
| --- | --- | --- |
| `0 ms` | Handoff Native → Flutter | Latar `#245447` & posisi `Lancang Kuning Crest` identik sehingga transisi bebas kedip |
| `120–450 ms` | Foto & Scrim | Foto Pantai Pesona Pulau Rupat melakukan *fade-in* lembut (`Curves.easeOut`) |
| `280–780 ms` | Tipografi & Motif | Wordmark `Jelajah Riau`, *Pucuk Rebung Divider*, dan tagline masuk dengan *fade + slide* halus `8 dp` |
| `1250 ms` | Navigasi Otomatis | `Navigator.pushReplacement` ke `LoginScreen` (saat `MediaQuery.disableAnimations` aktif, animasi dilewati dan langsung transisi tenang) |

---

## 3. Layar 02 — Home / Jelajah V2.1 (`DaftarScreen` di dalam `HomeScreen`)

**Tujuan:** Menghadirkan pengalaman jelajah pariwisata editorial khas Melayu Riau sambil mempertahankan 100% arsitektur, interaksi, dan kriteria penerimaan P8–P12.

### Struktur Visual (`412 × 917 dp`, Kanvas Gading `#F5F0E5`)
1. **Masthead Editorial (`y: 50`):**
   - Kiri: Eyebrow `PROVINSI RIAU` (`#006A60` Material Teal) + Judul `Jelajah Riau` (`Playfair Display` Bold `28 sp`, `#172722`).
   - Kanan: Pil tonal `12 Wilayah` (`#005048` di atas `#D4E8E2`) yang menampilkan jumlah dinamis hasil daftar P8.
2. **Bilah Pencarian (`y: 120`, `372 × 50 dp`):**
   - Komponen `Search / Editorial Bar V2.1` (`#FCFBF7`, garis tepi `#DDD5C6`, ikon kaca pembesar `#006A60`, placeholder `"Cari kabupaten atau kota..."`).
   - Perilaku P8 tetap identik: memfilter `daftarKabKota` berdasarkan field `nama` secara *case-insensitive* menggunakan `setState`.
3. **Hero Card — Istana Siak Sri Indrapura (`y: 186`, `372 × 212 dp`, radius `20 dp`):**
   - Foto dokumentasi asli: `siak-istana-sri-indrapura.jpg` (`Istana Kerajaan Siak (1)`, `CC BY-SA 3.0`, Wagino 20100516).
   - Tag solid **Melayu Maroon** (`#7A263A`): `WARISAN SIAK` (tanpa blur/glassmorphism).
   - Scrim bawah Riau Forest agar judul `Istana Siak Sri Indrapura` dan keterangan faktual `Kabupaten Siak · Ibu Kota Siak Sri Indrapura` terbaca kontras AAA.
   - Tombol bulat Gading (`36 × 36 dp`) dengan panah Material Teal (`#006A60`) sebagai isyarat navigasi langsung menuju `DetailScreen(kabKota: Siak)`.
4. **Pemisah Budaya Minimal (`y: 414`):**
   - Satu instansi `Motif / Pucuk Rebung Divider` di tengah layar sebagai batas tenang antara Hero dan direktori 12 wilayah.
5. **Tajuk Direktori (`y: 438`):**
   - Kiri: `Jelajahi Wilayah` (`Playfair Display` Bold `18 sp`).
   - Kanan: `12 Kabupaten & Kota` (`Lato` Regular `12 sp`, `#4A5D56`).
6. **Ritme Kartu Editorial Non-Seragam (Mempertahankan Daftar 12 Wilayah P8):**
   - **Kartu 1 (Lead Kota — Lebar Horizontal `372 × 104 dp`):** **Pekanbaru** dengan foto asli `pekanbaru-anjung-seni-idrus-tintin.jpg`, penanda **Melayu Maroon** `KOTA · Ibu Kota Provinsi`, `Ibu Kota: Pekanbaru`, dan ringkasan faktual `Pusat pemerintahan & perdagangan Riau`.
   - **Kartu 2 & 3 (Pasangan 2 Kolom `180 × 186 dp`):**
     - **Bengkalis** — foto asli `bengkalis-rumah-melayu.jpg`, label `KABUPATEN` (`#245447`), `Ibu Kota: Bengkalis`, catatan `Pesisir Selat Malaka`.
     - **Kampar** — foto asli `kampar-candi-muara-takus.jpg`, label `KABUPATEN` (`#245447`), `Ibu Kota: Bangkinang`, catatan `Candi Muara Takus`.
   - **Kartu 4 dan seterusnya (Scroll Lanjutan — contoh `Dumai`):** Wilayah yang dokumentasi foto aslinya masih berstatus `BELUM TERPENUHI` ditampilkan secara jujur menggunakan **tile monogram tipografi Riau Forest** (`DM` untuk Dumai) — tidak pernah diganti diam-diam dengan gambar AI atau foto daerah lain.
7. **Material 3 NavigationBar (`y: 839`, `412 × 78 dp`):**
   - Komponen `Nav / Bottom M3 V2.1` dengan tiga tab tetap: **Jelajah** (aktif), **Favorit**, **Profil** (`IndexedStack` P10 dipertahankan).

### Perilaku Saat Pencarian Aktif (Kompatibilitas P8)
- Saat pengguna mengetik query pencarian (mis. `kam` atau `xyz`), **Hero Card dan Pucuk Rebung Divider disembunyikan sementara**, jumlah di pil kanan diperbarui secara dinamis (`1 Wilayah` / `0 Wilayah`), dan daftar menampilkan hasil cocok pada `kabKota.nama` saja.
- Query `kam` menampilkan **Kampar** saja; query `xyz` menampilkan *empty state* tanpa crash.
- State teks pencarian tetap terjaga saat berpindah tab (`IndexedStack` P10).

---

## 4. Matriks Perlindungan Fitur Wajib Dosen (P8–P12)

| Modul | Persyaratan Akademik | Status pada Desain V2.1 |
| --- | --- | --- |
| **P8** | Dataset statis 12 kab/kota, pencarian `nama` case-insensitive (`setState`), navigasi Daftar → Detail, Material 3 seed teal | **Terjaga 100%** — seluruh fakta teks berasal dari `kab_kota_data.dart`, pencarian & kartu langsung menavigasi ke `DetailScreen` |
| **P9** | Login dummy (`admin@jelajahriau.id` / `riau123`), validasi form, loading 1 detik, registrasi simulasi | **Terjaga 100%** — Splash mengarah ke `LoginScreen`, tidak melompati autentikasi (desain Login/Registrasi V2.1 di Milestone 2) |
| **P10** | `HomeScreen` dengan M3 `NavigationBar` 3 tab (`Jelajah`, `Favorit`, `Profil`), `IndexedStack`, Profil & Edit Profil | **Terjaga 100%** — persis 3 tab tanpa tab tambahan atau badge baru |
| **P11** | Favorit SQLite (`FavoritProvider`), Wikipedia & Telepon `url_launcher` tanpa `CALL_PHONE` | **Terjaga 100%** — tombol hati tetap berada di AppBar `DetailScreen` (tidak dipindah ke kartu Home) |
| **P12** | Cuaca OpenWeather `CuacaCard` di `DetailScreen` di bawah kartu info, `env.json` | **Terjaga 100%** — tidak diubah pada Milestone 1 |
