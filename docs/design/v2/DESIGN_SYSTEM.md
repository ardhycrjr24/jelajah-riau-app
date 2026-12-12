# Design System V2 — Jelajah Riau (Premium Tourism Editorial)

Dokumen ini mendefinisikan sistem desain **V2** proyek **Jelajah Riau** yang dirancang secara terpisah dari V1 pada berkas master FigCraft editable [`design/v2/jelajah-riau.figcraft`](../../../design/v2/jelajah-riau.figcraft), dengan mempertahankan penuh seluruh kriteria fungsional P8–P12 dan identitas warna dasar Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)`.

- **Status:** Milestone 1 (Foundations, Components inti, Splash Screen, & Home Screen — menunggu review visual sebelum melanjutkan layar tersisa)
- **Master Editable V2:** [`design/v2/jelajah-riau.figcraft`](../../../design/v2/jelajah-riau.figcraft)
- **Papan Visual Foundations V2:** [`design/v2/exports/00-foundations-v2.png`](../../../design/v2/exports/00-foundations-v2.png)
- **Arsip V1 Utuh (tidak diubah):** [`design/final/jelajah-riau.figcraft`](../../../design/final/jelajah-riau.figcraft) & [`design/archive/v1/`](../../../design/archive/v1/)

---

## 1. Arah Kreatif: Premium Tourism Editorial

- **Metafora Visual:** *Jurnal Perjalanan Bumi Lancang Kuning* — nuansa majalah pariwisata Indonesia kelas editorial (fotografi destinasi asli menjadi fokus emosi, sementara permukaan UI tetap tenang, bersih, dan lapang).
- **Tiga Kata Nada:** *Archipelagic*, *Sunlit*, *Curated*.
- **Peningkatan Utama dari V1 ke V2:**
  1. **Tipografi Editorial Berkontras:** Memadukan serif editorial **`Playfair Display`** (judul layar, wordmark, tajuk hero, nama wilayah) dengan sans-serif humanis **`Lato`** (pencarian, label, metadata, navigasi) menggantikan pemakaian `Roboto` tunggal di V1.
  2. **Fotografi Destinasi Asli Riau:** Menggantikan avatar inisial polos (`P`, `B`, `S`) di Home V1 dengan fotografi arsitektur & pesisir Riau (Istana Siak Sri Indrapura, Masjid Raya An-Nur Pekanbaru, pesisir Pulau Rupat/Bengkalis).
  3. **Identitas Emblem *Lancang Kuning* Orisinal:** Ikon vektor geometris layar kembar *Lancang Kuning*, bintang kompas, dan ombak Selat Malaka yang berfungsi seragam pada Android 12 Native Splash maupun Flutter Animated Splash.
  4. **Aksen Emas Terkendali (`Lancang Gold`):** `#B68D40` / `#E4C47A` digunakan terbatas pada garis aksen halus, lambung perahu & bintang kompas di emblem, serta indikator progres tipis Splash — tetap menjaga **Teal (`#006A60`)** sebagai identitas merek utama tanpa gradien berlebihan.

---

## 2. Token Warna (`Color M3 Teal Editorial V2`)

Disimpan pada koleksi variabel FigCraft **`Color M3 Teal Editorial V2`** (`VariableCollectionId:1`, mode `Light` dan `Dark`), selaras dengan `ColorScheme.fromSeed(seedColor: Colors.teal)`:

| Token FigCraft | Peran UI / Flutter | Light Mode | Dark Mode | Catatan Kontras & Penggunaan |
| :--- | :--- | :---: | :---: | :--- |
| `color/primary` | `ColorScheme.primary` | `#006A60` | `#82D5C8` | Identitas merek utama, ikon pencarian, aksen aksi |
| `color/onPrimary` | `ColorScheme.onPrimary` | `#FFFFFF` | `#003731` | Teks/ikon di atas `primary` (kontras ≥ 6.4:1) |
| `color/primaryDeep` | Splash & Hero Anchor | `#004D45` | `#002B27` | Latar Android 12 Native Splash & nuansa scrim Riau |
| `color/primaryContainer` | `ColorScheme.primaryContainer` | `#9EF2E4` | `#005048` | Aksen lembut label di atas foto gelap (`KABUPATEN SIAK`) |
| `color/onPrimaryContainer` | `ColorScheme.onPrimaryContainer` | `#005048` | `#9EF2E4` | Teks badge `KOTA` & `12 Wilayah` |
| `color/secondary` | `ColorScheme.secondary` | `#4A635F` | `#B1CCC6` | Label badge `KABUPATEN`, ikon pendukung |
| `color/secondaryContainer` | `ColorScheme.secondaryContainer` | `#D4EDE7` | `#334B47` | Indikator pil aktif `NavigationBar` |
| `color/onSecondaryContainer` | `ColorScheme.onSecondaryContainer` | `#004E46` | `#D4EDE7` | Ikon & label tab aktif |
| `color/accentGold` | Aksen Warisan Melayu | `#B68D40` | `#E2C27B` | Lambung & bintang emblem, garis tipis Splash (penggunaan terbatas) |
| `color/accentGoldSoft` | Latar Aksen Emas Halus | `#F7EFE0` | `#433519` | Variasi sorotan editorial opsional |
| `color/surface` | `Scaffold` Background | `#F6FAF8` | `#0D1413` | Permukaan *porcelain-mint* lapang |
| `color/surfaceCard` | `Card` & Search Bar | `#FFFFFF` | `#131C1B` | Permukaan kartu destinasi & kolom pencarian |
| `color/surfaceSubtle` | Pill Chevron & Container Ringan | `#EDF4F1` | `#182220` | Latar bulat chevron & tag sekunder |
| `color/surfaceNav` | `NavigationBar` Background | `#F1F7F5` | `#141D1C` | Bilah navigasi bawah dengan garis atas `1 dp` |
| `color/onSurface` | Teks Utama | `#12201E` | `#E4ECE9` | Judul editorial & isi utama (kontras > 15:1 pada `#FFFFFF`) |
| `color/onSurfaceVariant` | Teks Sekunder | `#4E605D` | `#AEBEBA` | Subjudul, ibu kota, label tab nonaktif (kontras > 6.3:1) |
| `color/outline` | Border Fokus / Placeholder | `#70827E` | `#7F908C` | Teks petunjuk pencarian |
| `color/outlineVariant` | Hairline Kartu & Nav | `#D8E4E0` | `#2B3836` | Border halus `1 dp` pada kartu dan batas atas navigasi |
| `color/error` | Status Error & Favorit Aktif | `#BA1A1A` | `#FFB4AB` | Validasi form, status gagal, ikon hati favorit |

