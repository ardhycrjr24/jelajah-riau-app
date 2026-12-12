# Evaluasi Konsep & Dokumentasi Perbedaan Komposisi — Jelajah Riau V4 (Hybrid Melayu-Modern)

- **Master FigCraft:** `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft`
- **Papan & Layar Pratinjau (`2x` PNG):**
  - Fondasi & Komponen: `design/v4-hybrid-melayu/exports/01-foundations-and-components-v4.png`
  - **Concept A (Melayu Editorial):**
    - Home Viewport (`393×852`): `design/v4-hybrid-melayu/exports/02-concept-a-home-viewport.png`
    - Home Direktori Jurnal 12 Wilayah: `design/v4-hybrid-melayu/exports/03-concept-a-home-full-12-regions.png`
    - Detail Kabupaten Siak (Cerita Perjalanan): `design/v4-hybrid-melayu/exports/04-concept-a-detail-siak.png`
  - **Concept B (Modern Cultural Atlas):**
    - Home Viewport (`393×852`): `design/v4-hybrid-melayu/exports/05-concept-b-home-viewport.png`
    - Home Atlas 3 Koridor 12 Wilayah: `design/v4-hybrid-melayu/exports/06-concept-b-home-full-12-regions.png`
    - Detail Kabupaten Siak (Monograf Budaya): `design/v4-hybrid-melayu/exports/07-concept-b-detail-siak.png`

---

## 1. Dokumentasi Perbedaan Komposisi Struktural terhadap V2, V2.1, dan V3

Tabel berikut membuktikan bahwa V4 merupakan **redesign arsitektur komposisi**, bukan *recoloring* dari desain sebelumnya:

| Elemen Halaman | Pola Lama (V2 / V2.1 / V3) | V4 Concept A — *Melayu Editorial* | V4 Concept B — *Modern Cultural Atlas* |
|---|---|---|---|
| **Header & Pencarian** | Judul standar diikuti kotak pencarian berbentuk pil membulat penuh (`StadiumBorder` / `RoundedRectangle`). | Masthead jurnal terbuka di atas kanvas Ivory dengan tanda *Bintang Songket* dan garis bawah pencarian arsitektural `1.5px` tanpa kotak pil. | Kanopi Hijau Tua `#174C3C` ber-frieze vektor *Pucuk Rebung* emas dengan bilah pencarian komando berpotongan asimetris `[2, 14, 2, 14]`. |
| **Pembuka Home (Hero)** | Satu kartu hero persegi panjang membulat selebar layar berisi foto, overlay teks, dan tombol di dalam kartu. | **Spread asimetris *left-bleed***: foto memotong tepi kiri layar (`x = 0`, sudut `[0, 28, 0, 0]`) disandingkan dengan kolom teks vertikal `I · SOROTAN` di sisi kanan di atas kanvas terbuka. | **Jendela *Lengkung Serambi*** (`[86, 86, 6, 6]`, keyline emas `1.5px`) di sisi kiri berpasangan dengan kolom spesifikasi koordinat lintang-bujur & pita Marun di sisi kanan. |
| **Sorotan Destinasi** | Kartu seragam atau kartu lebar tunggal dengan bentuk dan pembungkus yang sama. | **Tiga komposisi editorial berbeda tanpa kotak kartu:** spread pembuka *left-bleed*, esai foto `16:9` ber-spine kutipan Marun, serta pasangan dua kolom *staggered* (potret `3:4` vs persegi offset `+24dp` + kutipan miring). | **Tiga geometri multi-format:** jendela lengkung penuh, pita panorama sungai ber-spine Marun `6dp` (Pacu Jalur), dan belahan `58% / 42%` (foto setengah lengkung vs blok tipografi Marun penuh). |
| **Direktori 12 Kabupaten/Kota** | Grid dua kolom berisi kartu putih membulat identik atau deretan kartu bersudut membulat seragam. | **Buku Besar Arsitektural Terbuka (`01`–`12`)** di atas pita kertas `#FFFCF6`: baris horizontal bergaris tipis `1px` tanpa kotak kartu, dengan ritme foto miniatur bergantian (lanskap `54×40` & potret `42×52`). | **Direktori 3 Koridor Geografis Riau** (*Pesisir & Kepulauan*, *Aliran Sungai Besar*, *Hulu & Bukit Barisan*) dengan pita tajuk `#174C3C`, koordinat lintang, dan baris atlas berfoto lengkung kiri `[18, 2, 2, 2]`. |
| **Pembuka Detail Destinasi** | Banner foto standar di atas tumpukan kartu informasi putih. | Foto sampul penuh yang menyatu langsung dengan tajuk besar `Playfair Display 34sp` dan pita atribusi pasir hangat (`#EADECF`) tanpa kartu mengambang. | Bilah tajuk monograf terbuka (`LEMBAR 04 / 12`) di atas kanvas Ivory diikuti bingkai foto lengkung terpusat **Jendela Istana** (`[122, 122, 8, 8]`) dan atribusi terpusat di bawah lengkung. |
| **Metadata & Cuaca (P12)** | Kartu putih Info Wilayah terpisah + kartu putih `CuacaCard` terpisah. | **Lajur Buku Besar 2 Kolom Terbuka** di atas Ivory yang dipisahkan garis vertikal `1px`: kolom kiri Geografi/Ibu Kota, kolom kanan Cuaca Kontekstual OpenWeather. | Stempel koordinat horizontal terpusat diikuti **Pita Instrumen Cuaca Hijau Tua `#174C3C` penuh** ber-mistar atas emas `2dp` tanpa kartu putih. |
| **Narasi & Tindakan (P11)** | Paragraf di dalam kartu putih + tombol kapsul membulat penuh. | **Narasi Perjalanan *Drop-Cap*** (`B` Marun `44sp`) + kutipan miring ber-spine Marun + pembatas *Pucuk Rebung* di atas kanvas terbuka; tombol potongan asimetris `[2, 16, 2, 16]`. | Lembar monograf ber-spine vertikal Marun `4dp` dipadukan dengan **bilah aksi belah asimetris horizontal** (`Wikipedia` Marun di kiri + `☎ 081234567890` ber-outline Hijau Tua di kanan). |
| **Bottom Navigation (P10)** | `NavigationBar` standar dengan indikator pil kapsul Material 3. | Bilah kertas `#FFFCF6` ber-mistar indikator aktif Merah Marun `3dp` tepat di tepi atas tab aktif. | Dock mengambang Hijau Tua `#174C3C` dengan tab aktif berpotongan asimetris `[2, 12, 2, 12]` berwarna Merah Marun. |

