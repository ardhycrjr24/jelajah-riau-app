# Spesifikasi UI/UX V2 — Jelajah Riau (Milestone 1: Splash & Home)

Dokumen ini merinci spesifikasi desain **V2 Milestone 1** yang mencakup dua layar awal (**Splash Screen** dan **Home Screen**) pada berkas editable [`design/v2/jelajah-riau.figcraft`](../../../design/v2/jelajah-riau.figcraft). Layar tersisa (Login, Registrasi, Detail, Favorit, Profil, Edit Profil, serta variasi state) sengaja ditunda hingga Milestone 1 selesai ditinjau dan disetujui.

- **Kanvas Acuan:** Android Compact (`412 × 917 dp`)
- **Ekspor PNG 2× Milestone 1:**
  - [`00-foundations-v2.png`](../../../design/v2/exports/00-foundations-v2.png) — Papan Foundations & Koreografi Logo V2
  - [`01a-splash-native.png`](../../../design/v2/exports/01a-splash-native.png) — Splash Screen (Konsep Native Android 12+)
  - [`01b-splash-animated.png`](../../../design/v2/exports/01b-splash-animated.png) — Splash Screen (Konsep Flutter Animated)
  - [`02-home-jelajah-v2.png`](../../../design/v2/exports/02-home-jelajah-v2.png) — Home Screen / Jelajah V2

---

## 1. Layar A — Splash Screen (Dua Konsep Terpadu)

Splash Screen dirancang dalam dua tahap berkesinambungan agar proses *cold start* Android terasa instan namun tetap menghadirkan identitas editorial Riau yang berkesan tanpa jeda loading berlebih.

### 1.1 Konsep 1: Native Launch Splash (`01A — Splash (Native Launch)`)
- **Tujuan:** Memenuhi spesifikasi resmi **Android 12+ SplashScreen API** sehingga tidak ada layar putih kosong saat mesin Flutter memulai inisialisasi.
- **Latar:** Warna solid Riau Deep Teal (`#004D45`, token `color/primaryDeep`) — tanpa bitmap besar yang rawan terdistorsi lintas rasio layar.
- **Tengah (Safe Zone 240 dp):** Emblem vektor orisinal **`Brand / Lancang Crest`** (layar kembar *Lancang Kuning*, bintang kompas emas `#E4C47A`, ombak Selat Malaka `#9EF2E4`) berbingkai cincin aksen amat halus.
- **Zona Branding Bawah (`windowSplashScreenBrandingImage`):** Wordmark ringkas `Jelajah Riau` (`Playfair Display` Bold `19 sp`) + sublabel `PROVINSI RIAU` (`Lato` Bold `10.5 sp`).
- **Durasi:** Hanya selama inisialisasi mesin Android/Flutter (`~200–400 ms`), langsung disambung tanpa kedipan ke Flutter Animated Splash.

### 1.2 Konsep 2: Flutter Animated Splash (`01B — Splash (Flutter Animated)`)
- **Visual Lanskap Riau:** Fotografi pesisir Selat Malaka / Bengkalis saat fajar (`card-bengkalis-rupat.jpg`) menampilkan perahu kayu Melayu di perairan tenang dan siluet nyiur, dibalut *atmospheric deep-teal scrim* terkendali (`#00352FE8` → `#003B359E` → `#002E294A` → `#00221EEB`) agar seluruh teks putih mencapai kontras > 10:1 (WCAG AAA).
- **Hierarki Visual Tengah-Atas:**
  1. Emblem `Brand / Lancang Crest` (`76 × 76 dp`).
  2. Wordmark **`Jelajah Riau`** (`Playfair Display` Bold `38 sp`, `#FFFFFF`).
  3. Garis pemisah tipis Lancang Gold (`44 × 2 dp`, `#E4C47A`).
  4. Tagline wajib: **`Temukan Pesona Bumi Lancang Kuning`** (`Lato` Regular `15 sp`, `#E8F6F3`).
- **Jangkar Bawah Terkendali:** Keterangan `12 KABUPATEN & KOTA · PROVINSI RIAU` dan bilah progres halus `68 × 3 dp` (tanpa spinner raksasa dan tanpa dekorasi berlebih).
- **Koreografi & Batas Durasi:** Total durasi **≤ 1.3 detik** (`0–350 ms` crest scale-fade → `250–700 ms` wave reveal & compass glint → `600–1250 ms` wordmark/tagline rise-fade → *crossfade* 250 ms ke `LoginScreen`). Menghormati preferensi *reduced motion*.

---

## 2. Layar B — Home Screen (`02 — Home / Jelajah V2`)

Home Screen merupakan peningkatan editorial dari `DaftarScreen` di dalam tab **Jelajah** pada `HomeScreen`, dengan tetap menjaga 100% perilaku P8–P12.

### 2.1 Struktur Tata Letak Vertikal (`412 × 917 dp`)
1. **Header Editorial (`paddingH: 20 dp`):**
   - Kiri: eyebrow `PROVINSI RIAU` (`#006A60`) + judul serif **`Jelajah Riau`** (`Playfair Display` Bold `28 sp`, `#12201E`).
   - Kanan: pil tonal **`12 Wilayah`** (`#DFF2EE` / `#004E46`) yang tetap memperbarui angka secara dinamis saat pencarian aktif (kompatibel penuh dengan `widget_test.dart` P8).
2. **Bilah Pencarian Editorial (`Search / Editorial Bar`, `52 dp`, radius `26 dp`):**
   - Permukaan putih bersih `#FFFFFF`, border `1 dp` `#D5E3DF`, ikon kaca pembesar teal `#006A60`, placeholder `"Cari kabupaten atau kota..."`.
   - Mempertahankan perilaku wajib P8: penyaringan real-time `case-insensitive` hanya pada field `nama` (`"kam"` → Kampar saja; `"xyz"` → empty state `"Tidak ditemukan"` + tombol reset).
