# Jelajah Riau — Design System: Natural Riau (Stage 1)

**Arah Visual:** Premium Tourism Editorial · Natural Riau · Balanced Density
**Baseline Viewport:** Android `393 × 852 dp` (ekspor raster `2×` = `786 × 1704 px`)
**Master FigCraft:** `design/v3-natural-riau/jelajah-riau-natural-riau.figcraft`
**Status:** **Stage 1 Complete — Menunggu Review & Persetujuan Sebelum Stage 2** *(belum ada perubahan kode Flutter)*

---

## 1. Design Direction & Selective Material 3 Expressive Principles

- **Identitas & Metafora:** *Atlas Lapangan & Jurnal Geografis Riau* — menggabungkan karakter majalah wisata editorial Indonesia modern dengan kejelasan navigasi produk mobile Material 3.
- **Prinsip Material 3 Expressive yang Diterapkan:**
  1. **Task before treatment:** Penemuan 12 wilayah Riau, pencarian cepat, baca detail/cuaca, dan simpan favorit selalu menjadi prioritas pertama di atas ornamen.
  2. **Semantics before spectacle:** Warna Forest Green untuk aksi utama/merek, Sand Tint untuk permukaan navigasi/input, Terracotta secara terbatas untuk sorotan/favorit aktif, Earthy Red khusus status gagal.
  3. **Expression with a reason:** Tipografi editorial *Playfair Display* membedakan nama wilayah dari metadata UI *Lato*; ritme kartu lebar & dua kolom memecah katalog monoton tanpa kartu bersarang (*nested cards*).
  4. **Complete behavior:** Seluruh state wajib (default, focused, filled, loading, empty `"Tidak ditemukan"`, error + retry, selected/unselected, disabled, branded toast) dirancang eksplisit.
  5. **Accessible by default:** Seluruh pasangan warna terverifikasi `≥ 4.5:1` (body) & `≥ 3:1` (UI); target sentuh minimum `48 × 48 dp`; teks panjang (`Kabupaten Kepulauan Meranti`) terbungkus rapi.
  6. **Platform truth (Flutter):** 100% dapat diimplementasikan memakai widget native Flutter Material 3 (`ListView.builder`, `SingleChildScrollView`, `NavigationBar`, `FutureBuilder`, `ScaffoldMessenger` + `SnackBar`) tanpa menambah package eksternal.

---

## 2. Semantic Color System — Natural Riau

Seluruh token tersedia pada koleksi variabel FigCraft `Color` (mode `Natural Riau Light`) dan telah lolos `design.audit` dengan **0 temuan kontras** (`high: 0`).

| Token FigCraft | Peran Semantik | Hex | Pasangan Teks / Permukaan | Rasio Kontras | Penggunaan Utama |
| --- | --- | :---: | --- | :---: | --- |
| `color/primary` | Primary · Forest Green | `#244B3C` | `#FBF9F4` (`onPrimary`) | `9.6:1` AAA | CTA utama (`Baca di Wikipedia`), border fokus search, ikon aktif |
| `color/onPrimary` | On-Primary | `#FBF9F4` | di atas `#244B3C` | `9.6:1` AAA | Teks & ikon tombol utama, teks hero di atas scrim, branded toast |
| `color/primaryContainer` | Primary Container | `#D5E3DB` | `#173327` (`onPrimaryContainer`) | `10.2:1` AAA | Pill tab aktif `NavigationBar`, chip jumlah wilayah, kotak ikon info/cuaca |
| `color/onPrimaryContainer` | On-Primary Container | `#173327` | di atas `#D5E3DB` | `10.2:1` AAA | Teks & ikon pada kontainer sage |
| `color/accent` | Restrained Accent · Terracotta | `#B8795B` | grafis / ikon aktif | — | Ikon hati favorit terpilih, titik identitas, ornamen pemisah minimal |
| `color/accentText` | Accessible Terracotta Ink | `#8F5338` | di atas `#F5F1E8` / `#FCF9F2` | `5.45:1`–`5.75:1` AA | Label kategori `KOTA` / sorotan teks hangat |
| `color/accentContainer` | Accent Container | `#F3E2D8` | `#8F5338` / `#B8795B` | `5.1:1` AA | Kontainer halus status favorit terpilih |
| `color/background` | Background · Warm Ivory | `#F5F1E8` | Level 0 | — | Kanvas utama seluruh layar |
| `color/surface` | Surface · Soft Paper | `#FCF9F2` | Level 1 | — | Kartu destinasi, panel info, panel cuaca, tombol sekunder |
| `color/surfaceVariant` | Surface Variant · Sand Tint | `#EAE1D0` | Level 2 (turunan `#D7C5A3`) | — | Search default, `NavigationBar`, pil metrik cuaca, catatan pencarian |
| `color/sand` | Sand Reference | `#D7C5A3` | Elemen grafis halus | — | Garis pembatas editorial & aksen hangat |
| `color/textMain` | Main Text · Deep Charcoal | `#1C2420` | di atas `#F5F1E8` / `#FCF9F2` | `13.7:1`–`14.5:1` AAA | Judul, nama wilayah, nilai utama |
| `color/textSecondary` | Secondary Text · Green-Gray | `#4F5E56` | di atas `#F5F1E8` / `#EAE1D0` | `5.1:1`–`6.3:1` AA+ | Deskripsi pendukung, label metadata, placeholder search |
| `color/outline` | Interactive Outline | `#CBBFA9` | Batas input/kartu | — | Border standar input & elemen sekunder |
| `color/outlineVariant` | Structural Hairline | `#DFD6C5` | `1 px` divider | — | Pemisah baris info, tepi kartu Level 1, garis atas `NavigationBar` |
| `color/error` | Error · Earthy Crimson | `#A9382B` | di atas `#F5F1E8` / `#FCF6F4` | `5.6:1` AA | Status gagal cuaca & pesan kesalahan form |
| `color/errorContainer` | Error Container | `#F8E3DF` | `#7A241B` (`onErrorContainer`) | `8.3:1` AAA | Kotak ikon error & wash lembut `#FCF6F4` |
| `color/success` | Success · Botanical Emerald | `#2B6A4E` | `#FBF9F4` | `5.8:1` AA | Konfirmasi sukses & indikator positif |
| `color/successContainer` | Success Container | `#D9ECE2` | `#184732` | `8.9:1` AAA | Latar konfirmasi lembut |

