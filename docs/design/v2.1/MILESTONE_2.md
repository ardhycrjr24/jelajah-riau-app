# Jelajah Riau V2.1 — Dokumentasi Desain Milestone 2 (Home/Jelajah & Detail Kabupaten/Kota)

**Arah Kreatif:** Premium Tourism Editorial — Melayu Lancang Kuning
**Master FigCraft V2.1:** `design/v2.1/jelajah-riau.figcraft` (Halaman baru: `04 Home & Detail — Milestone 2`)
**Viewport Acuan Android:** `393 × 852 dp` (lebar konten `357 dp`, margin horizontal `18 dp`, grid 2 kolom `172 + 13 + 172 dp`)
**Direktori Ekspor PNG (2×):** `design/v2.1/exports/milestone-2/`

---

## 1. Pemetaan Lima Fitur Wajib Mata Kuliah (P8–P12)

Hasil pemeriksaan langsung terhadap `BRIEF.md`, `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart`, `lib/widgets/cuaca_card.dart`, `lib/data/kab_kota_data.dart`, dan `lib/data/kontak.dart`:

| Modul | Persyaratan Wajib Dosen | Representasi pada Desain Milestone 2 |
| --- | --- | --- |
| **P8** | Daftar statis 12 kab/kota (`daftarKabKota`), pencarian case-insensitive berdasarkan `nama` (`setState`), reset pencarian, empty state (`Tidak ditemukan`), navigasi Daftar → Detail, Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)` | Tercakup penuh pada layar `01` (seluruh 12 wilayah sesuai urutan `daftarKabKota`), `02` (skenario wajib `"kam"` → Kampar saja + tombol `×` & `Reset`), dan `03` (skenario wajib `"xyz"` → `"Tidak ditemukan"` + tombol `"Reset pencarian"`). |
| **P9** | Login dummy (`admin@jelajahriau.id` / `riau123`), validasi form, loading 1 detik, registrasi simulasi | Di luar cakupan layar Milestone 2; tidak diubah atau dilewati dalam arsitektur aplikasi. |
| **P10** | `HomeScreen` dengan Material 3 `NavigationBar` tepat 3 tab (**Jelajah**, **Favorit**, **Profil**) dan `IndexedStack` | Dipertahankan penuh pada seluruh layar Home (`01`, `02`, `03`) menggunakan komponen master `Nav / Bottom M3 V2.1` tanpa tab tambahan atau badge baru. |
| **P11** | Favorit SQLite (`FavoritProvider`, tombol hati di Detail), fitur native `url_launcher`: **Baca di Wikipedia** (`id.wikipedia.org/wiki/<namaLengkap>`) dan **Telepon** (`tel:081234567890` membuka dialer tanpa `CALL_PHONE`) | Tercakup penuh pada layar `04–07`: tombol aksi Favorit `44 × 44 dp` di pojok kanan atas (`Default` outline vs `Active` hati terisi Melayu Maroon `#7A263A` + SnackBar umpan balik), tombol filled **Baca di Wikipedia · Kabupaten Siak**, dan tombol outlined **Telepon · 081234567890 (Dialer Contoh)** beserta keterangan dialer-only. |
| **P12** | REST API OpenWeather (`CuacaCard` tepat di bawah kartu info Detail: suhu `°C`, deskripsi, kelembapan `%`, kecepatan angin `m/s`; state Loading, Error + `Coba lagi`, Success; API key lewat `env.json`) | Tercakup penuh pada layar `04` (Success dengan label jujur **`DATA CONTOH DESAIN`**), `05` (Weather Loading dengan spinner M3 & placeholder metrik), dan `06` (Weather Error dengan pesan ramah + tombol **`Coba lagi`**). |

---

## 2. Keputusan Desain Utama