---

## 3. Skala Tipografi (`Playfair Display` + `Lato`)

Terdefinisi sebagai 10 *Text Styles* (`S:1`–`S:10`) pada file master V2 (keduanya terpasang lokal pada lingkungan desain; `0` missing fonts):

| Style FigCraft | Font Family | Ukuran / Line Height | Berat | Penggunaan |
| :--- | :--- | :---: | :---: | :--- |
| `Editorial/Display Splash` | `Playfair Display` | `36–38 / 42–44 sp` | Bold | Wordmark `"Jelajah Riau"` pada Flutter Animated Splash |
| `Editorial/Page Title` | `Playfair Display` | `28 / 33–34 sp` | Bold | Judul utama Home Screen `"Jelajah Riau"` |
| `Editorial/Hero Title` | `Playfair Display` | `22–23 / 26–29 sp` | Bold | Judul kartu sorotan `"Istana Siak Sri Indrapura"` |
| `Editorial/Section Title` | `Playfair Display` | `19 / 24 sp` | Bold | Tajuk bagian `"Jelajahi Wilayah"` |
| `Editorial/Card Title` | `Playfair Display` | `17 / 21–22 sp` | Bold | Nama kabupaten/kota pada kartu destinasi |
| `UI/Body Large` | `Lato` | `15 / 22 sp` | Regular | Teks pencarian, tagline Splash `"Temukan Pesona Bumi Lancang Kuning"` |
| `UI/Body Medium` | `Lato` | `13.5 / 19 sp` | Regular | Deskripsi singkat & isi informasi |
| `UI/Caption` | `Lato` | `12 / 16 sp` | Regular | Ringkasan kartu, koordinat, label tab nonaktif |
| `UI/Label Bold` | `Lato` | `12 / 16 sp` | Bold | Badge `"12 Wilayah"`, label `"Ibu Kota:"`, tab aktif |
| `UI/Micro Tracked` | `Lato` | `10.5–11 / 14 sp` | Bold | Eyebrow `"PROVINSI RIAU"`, `"KABUPATEN SIAK"`, tag `"KOTA"` |

> **Catatan Strategi Font untuk Implementasi Flutter Nanti (belum diimplementasikan):**
> - **Opsi A (Tanpa package tambahan):** Bundel berkas TTF lokal `PlayfairDisplay` & `Lato` (lisensi OFL) pada `assets/fonts/` dan deklarasikan di `pubspec.yaml` (0 package eksternal).
> - **Opsi B (Zero-asset fallback):** Gunakan `Roboto` bawaan Material 3 dengan hierarki ukuran & bobot identik apabila dosen melarang aset font kustom.

---

## 4. Spacing, Shape, Elevation, & Motion

- **Grid & Margin:** Kelipatan `4 dp` (`Space & Shape V2`, `VariableCollectionId:2`), gutter horizontal layar **`20 dp`** (lebih lapang dibanding `16 dp` di V1).
- **Hierarki Radius:** `radius/sm` (`10 dp` tag), `radius/md` (`13–14 dp` thumbnail foto), `radius/lg` (`18 dp` kartu destinasi), `radius/xl` (`22 dp` Hero Card & Crest), `radius/pill` (`26 dp` search bar), `radius/full` (`999 dp` tombol aksi bulat).
- **Elevasi Terkendali (3 Effect Styles):**
  - `Elevation/Editorial Card`: `offset (0, 4)`, `radius 14`, `#00373112` + hairline `#D8E4E0`.
  - `Elevation/Hero Card`: `offset (0, 10)`, `radius 24`, `#002B2724`.
  - `Elevation/Search Pill`: `offset (0, 3)`, `radius 10`, `#00373110`.
