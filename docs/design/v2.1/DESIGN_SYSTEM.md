# Jelajah Riau V2.1 — Sistem Desain (Melayu Lancang Kuning)

**Versi Dokumen:** V2.1 — Milestone 1 (Foundations, Splash Native, Splash Animated, Home Jelajah)
**Arah Kreatif:** Premium Tourism Editorial — Melayu Lancang Kuning
**Master FigCraft V2.1:** `design/v2.1/jelajah-riau.figcraft`
**Baseline yang Dipertahankan Utuh:**
- V1: `design/final/jelajah-riau.figcraft` (+ arsip `design/archive/v1/` dan `docs/design/archive/v1/`)
- V2: `design/v2/jelajah-riau.figcraft` (+ ekspor `design/v2/exports/` dan `docs/design/v2/`)

---

## 1. Filosofi Desain V2.1

Revisi V2.1 memperkuat identitas lokal **Melayu Riau (Bumi Lancang Kuning)** dengan pendekatan editorial pariwisata Indonesia modern — hangat, berwibawa, jernih, dan fungsional — tanpa jatuh ke estetika brosur acara adat ataupun dekorasi berlebihan.

Empat pilar utama V2.1:
1. **Material 3 Seed Teal Tetap Memimpin UI:** `ColorScheme.fromSeed(seedColor: Colors.teal)` (`#006A60`) tetap menjadi identitas sistem interaktif utama sesuai `BRIEF.md`.
2. **Palet Melayu Riau Berhierarki & Teruji WCAG AA:** Emas (`#C49A3A`) dan Marun (`#7A263A`) dipakai secara selektif dengan alasan visual jelas; kanvas hangat Gading (`#F5F0E5`) dan tinta Charcoal (`#172722`) menjaga keterbacaan AAA.
3. **Ornamen Budaya Minimal & Bermakna:** Emblem *Lancang Kuning* dirancang ulang dengan siluet autentik kapal layar Melayu Riau; motif geometris *pucuk rebung* (terinspirasi *Songket Siak*) dibatasi maksimal **1 garis pemisah halus per layar**.
4. **Fotografi Autentik Wajib:** Seluruh fotografi destinasi wajib berasal dari dokumentasi asli wilayah Riau berlisensi terbuka yang terverifikasi secara visual. Gambar hasil AI dilarang sebagai dokumentasi destinasi.

---

## 2. Palet Warna Melayu Lancang Kuning & Audit Kontras WCAG

Variabel FigCraft disimpan pada koleksi `Color Melayu Lancang Kuning V2.1` (mode `Light` dan `Dark`).

| Token | Nama | Hex (Light) | Hex (Dark) | Peran Utama | Rasio Kontras & Status WCAG |
| --- | --- | --- | --- | --- | --- |
| `brand/materialTeal` | **Material Teal** | `#006A60` | `#64D6C8` | Seed utama Material 3, ikon pencarian, aksi, teks aksen, nav aktif | `#FFFFFF` di atas `#006A60` = **6.4:1 (AA+)**; `#006A60` di atas `#FCFBF7` = **6.2:1 (AA+)** |
| `brand/riauForest` | **Riau Forest** | `#245447` | `#183B32` | Kanvas Splash Native, scrim foto Splash Animated, label Kabupaten, monogram wilayah | `#F5F0E5` di atas `#245447` = **7.3:1 (AAA)**; `#FFFFFF` di atas `#245447` = **8.3:1 (AAA)** |
| `brand/lancangGold` | **Lancang Gold** | `#C49A3A` | `#D9B258` | Aksen budaya: lambung emblem *Lancang Kuning*, motif *pucuk rebung*, indikator progres Splash | Di atas `#245447` = **3.5:1 (AA Grafis/Teks Besar)**; di atas `#F5F0E5` = **2.3:1 (DILARANG untuk teks kecil di latar terang)** |
| `brand/melayuMaroon` | **Melayu Maroon** | `#7A263A` | `#B24C63` | Aksen pendukung selektif: tag `WARISAN SIAK`, label `KOTA`, panji & garis lambung emblem | `#F5F0E5` di atas `#7A263A` = **8.4:1 (AAA)**; `#FFFFFF` di atas `#7A263A` = **9.5:1 (AAA)** |
| `surface/gading` | **Gading** | `#F5F0E5` | `#121C19` | Kanvas utama editorial, teks terang di atas Riau Forest & scrim gelap | `#172722` di atas `#F5F0E5` = **13.5:1 (AAA)** |
| `ink/charcoal` | **Charcoal** | `#172722` | `#F5F0E5` | Tinta judul editorial dan teks utama | `#172722` di atas `#FCFBF7` = **14.7:1 (AAA)** |