### A. Layar Home / Jelajah (`01`, `02`, `03`)
1. **Ritme Editorial 12 Wilayah yang Tidak Monoton (`01 — Home / Jelajah — Default`, `393 × 1856 dp`):**
   - Di atas lipatan (*above the fold* `0–852 dp`): Masthead (`PROVINSI RIAU`, `Jelajah Riau`, pil dinamis `12 Wilayah`), Search Bar M3, Hero **Istana Siak Sri Indrapura** (`WARISAN SIAK`), 1 pemisah *Pucuk Rebung* minimal, tajuk `Jelajahi Wilayah`, kartu lebar **Pekanbaru**, serta pasangan **Dumai & Bengkalis**.
   - Sepanjang daftar gulir, ke-12 kabupaten/kota disusun mengikuti urutan resmi `daftarKabKota` dengan ritme bergantian **Lebar (foto kiri) → 2 Kolom → Lebar (foto kanan, latar `#FBF7EE`) → 2 Kolom** sehingga tiap destinasi bernapas lega tanpa tampilan tabel seragam yang membosankan.
   - Seluruh **12 foto destinasi autentik** berasal dari aset terverifikasi di `design/v2.1/assets/photos/` (`PHOTO_ASSET_CREDITS.md`) — nol gambar AI.
   - Seluruh nama wilayah, ibu kota, kategori (`Kota`/`Kabupaten`), dan deskripsi singkat mengacu 100% pada `lib/data/kab_kota_data.dart` (ditambah keterangan faktual subjek foto *Tesso Nilo* untuk Pelalawan).
2. **State Pencarian (`02 — Search Results` & `03 — Empty Search`, `393 × 852 dp`):**
   - Saat pencarian aktif, Hero Card dan *Pucuk Rebung Divider* disembunyikan sementara agar hasil pencarian langsung tampil di atas lipatan layar.
   - Bilah pencarian menampilkan bingkai fokus Material Teal `2 dp` (`#006A60`) dan tombol hapus `×` bulat untuk reset cepat.
   - Pil jumlah di masthead berubah dinamis (`1 Wilayah` tonal teal pada `02`; `0 Wilayah` netral hangat `#E6E0D3` pada `03`, konsisten dengan `daftar_screen.dart`).
   - **Loading state Home:** Tidak dibuat layar loading terpisah untuk daftar wilayah karena `daftarKabKota` di P8–P12 bersifat dataset statis lokal di memori (tidak melakukan panggilan jaringan); status pemuatan jaringan ditangani secara akurat pada kartu cuaca OpenWeather di layar Detail (`05`).

### B. Layar Detail Kabupaten Siak (`04`, `05`, `06`, `07` — `393 × 960 dp`)
1. **Urutan 8 Bagian sesuai Jobsheet P8–P12:**
   1. Foto destinasi utama `siak-istana-sri-indrapura.jpg` (`393 × 276 dp`) dengan scrim tipis atas/bawah demi keterbacaan status bar dan kredit fotografer (`Wagino 20100516 · CC BY-SA 3.0`).
   2. Tombol **Kembali** dan **Favorit** (`44 × 44 dp`, latar Gading solid `#FCFBF7F0`, tanpa glassmorphism/blur dekoratif).
   3. Kategori (`KABUPATEN` pill) + nama lengkap (`Kabupaten Siak`, `Playfair Display Bold 26 sp`).
   4. Kartu **Informasi Wilayah** (`Ibu Kota: Siak Sri Indrapura` & `Koordinat Wilayah: 0.8000, 102.0500`) dengan lencana ikon Material Teal terpusat.
   5. Kartu **Cuaca Saat Ini** tepat di bawah kartu info (3 state terpisah: `Success` berlabel eksplisit **`DATA CONTOH DESAIN`**, `Loading`, dan `Error` dengan tombol **`Coba lagi`**).
   6. Kartu **Tentang Wilayah** memuat teks resmi `kab_kota_data.dart` (*"Bekas pusat Kesultanan Siak, terkenal dengan Istana Siak."*).
   7. Pemisah **Pucuk Rebung** tunggal sebagai jeda menuju aksi eksternal.
   8. Tombol fungsional penuh lebar (`48 dp`): **Baca di Wikipedia · Kabupaten Siak** (Filled Material Teal `#006A60`) dan **Telepon · 081234567890 (Dialer Contoh)** (Outlined Material Teal).
2. **State Favorit Aktif (`07`):**
   - Tombol hati kanan atas berubah menjadi hati penuh **Melayu Maroon (`#7A263A`)** dengan tepi marun halus, disertai SnackBar konfirmasi Charcoal (`#172722`): `"Kabupaten Siak tersimpan di Favorit"` + aksi `"Batal"`.

---

## 3. Perubahan & Pengembangan Komponen Reusable (`02 Components V2.1`)

Seluruh komponen Milestone 1 tetap dipertahankan utuh (tidak diubah posisinya maupun diduplikasi); komponen yang sudah responsif (`Search / Editorial Bar V2.1` dan `Nav / Bottom M3 V2.1`) dipakai ulang langsung via instance dengan penyesuaian lebar `357 dp` / `393 dp`.