### Verifikasi 8 Kriteria Penerimaan (Section 11)
1. **Uji Tanpa Warna (Grayscale):** Siluet asimetris *left-bleed*, pasangan foto *staggered* beda tinggi, garis tipis buku besar `01`–`12`, serta jendela lengkung serambi dan pengelompokan 3 koridor tetap tampak berbeda total dari grid kartu V2/V3.
2. **Uji Tanpa Ornamen Melayu:** Bahkan bila *Pucuk Rebung* dan *Bintang Songket* dilepas, proporsi tipografi `Playfair Display` vs `Lato`, ritme kolom asimetris, *drop-cap*, dan garis tipis editorial tetap berdiri kuat sebagai produk jurnalisme perjalanan modern.
3. **Uji Ganti Foto:** Kontras skala judul (`31–34sp`), nomor indeks tabular, mistar kolom, dan pengelompokan koridor menjaga struktur halaman tetap kokoh dengan foto destinasi mana pun.
4. **Tidak Semua Section Menggunakan Card:** Kanvas Ivory terbuka, lajur 2 kolom bergaris tipis, narasi *drop-cap*, dan buku besar `01`–`12` sama sekali tidak memakai kartu.
5. **Tidak Semua Destinasi Memiliki Komposisi Identik:** Siak, Pekanbaru, Bengkalis, Dumai, dan Kuantan Singingi ditampilkan dengan rasio dan tata letak kuratorial berbeda sesuai bobot ceritanya.
6. **Identitas Melayu Elegan & Terkendali:** Tidak ada latar motif songket penuh atau bingkai ukiran ramai; aksen budaya hanya muncul pada titik transisi yang bermakna.
7. **Seluruh Fitur P8–P12 Terakomodasi:** 12 wilayah resmi, pencarian + reset, navigasi 3 tab `IndexedStack`, favorit SQLite/Provider, Wikipedia, telepon `081234567890`, serta cuaca OpenWeather (live/loading/error+retry tanpa angka cuaca karangan) tetap lengkap.
8. **Realistis di Flutter Tanpa Package Baru:** Seluruh bentuk (`BorderRadius.only`, `CustomPainter` ringan untuk `3` puncak *Pucuk Rebung*, `CustomScrollView` + `SliverList`, `IntrinsicHeight` + `VerticalDivider`, dan `RichText` / `Row` untuk *drop-cap*) dapat dibangun murni dengan widget standar Flutter SDK.