> **Catatan Kepatuhan Akademik (`BRIEF.md`):** Proyek Flutter tetap mempertahankan `useMaterial3: true` berbasis `ColorScheme.fromSeed(seedColor: Colors.teal)` yang diturunkan secara selektif dengan `.copyWith(...)` apabila Stage 2 & implementasi disetujui nanti — tidak mengubah arsitektur tema atau dependensi.

---

## 3. Typography System (`Playfair Display` + `Lato`)

Terverifikasi melalui `file.fontReport` FigCraft: **0 missing fonts** (`Playfair Display` dan `Lato` tersedia penuh).

| Style FigCraft | Font Family & Weight | Size / Line Height | Letter Spacing | Peran |
| --- | --- | :---: | :---: | --- |
| `Type/Hero Headline` | Playfair Display Bold (`700`) | `30 / 36 px` (`120%`) | `-0.5 px` | Judul hero & headline utama editorial |
| `Type/Screen Title` | Playfair Display Bold (`700`) | `26–28 / 32–34 px` | `-0.3 px` | Judul layar (`Jelajah Riau`, `Kabupaten Siak`) |
| `Type/Section Heading` | Playfair Display SemiBold (`600`) | `18–20 / 24–26 px` | `-0.2 px` | Tajuk bagian (`Jelajahi Wilayah`, `Tentang Wilayah`) |
| `Type/Destination Title` | Playfair Display SemiBold (`600`) | `16–18 / 20–23 px` | `0 px` | Nama kabupaten/kota pada kartu |
| `Type/Body Text` | Lato Regular (`400`) | `14.5–15 / 22–23 px` | `0 px` | Paragraf deskripsi destinasi (`Tentang Wilayah`) |
| `Type/Supporting Description` | Lato Regular (`400`) | `12.5–13.5 / 18–20 px` | `0 px` | Subjudul lokasi, atribusi foto baris ke-2, info pencarian |
| `Type/Metadata` | Lato Bold (`700`) | `11–11.5 / 15 px` | `+0.6 px` | Label `KABUPATEN` / `KOTA`, `PROVINSI RIAU`, header cuaca |
| `Type/Button Label` | Lato Bold (`700`) | `14–14.5 / 18 px` | `+0.2 px` | Label CTA utama/sekunder & aksi reset/coba lagi |

---

## 4. Spacing, Shape, Elevation & Iconography

- **Spacing Scale (`4 pt` grid):** `4` (`space/1`), `8` (`space/2`), `12` (`space/3`, gutter grid kartu), `16` (`space/4`, padding kartu standar), `20` (`space/5`, margin horizontal layar Android), `24` (`space/6`, ritme antar-bagian), `32` (`space/8`).
- **Shape Hierarchy (`Radius` collection):**
  - `8 dp` (`radius/xs`): pil metrik cuaca (`Kelembapan`, `Angin`)
  - `12 dp` (`radius/sm`): kotak ikon info, blok catatan pencarian, input form
  - `16 dp` (`radius/md`): kartu wilayah, panel informasi, panel cuaca, panel tentang
  - `22 dp` (`radius/lg`): kartu Featured Hero (`Istana Siak Sri Indrapura`)
  - `999 dp` (`radius/pill`): kolom pencarian, tombol CTA utama/sekunder, pill tab aktif `NavigationBar`, tombol Back/Favorit melayang (`48 × 48 dp`), branded toast (`24 dp` / capsule)
- **Elevation & Surface Rules:**
  - **Level 0 (`#F5F1E8`):** latar layar utama.
  - **Level 1 (`#FCF9F2`):** kartu konten + border hairline `1 px #DFD6C5` + bayangan halus `0 2 8 rgba(28,36,32,0.05)`.
  - **Level 2 (`#EAE1D0`):** permukaan tenang untuk search bar default, `NavigationBar`, dan pil metrik tanpa bayangan berat.
  - **Level 3 (Floating):** tombol Back/Favorit di atas foto hero & branded toast (`0 6 16 rgba(28,36,32,0.16)`).
- **Iconography Direction:** Material Symbols Rounded (terpetakan langsung ke `Icons.*` bawaan Flutter), kotak optik `20–24 dp`, *outlined* untuk non-aktif dan *filled* untuk aktif, selalu didampingi label teks atau semantic tooltip.