| Komponen | Status | Peran pada Milestone 2 |
| --- | --- | --- |
| `Brand / Lancang Kuning Crest` | Dipertahankan (V2.1 M1) | Tetap utuh di Page 2 untuk Splash & Foundations |
| `Motif / Pucuk Rebung Divider` | Dipakai ulang (V2.1 M1) | Jeda editorial tunggal pada Home (`01`) & Detail (`04–07`) |
| `Search / Editorial Bar V2.1` | Dipakai ulang (V2.1 M1) | Bilah pencarian idle pada Home Default (`01`, lebar `357 dp`) |
| `Nav / Bottom M3 V2.1` | Dipakai ulang (V2.1 M1) | Navigasi 3 tab M3 pada Home (`01`, `02`, `03`, lebar `393 dp`) |
| `Search / Editorial Bar Active` | Baru (M2) | State pencarian aktif fokus `#006A60` 2 dp + tombol reset `×` |
| `Label / Region — Kota` & `Kabupaten` | Baru (M2) | Pil kategori wilayah (`KOTA` Melayu Maroon, `KABUPATEN` Riau Forest) |
| `Header / Section Editorial` | Baru (M2) | Tajuk bagian `Jelajahi Wilayah` + counter `12 Kabupaten & Kota` |
| `Hero / Destination Editorial — Siak` | Baru (M2) | Hero destinasi Istana Siak `357 × 208 dp` reusable |
| `Card / Destination — Wide` & `Compact` | Baru (M2) | Templat kartu horizontal (`357 × 106 dp`) dan 2-kolom (`172 × 186 dp`) |
| `Action / Back Circle`, `Favorite — Default`, `Favorite — Active` | Baru (M2) | Tombol aksi melingkar `44 × 44 dp` di atas hero Detail (non-glassmorphism) |
| `Weather / Card — Success`, `Loading`, `Error` | Baru (M2) | Keluarga komponen `CuacaCard` 3 state P12 dengan badge `DATA CONTOH DESAIN` |

---

## 4. Daftar 7 Ekspor PNG 2× & Hasil Validasi Visual

Seluruh 7 layar diekspor pada skala **2×** ke `design/v2.1/exports/milestone-2/` dan telah diperiksa langsung melalui visual inspection:

| No | Berkas Ekspor | Ukuran Logis | Validasi Visual |
| --- | --- | --- | --- |
| 1 | `01-home-jelajah-default.png` | `393 × 1856 dp` | 12/12 foto asli cocok wilayah, nol teks terpotong, ritme non-monoton, M3 3 tab bersih |
| 2 | `02-home-jelajah-search-results.png` | `393 × 852 dp` | Query `"kam"` → 1 hasil Kampar (Candi Muara Takus), pil `1 Wilayah`, reset jelas |
| 3 | `03-home-jelajah-empty-search.png` | `393 × 852 dp` | Query `"xyz"` → pil `0 Wilayah`, empty state tenang + tombol `Reset pencarian` |
| 4 | `04-detail-siak-default.png` | `393 × 960 dp` | 8 bagian urut sesuai Jobsheet, ikon info terpusat, badge `DATA CONTOH DESAIN` jelas |
| 5 | `05-detail-siak-weather-loading.png` | `393 × 960 dp` | Spinner M3 teal + placeholder metrik sejajar, ritme vertikal seimbang |
| 6 | `06-detail-siak-weather-error.png` | `393 × 960 dp` | Panel galat lembut `#FDF5F4` + tombol `Coba lagi` kontras tinggi |
| 7 | `07-detail-siak-favorite-active.png` | `393 × 960 dp` | Hati terisi Melayu Maroon `#7A263A` + SnackBar Charcoal bersih tanpa teks bertabrakan |

### Audit Teknis & Preservasi
- `file.fontReport`: **0 missing fonts** (`Playfair Display` + `Lato`, hanya bobot `Regular` & `Bold`).
- **Kepatuhan Anti-AI-Slop:** Tidak ada glassmorphism dekoratif, tidak ada glow/partikel, tidak ada gambar AI, ornamen *pucuk rebung* maksimal 1 per layar, emas & marun dipakai selektif dengan kontras WCAG AA/AAA.
- **Preservasi:** V1 (`21/21`), V2 (`7/7`), halaman `01 Foundations V2.1`, `02 Components V2.1` (komponen lama), `03 Screens — V2.1 Milestone 1`, seluruh 4 ekspor Milestone 1, dan kode Flutter P8–P12 tetap utuh.