3. **Kartu Sorotan Destinasi / Hero Section (`Hero Destinasi Card`, `372 × 212 dp`, radius `22 dp`):**
   - Fotografi arsitektur penuh **Istana Siak Sri Indrapura** (`hero-istana-siak.jpg`) dengan scrim bawah lembut.
   - Atas: tag frosted `Sorotan Riau` + lencana koordinat `0.80° N · 102.05° E` (menghubungkan langsung ke fitur koordinat P8 & cuaca P12).
   - Bawah: label `KABUPATEN SIAK`, judul serif **`Istana Siak Sri Indrapura`**, subjudul `Siak Sri Indrapura · Warisan Kesultanan Melayu`, serta tombol aksi bulat putih berikon panah yang menavigasi langsung ke `DetailScreen(Siak)` (tanpa menambah fitur wajib baru).
   - **Perilaku saat pencarian aktif:** Hero section disembunyikan sementara ketika kata kunci pencarian tidak kosong agar pengguna langsung melihat hasil pencarian (memastikan `"kam"` hanya menampilkan 1 kartu `Kampar`).
4. **Bagian Penemuan Wilayah (`Jelajahi Wilayah` · `12 Kabupaten & Kota`):**
   - Menampilkan daftar seluruh 12 wilayah dari `daftarKabKota` menggunakan komponen **`Card / Editorial Destinasi`** (radius `18 dp`, border `1 dp` `#DCE8E4`, bayangan amat halus):
     - Kiri: foto destinasi `96 × 84 dp` (radius `13 dp`).
     - Tengah: lencana `KOTA` / `KABUPATEN`, nama wilayah (`Playfair Display` Bold `17 sp`), `Ibu Kota: <ibukota>`, serta ringkasan 1 baris dari `kab_kota_data.dart`.
     - Kanan: lencana chevron bulat `30 × 30 dp` (`#F0F7F5`).
   - **Kepatuhan batasan:** Tidak menambahkan ikon hati pada kartu dan tidak menambah filter/fitur opsional di luar P8–P12.
5. **Navigasi Bawah (`Nav / Bottom M3 V2`, `78 dp`):**
   - Material 3 `NavigationBar` dengan 3 tab identik P10: **Jelajah** (aktif, pil `#D4EDE7`), **Favorit**, dan **Profil** (tanpa badge angka favorit).

---

## 3. Matriks Perlindungan Cakupan P8–P12

| Modul | Kriteria Wajib Dosen | Status di Desain V2 |
| :---: | :--- | :--- |
| **P8** | Daftar 12 kab/kota dari `daftarKabKota`, pencarian case-insensitive pada `nama`, navigasi ke `DetailScreen`, Material 3 seed teal | **Terjaga 100%** — Hero disembunyikan saat mencari, `12 Wilayah` dinamis tetap ada, setiap kartu membuka `DetailScreen` |
| **P9** | Alur Login dummy & Registrasi dengan validasi + loading + SnackBar | **Terjaga 100%** — Splash mengarah ke `LoginScreen` (redesign Login/Registrasi di Milestone 2) |
| **P10** | `HomeScreen` 3 tab (`Jelajah`, `Favorit`, `Profil`) dengan `NavigationBar` M3 + `IndexedStack`, Profil & Edit Nama | **Terjaga 100%** — 3 tab identik, tanpa menu tambahan |
| **P11** | Favorit SQLite + `FavoritProvider`, tombol hati di AppBar Detail, Wikipedia & Telepon | **Terjaga 100%** — Tidak ada ikon hati di kartu Home dan tidak ada badge tab |
| **P12** | `CuacaCard` OpenWeather di `DetailScreen` dengan loading, error + `Coba lagi`, sukses | **Terjaga 100%** — Koordinat wilayah bahkan ditonjolkan secara editorial pada Hero |

---

## 4. Keputusan Terbuka untuk Review Pengguna Sebelum Milestone 2

1. **Strategi Tipografi Saat Implementasi Flutter Nanti:** Apakah Anda menyetujui membundel berkas font lokal `Playfair Display` + `Lato` (lisensi OFL, tanpa package eksternal) atau memilih tetap menggunakan `Roboto` bawaan Android?
2. **Aset Foto untuk 12 Wilayah Riau:** Saat ini 3 foto destinasi editorial sudah tersedia (`hero-istana-siak.jpg`, `card-pekanbaru-annur.jpg`, `card-bengkalis-rupat.jpg`). Untuk 9 wilayah lainnya pada implementasi nanti, apakah kita akan melengkapi koleksi foto aset lokal (12 foto terkurasi) atau mengelompokkan foto berdasarkan lanskap Riau (kota/budaya/pesisir/hutan)?
3. **Arah Gerak Ikon (Motion IconsRoom):** Karena `motion.iconsroom.com` berformat CSS-animated SVG + React (bukan Lottie/Rive drop-in untuk Flutter), apakah Anda menyetujui pendekatan *native Flutter animations* (tanpa package tambahan, menggunakan `motion.iconsroom.com` semata sebagai referensi koreografi)?
4. **Konfirmasi Visual Milestone 1:** Setelah meninjau `01a-splash-native.png`, `01b-splash-animated.png`, dan `02-home-jelajah-v2.png`, apakah arah visual V2 disetujui untuk dilanjutkan ke Milestone 2 (Login, Registrasi, Detail, Favorit, Profil, Edit Profil)?