### Token Permukaan & Semantik Pendukung

| Token | Hex (Light) | Hex (Dark) | Kegunaan |
| --- | --- | --- | --- |
| `surface/card` | `#FCFBF7` | `#1B2924` | Permukaan kartu wilayah dan bilah pencarian hangat |
| `surface/navBar` | `#EFE9DC` | `#16221E` | Permukaan Material 3 `NavigationBar` bernuansa Gading |
| `surface/tealContainer` | `#D4E8E2` | `#1E433B` | Pil aktif tab `Jelajah` dan badge jumlah `12 Wilayah` (`#005048` di atas `#D4E8E2` = **7.2:1 AAA**) |
| `ink/secondary` | `#4A5D56` | `#B8C7C1` | Metadata, ibu kota, label tab nonaktif (`#4A5D56` di atas `#F5F0E5` = **5.9:1 AA**) |
| `ink/goldAccessible` | `#7D5B12` | `#E2BE68` | Ochre gelap aksesibel bila teks bernuansa emas diperlukan di atas Gading (**5.6:1 AA**) |
| `border/hairline` | `#DDD5C6` | `#2B3D37` | Garis tepi 1 dp kartu, pencarian, dan batas atas navigasi |
| `semantic/error` | `#BA1A1A` | `#FFB4AB` | Status validasi form & pesan galat Material 3 |

### Aturan Disiplin Penggunaan Emas & Marun
- **Lancang Gold (`#C49A3A`)** hanya muncul pada: (1) emblem `Brand / Lancang Kuning Crest`, (2) `Motif / Pucuk Rebung Divider`, dan (3) garis progres halus Splash Animated. Tidak digunakan pada bingkai kartu, latar tombol utama, atau teks kecil di atas Gading.
- **Melayu Maroon (`#7A263A`)** hanya muncul pada: (1) panji dan garis lambung emblem, (2) tag `WARISAN SIAK` pada Hero, dan (3) label tipografi kecil `KOTA` untuk membedakan status administratif Kota dari Kabupaten.

---

## 3. Tipografi (Playfair Display + Lato)

Semua style teks didefinisikan di master FigCraft (`file.fontReport`: `0 missing fonts`, hanya bobot `Regular` dan `Bold` pada `Lato`).

| Style FigCraft | Font Family | Weight | Size / Line Height | Tracking | Pemakaian |
| --- | --- | --- | --- | --- | --- |
| `Editorial/Display Splash` | Playfair Display | Bold | 36–38 / 42 sp | `-0.5 px` | Wordmark utama `Jelajah Riau` pada Splash Animated |
| `Editorial/Headline Large` | Playfair Display | Bold | 28 / 34 sp | `-0.4 px` | Judul halaman utama (`Jelajah Riau`) |
| `Editorial/Hero Title` | Playfair Display | Bold | 21 / 26 sp | `-0.2 px` | Judul destinasi unggulan (`Istana Siak Sri Indrapura`) |
| `Editorial/Section Title` | Playfair Display | Bold | 18 / 23 sp | `-0.1 px` | Tajuk bagian (`Jelajahi Wilayah`) |
| `Editorial/Card Title` | Playfair Display | Bold | 16–17 / 21 sp | `0 px` | Nama kabupaten/kota pada kartu |
| `UI/Editorial Tagline` | Lato | Regular | 15 / 22 sp | `+0.35 px` | Tagline `Temukan Pesona Bumi Lancang Kuning` |
| `UI/Body Regular` | Lato | Regular | 14 / 20 sp | `+0.1 px` | Input pencarian dan teks isi |
| `UI/Body Small` | Lato | Regular | 11.5–12 / 17 sp | `+0.15 px` | Ibu kota, deskripsi singkat, kredit lokasi |
| `UI/Label Bold` | Lato | Bold | 12 / 16 sp | `+0.2 px` | Label tab navigasi aktif, badge jumlah, catatan kunci |
| `UI/Overline Bold` | Lato | Bold | 9.5–10 / 13 sp | `+1.4–1.8 px` | Eyebrow `PROVINSI RIAU`, tag `WARISAN SIAK`, `KOTA`, `KABUPATEN` |