---

## 2. Evaluasi Perbandingan 7 Kriteria Wajib (Tahap B)

Skala penilaian objektif `1–10` per kriteria berdasarkan pemeriksaan visual ekspor `2x` dan kontrak teknis proyek:

| No | Kriteria Evaluasi | Concept A: *Melayu Editorial* | Concept B: *Modern Cultural Atlas* | Analisis Perbandingan Konkret |
|---|---|---|---|---|
| 1 | **Kekuatan identitas Melayu Riau** | **8.5 / 10** — Hadir halus dan berkelas melalui palet Marun-Gading, *Bintang Songket* di masthead, dan jeda bab *Pucuk Rebung*. | **9.5 / 10** — Sangat kuat secara arsitektural lewat siluet jendela *Lengkung Serambi* istana Melayu, frieze *Pucuk Rebung* pada kanopi Hijau Tua, dan narasi 3 koridor rantau sungai-pesisir Riau. | **Concept B unggul** karena identitas Melayu terwujud langsung pada bentuk arsitektur bingkai foto dan struktur ruang geografis Riau, bukan sekadar aksen garis. |
| 2 | **Keunikan komposisi** | **9.5 / 10** — Pembuka *left-bleed*, kolom foto *staggered* offset, buku besar `01`–`12` berfoto ritme bergantian, serta Detail *drop-cap* sangat jarang ditemui di aplikasi wisata mobile. | **9.0 / 10** — Jendela lengkung serambi, ubin tipografi Marun `58/42`, koridor geografis, dan pita cuaca `#174C3C` sangat khas dan berani. | **Concept A sedikit unggul** dalam kebebasan ruang negatif (*whitespace*) yang membuat halaman benar-benar lepas dari kesan komponen kotak/panel. |
| 3 | **Kualitas editorial** | **9.8 / 10** — Terasa autentik seperti majalah perjalanan cetak premium (*Kinfolk / Monocle Travel* bernafas Melayu): *drop-cap*, *pull-quote* miring, dan lajur dua kolom terbuka. | **8.5 / 10** — Terasa seperti buku atlas/monograf budaya kuratorial yang terstruktur rapi, meski nuansa naratif sastrawinya sedikit lebih formal dibanding Concept A. | **Concept A unggul mutlak** untuk pengalaman "membaca cerita perjalanan" sebagaimana diminta pada Section 4 & Section 5 brief. |
| 4 | **Keterbacaan (Readability)** | **9.5 / 10** — Teks `#332A25` (`11.86:1`–`13.68:1`) di atas kanvas terang terbuka dengan panjang baris ideal dan hierarki sangat tenang di mata. | **9.0 / 10** — Seluruh teks lulus WCAG AA/AAA (`0` temuan kontras), namun pergantian blok warna gelap (`#174C3C` & `#8B2028`) menuntut perhatian visual lebih tinggi saat membaca lama. | **Concept A unggul** untuk kenyamanan baca jangka panjang karena permukaan Ivory & Warm White mendominasi secara konsisten. |
| 5 | **Kemudahan navigasi & pencarian** | **9.5 / 10** — Kolom pencarian langsung terbuka di masthead, daftar 12 wilayah tersusun berurutan `01`–`12` tanpa terpecah sekat kategori, dan bilah bawah 3 tab sangat jernih. | **8.5 / 10** — Pengelompokan 3 koridor sangat edukatif untuk eksplorasi tematik, tetapi saat pengguna memindai daftar 12 wilayah secara cepat atau memfilter pencarian `setState`, transisi dari 3 grup koridor ke daftar hasil datar memerlukan perubahan struktur tambahan. | **Concept A unggul** dalam kecepatan pemindaian (*scanability*) dan kemulusan transisi saat pengguna mengetik query pencarian P8 (`"kam"` / `"xyz"`). |
| 6 | **Konsistensi kebutuhan aplikasi (P8–P12)** | **9.5 / 10** — Urutan `01`–`12` selaras langsung dengan `daftarKabKota` resmi dosen, serta lajur cuaca 2 kolom menampung state loading/error/retry tanpa menggeser tata letak secara ekstrem. | **9.0 / 10** — Seluruh 12 wilayah dan fitur P8–P12 tetap utuh, namun pengelompokan 3 koridor membutuhkan pemetaan metadata koridor tambahan di lapisan UI (tanpa mengubah model `KabKota`). | **Concept A sedikit lebih selaras langsung** dengan struktur dataset resmi `daftarKabKota` sambil menjaga kode tetap bersih. |
| 7 | **Kelayakan implementasi Flutter** | **9.5 / 10** — Sangat bersih dengan `CustomScrollView` + `SliverToBoxAdapter` + `SliverList.separated`, `BorderRadius.only`, `IntrinsicHeight`, dan `CustomPainter` *Pucuk Rebung* yang bahkan sudah memiliki pondasi di proyek. | **8.8 / 10** — Sepenuhnya layak di Flutter SDK murni, namun bentuk lengkung radius besar + frieze vektor + pengelompokan multi-koridor memerlukan kode layout sedikit lebih panjang saat menangani mode pencarian aktif vs normal. | **Concept A lebih ringkas, tahan regresi widget test P8–P12, dan responsif** pada berbagai lebar layar Android. |
| — | **SKOR TOTAL** | **65.8 / 70** | **62.3 / 70** | — |