- **Prinsip Gerak (Restrained Motion):**
  - Total durasi Splash Flutter Animated **≤ 1.3 detik** (tanpa jeda buatan berlebih).
  - Tiga ketukan halus: (1) `0–350 ms` *scale-fade* emblem `0.92 → 1.00`, (2) `250–700 ms` garis ombak & kilau bintang kompas, (3) `600–1250 ms` *wordmark* & tagline naik `10 dp` lalu *crossfade* ke layar aplikasi.
  - Wajib menghormati preferensi aksesibilitas *reduced motion* (`MediaQuery.disableAnimationsOf(context)` pada implementasi Flutter nanti).

---

## 5. Audit & Shortlist Aset Motion IconsRoom (`https://motion.iconsroom.com/`)

### 5.1 Temuan Factual (Diverifikasi 2026-12-09)
Diperiksa langsung melalui halaman publik `https://motion.iconsroom.com/` dan repositori resmi GitHub `https://github.com/mdanassaif/Special-IconsRoom-` (tanpa pembelian, tanpa registrasi, tanpa mengunduh aset ke proyek):

| Aspek | Temuan Aktual Terverifikasi |
| :--- | :--- |
| **Produk & Pembuat** | **IconsRoom v2** (`motion.iconsroom.com`) oleh Mohd Anas — 88 ikon 3D open-source bergerak dengan suara sintetis Web Audio. |
| **Format Tersedia** | **Pure CSS-animated SVG (`Copy SVG`)** dan **komponen React/TSX mandiri (`Copy React` / `npx shadcn@latest add https://motion.iconsroom.com/r/<nama>.json`)** + Web Audio API. **Tidak menyediakan** ekspor Lottie JSON (`.json`/`.lottie`), Rive (`.riv`), maupun widget Flutter. |
| **Syarat Unduh & Biaya** | **Gratis & open-source**, tanpa login dan tanpa biaya langganan untuk ke-88 ikon pada `motion.iconsroom.com`. *(Catatan: platform induk `iconsroom.com` memiliki produk/plugin berbayar terpisah dengan lisensi sekali bayar — tidak digunakan maupun diaktifkan.)* |
| **Lisensi & Atribusi** | **MIT License** (`Copyright (c) 2026 Mohd Anas`, terverifikasi dari berkas `LICENSE` di GitHub & header komentar `// <icon> — IconsRoom v2 (MIT)`). Mengizinkan penggunaan akademik/komersial/modifikasi, dengan syarat **tetap menyertakan pemberitahuan hak cipta dan teks lisensi MIT** bila menyalin kode/asetnya. |
| **Kesesuaian untuk Flutter** | **Tidak *drop-in* untuk animasi Flutter.** Gerak ikon bergantung pada CSS `@keyframes` di dalam `<style>` SVG dan suara pada Web Audio API, yang **tidak dieksekusi** oleh `flutter_svg` maupun kanvas Flutter standar. Oleh karena itu, opsi terbaik untuk Jelajah Riau adalah: **(a) Rekomendasi utama:** gunakan sebagai **referensi koreografi gerak** lalu bangun animasi ringan dengan widget bawaan Flutter (`AnimationController`, `AnimatedScale`, `AnimatedSwitcher`, `CustomPainter` — **0 package tambahan**, patuh `BRIEF.md`); atau **(b) Opsi lanjutan:** ekstrak geometri statisnya untuk dianimasikan ulang di Rive/Lottie (memerlukan persetujuan dosen untuk menambah package `rive`/`lottie`). |

### 5.2 Shortlist Ikon Terverifikasi dari Katalog `motion.iconsroom.com`

| Kebutuhan Jelajah Riau | Nama Ikon Aktual di `motion.iconsroom.com` | Pack / Kategori | Rekomendasi Pemanfaatan di V2 |
| :--- | :--- | :--- | :--- |
| **Location / Discovery** | `compass`, `map-pin`, `earth`, `external-link` | `packs/places.js` (Travel), `icons.js` (Interface), `packs/arrows.js` | Referensi gerak jarum kompas tab **Jelajah**, pin ibu kota/koordinat, dan aksi Wikipedia |
| **Favorites** | `heart`, `star` | `icons.js` (Social) | Referensi *micro-bounce* ikon hati saat toggle favorit di `DetailScreen` dan tab **Favorit** |
| **Weather** | `sun`, `cloud-rain`, `droplet`, `moon` | `icons.js` (Weather) | Referensi gerak lembut kondisi cuaca & chip kelembapan pada `CuacaCard` (P12) |
| **Loading & Empty States** | `loader`, `refresh-cw`, `search`, `archive-box` | `icons.js` (Interface), `packs/arrows.js`, `packs/files.js` | Referensi indikator pemuatan halus, rotasi tombol **Coba lagi**, pencarian kosong, dan tab Favorit kosong |