---

## 4. Identitas Visual Melayu Riau (Komponen Master)

Didefinisikan di halaman `02 Components V2.1` pada `design/v2.1/jelajah-riau.figcraft`:

1. **`Brand / Lancang Kuning Crest` (`112 × 112 dp`):**
   - Lambung sabit ramping emas (`#C49A3A`) dengan lengkung haluan bergaya *selembayung* di kiri dan buritan meninggi di kanan.
   - Pita marun kerajaan (`#7A263A`) di sisi atas lambung.
   - Dua layar tradisional *tanja* miring asimetris (*layar agung* `#F5F0E5` & *layar topang* `#E8DFCE`) lengkap dengan tiang dan palang kayu emas.
   - Panji bercabang dua khas Melayu berwarna marun di puncak tiang utama.
   - Dua goresan riak tenang Selat Malaka di bawah lunas. Tanpa glow, tanpa partikel, tanpa kotak latar berat.
2. **`Motif / Pucuk Rebung Divider` (`176 × 12 dp`):**
   - Lima belah ketupat bertingkat terinspirasi motif geometris *pucuk rebung* pada tenun *Songket Siak* (`#C49A3A`) dengan satu inti marun kecil di pusat, diapit dua garis sayap tipis.
   - **Batas penggunaan:** Maksimal satu pemisah per layar untuk memberi jeda editorial yang tenang.
3. **`Search / Editorial Bar V2.1` (`372 × 50 dp`):**
   - Pil `#FCFBF7`, radius `999`, garis tepi `#DDD5C6` 1 dp, ikon kaca pembesar Material Teal (`#006A60`), bayangan hangat halus (`Elevation/Search Soft`).
4. **`Nav / Bottom M3 V2.1` (`412 × 78 dp`):**
   - Tiga tab Material 3 (`Jelajah`, `Favorit`, `Profil`) di atas permukaan `#EFE9DC` dengan batas atas 1 dp `#DDD5C6`, pil aktif `#D4E8E2` dengan ikon `#005048`, tanpa badge atau tab tambahan.

---

## 5. Grid, Spasi, Bentuk, dan Elevasi

Koleksi variabel `Space & Shape V2.1`:
- **Viewport acuan Android:** `412 × 917 dp` dengan margin horizontal `20 dp` (`content width = 372 dp`).
- **Skala spasi:** `xs: 4`, `sm: 8`, `md: 12`, `base: 16`, `lg: 20`, `xl: 24`.
- **Skala radius:** `sm: 10` (tile monogram), `md: 16` (kartu wilayah), `lg: 20` (kartu hero), `pill: 999` (pencarian, tag, pil M3).
- **Elevasi hangat (tanpa neon/glow):**
  - `Elevation/Card Subtle`: `y: 4, radius: 14, spread: -2, #17272214`
  - `Elevation/Hero Editorial`: `y: 8, radius: 22, spread: -4, #17272222`
  - `Elevation/Search Soft`: `y: 2, radius: 10, spread: 0, #1727220F`

---

## 6. Anti-AI-Slop Quality Gate (Checklist Kepatuhan V2.1)

- [x] Tidak ada gradien warna-warni atau berlapis tanpa fungsi (scrim foto tunggal berbasis Riau Forest semata demi kontras teks).
- [x] Tidak ada ornamen emas di keempat sudut kartu atau layar.
- [x] Tidak ada efek glassmorphism/blur dekoratif pada tag atau kartu.
- [x] Tidak ada gambar AI sebagai representasi faktual destinasi Riau.
- [x] Tidak ada kartu yang kaku seragam — Home memakai ritme editorial (Hero Istana Siak + kartu lebar Pekanbaru + pasangan 2 kolom Bengkalis & Kampar + lanjutan daftar).
- [x] Tidak ada klaim sejarah atau informasi wilayah yang dikarang di luar fakta `kab_kota_data.dart` dan sumber foto terverifikasi.