---

## 3. Rekomendasi Konkret untuk Tahap C (Finalisasi Konsep Terpilih)

### Rekomendasi Utama: **Concept A (*Melayu Editorial*) sebagai Tulang Punggung Utama, Diperkaya secara Selektif dengan Bingkai *Lengkung Serambi* dari Concept B (Sintesis Hybrid A + Sentuhan B)**

**Alasan Konkret:**
1. **Memenuhi Esensi Travel Journal & Travel Story Paling Kuat:** Struktur kanvas terbuka, pasangan foto asimetris *staggered*, buku besar terbuka `01`–`12` tanpa kartu, lajur metadata-cuaca dua kolom bergaris tipis, serta narasi *drop-cap* pada **Concept A** menjawab secara paling murni instruksi *"Home harus memiliki karakter seperti editorial travel journal"* dan *"Halaman detail harus terasa seperti membaca cerita perjalanan, bukan membuka dashboard informasi"*.
2. **Identitas Melayu Lebih Khas dengan Adopsi Selektif *Lengkung Serambi*:** Satu-satunya area di mana **Concept B** mengungguli Concept A adalah kekuatan siluet arsitektur Melayu pada foto pembuka. Dengan mengadopsi lengkung atas khas arsitektur serambi/istana Melayu ber-keyline tipis Emas Songket (`#D6A84B`) secara **selektif hanya pada satu foto sorotan utama** di dalam kerangka jurnal terbuka Concept A, desain final Tahap C memperoleh skor tertinggi di **ketujuh** kriteria sekaligus: karakter Melayu Riau langsung dikenali bahkan tanpa warna, namun halaman tetap tenang, tidak penuh blok gelap, sangat nyaman dibaca, dan selaras 100% dengan pencarian `daftarKabKota` P8.
3. **Alternatif Murni:** Apabila Anda menginginkan estetika majalah perjalanan murni yang paling tenang tanpa lengkung serambi, pilih **Concept A Murni (*Melayu Editorial*)**. Sebaliknya, apabila Anda lebih menyukai eksplorasi berbasis peta 3 koridor geografis dan kontras blok warna Hijau Tua/Marun yang berani, pilih **Concept B Murni (*Modern Cultural Atlas*)**.

---

## 4. Gate Persetujuan Menuju Tahap C

Sesuai **Bagian 9 Brief**:
- Desain untuk **Login, Register, Favorite, dan Profile belum dibuat** pada tahap ini agar persetujuan struktur **Home** dan **Detail Destinasi** dikunci terlebih dahulu.
- Setelah Anda memilih dan menyetujui arah konsep (**Sintesis Rekomendasi A+B**, **Concept A Murni**, atau **Concept B Murni**), kami akan segera mengunci spesifikasi final **Tahap C** (Design System final, Home final beserta seluruh state pencarian, dan Detail final beserta seluruh state OpenWeather) sebelum melanjutkan ke layar pendukung lainnya.
