# Spesifikasi Final Tahap C — Jelajah Riau V4 (Hybrid Sintesis A+B)

- **Master FigCraft:** `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft` (Halaman 4: `04 Tahap C Final — Hybrid Sintesis A+B (Home & Detail)`)
- **Skor Audit FigCraft (`design.audit`):** `100.0 / 100.0` (`high: 0`, `medium: 0`, `low: 0`, `missing fonts: 0` pada `1.055` node)
- **Keputusan Konsep Terpilih:** **Hybrid Sintesis A+B** — menggabungkan struktur jurnal perjalanan terbuka, narasi *drop-cap*, dan buku besar `01`–`12` dari *Concept A (Melayu Editorial)* dengan siluet arsitektur *Lengkung Serambi* ber-keyline Emas Songket serta jejak koordinat rantau dari *Concept B (Modern Cultural Atlas)*.

> **Catatan Implementasi (12 Desember 2026):** antarmuka Flutter yang berjalan
> memakai **V4 Concept B refined** (`exports/14-concept-b-home-refined.png`,
> `exports/15`–`16` detail refined), bukan ekspor Tahap C hybrid
> (`exports/08`–`12`). Ekspor Tahap C tetap dipertahankan sebagai alternatif
> terarsip. Rujukan resmi per area: [`docs/design/RUJUKAN_DESAIN_FINAL.md`](../RUJUKAN_DESAIN_FINAL.md).

---

## 1. Daftar Artefak Visual Final Tahap C (`2x` PNG)

| Kode | Nama Berkas Ekspor | Ukuran (`2x`) | Cakupan Spesifikasi |
|---|---|---|---|
| `C1` | `design/v4-hybrid-melayu/exports/08-final-home-viewport.png` | `786 × 1704 px` | **Home Final (Viewport `393×852dp`)**: Masthead jurnal terbuka, pencarian garis bawah, pembuka *Lengkung Serambi* Istana Siak + kolom cerita, jeda *Pucuk Rebung*, pratinjau *staggered*, dan bilah navigasi bawah 3 tab. |
| `C2` | `design/v4-hybrid-melayu/exports/09-final-home-full-12-regions.png` | `786 × 4499 px` | **Home Final (Scroll Penuh 12 Wilayah)**: Alur lengkap dari pembuka *Lengkung Serambi* → esai `16:9` Pekanbaru → pasangan *staggered* Bengkalis & Dumai → Buku Besar Terbuka `01`–`12` seluruh kabupaten/kota resmi + kolofon 3 baris. |
| `C3` | `design/v4-hybrid-melayu/exports/10-final-home-search-states.png` | `786 × 1704 px` | **Home Interaction States (P8)**: State pencarian aktif `"kam"` (hero disembunyikan saat fokus, menampilkan `05 · Kampar`) dan Empty State `"xyz"` (`"Tidak ditemukan"` + tombol `RESET PENCARIAN ↺`). |
| `C4` | `design/v4-hybrid-melayu/exports/11-final-detail-siak.png` | `786 × 2180 px` | **Detail Destinasi Final (Kabupaten Siak)**: Bilah atas jurnal terbuka, jendela sampul *Lengkung Serambi* ber-keyline emas + atribusi 2 baris, lajur 2 kolom Geografi & Cuaca OpenWeather, narasi *drop-cap* `B`, kutipan miring, serta tombol Wikipedia & Telepon. |
| `C5` | `design/v4-hybrid-melayu/exports/12-final-detail-interaction-states.png` | `786 × 1704 px` | **Detail Interaction States (P11 & P12)**: 3 state Favorit SQLite/Provider (`♡ Simpan`, `♥ Tersimpan`, `⟳ Muat DB`), state OpenWeather Loading, state OpenWeather Error + `COBA LAGI ↻`, serta state tombol *Pressed*. |

---

## 2. Aturan Sintesis Hybrid A+B yang Dikunci

1. **Aturan Tunggal *Lengkung Serambi*:** Geometri lengkung atas khas serambi/istana Melayu (`[96, 96, 4, 4]` pada Home; `[126, 126, 4, 4]` pada pembuka Detail) dengan keyline tipis `1.5dp` Emas Songket (`#D6A84B`) **hanya digunakan satu kali per layar** sebagai penanda utama (*focal signature*). Seluruh foto pendukung lainnya menggunakan sudut cetak tajam `2dp` atau potongan asimetris `[2, 20, 2, 2]` agar lengkung serambi tetap istimewa dan tidak berubah menjadi dekorasi berulang.
2. **Aturan Tunggal *Pucuk Rebung*:** Pembatas bab bervektor 3 puncak *Pucuk Rebung* (`#D6A84B` diapit garis `1dp #D4C5B1`) digunakan maksimal satu kali per halaman untuk menandai peralihan bab cerita (atau penanda visual tenang pada *empty state*).
3. **Kanvas Terbuka Tanpa Kotak Kartu Seragam:**
   - Latar utama menggunakan **Ivory (`#F4EBDD`)**.
   - Direktori lengkap 12 kabupaten/kota diletakkan di atas satu pita kertas **Warm White (`#FFFCF6`)** terbuka dengan pemisah garis tipis `1dp #D4C5B1`, nomor indeks Marun (`01`–`12`), foto miniatur berproporsi selang-seling (`56×40dp` lanskap untuk baris ganjil, `44×52dp` potret untuk baris genap), judul `Playfair Display Bold 15sp`, serta baris metadata Hijau Tua (`JENIS · IBU KOTA · KOORDINAT`).
4. **Kepatuhan Warna & Kontras:**
   - Merah Marun Melayu `#8B2028` (`7.61:1`–`8.78:1`), Hijau Tua Melayu `#174C3C` (`8.32:1`–`9.60:1`), Cokelat Arang `#332A25` (`11.86:1`–`13.68:1`), dan Tinta Sekunder AA `#62564D` (`6.06:1`–`6.99:1`).
   - Emas Songket `#D6A84B` dikunci 100% hanya untuk ornamen grafis/vektor/keyline, tidak pernah untuk teks kecil.

---

## 3. Spesifikasi Struktur Layar Home Final (`DaftarScreen` + `HomeScreen` Shell)

### A. Masthead & Kolom Pencarian Arsitektural
- **Baris Edisi:** `JURNAL PERJALANAN · PROVINSI RIAU` (`Lato Bold 11sp`, `#8B2028`, tracking `+1.6`) di kiri; `12 WILAYAH` (`Lato Bold 11sp`, `#174C3C`) di kanan.
- **Baris Identitas:** `Jelajah Riau` (`Playfair Display Bold 31sp`, `#332A25`) didampingi bintang 8 sudut *Bintang Songket* (`18×18dp`, `#D6A84B`).
- **Kolom Pencarian P8:** Tanpa kapsul abu-abu; menggunakan bidang transparan di atas Ivory dengan mistar bawah `1.5dp #332A25` (berubah menjadi `2dp #8B2028` saat fokus/aktif).
- **Perilaku Fokus & Pemulihan Hero:**
  1. Saat kolom pencarian fokus atau query tidak kosong (`"kam"`), bagian *Lengkung Serambi* dan *Kisah Terkurasi* disembunyikan sehingga pita hasil pencarian langsung naik ke paruh atas layar.
  2. Pencarian tetap *case-insensitive* pada field `nama` sesuai kontrak P8.
  3. Saat hasil `0` (`"xyz"`), tampilkan bidang Empty State bertajuk `"Tidak ditemukan"` beserta tombol potongan asimetris `[2, 12, 2, 12]` `RESET PENCARIAN ↺`.
  4. Saat query dikosongkan dan fokus dilepas, seluruh komposisi jurnal terbuka kembali utuh; saat kembali dari Detail, state query dan posisi scroll tetap terjaga.

### B. Pembuka *Lengkung Serambi* & Kisah Terkurasi
- **Sorotan Utama (2 Kolom Asimetris):** Kiri foto *Istana Siak Sri Indrapura* `176×236dp` berlengkung `[96, 96, 4, 4]` dengan border `1.5dp #D6A84B`; kanan kolom vertikal `I · SOROTAN UTAMA`, mistar emas `28×2dp`, `SIAK · 0.80° LU`, judul `Playfair Display Bold 20sp`, ringkasan resmi, dan tautan `Baca kisah →` menuju Detail Kabupaten Siak.
- **Kisah Destinasi Terkurasi (3 Tata Letak Berbeda Tanpa Kartu):**
  1. *Wide Essay (`16:9`, sudut `[2, 20, 2, 2]`):* Kota Pekanbaru (*Anjung Seni Idrus Tintin*) dengan mistar kutipan vertikal Marun `3dp` di kiri teks.
  2. *Asymmetric Staggered Pair:* Kolom kiri potret vertikal `3:4` Kabupaten Bengkalis (*Rumah Tradisional Melayu*); kolom kanan diturunkan `24dp` (*top offset*) diawali kutipan miring `Playfair Display Italic 14sp` berwarna Marun di atas foto persegi Kota Dumai (*Bandar Bakau*).

### C. Buku Besar Terbuka 12 Wilayah & Kolofon
- Menampilkan ke-12 entri `daftarKabKota` (`01 Pekanbaru` s.d. `12 Kepulauan Meranti`) tanpa terkecuali.
- Ditutup oleh kolofon 3 baris tanpa divider tambahan dan tanpa *expand/collapse*:
  1. `12 Kabupaten & Kota di Riau` (`Lato Bold 12sp`, `#332A25`)
  2. `Foto Dokumentasi · Wikimedia Commons` (`Lato Regular 11sp`, `#62564D`)
  3. `© 2026 · @ardhycrjr24 · Anak Terubuk Dev` (`Lato Regular 11sp`, `#62564D`)

### D. Bilah Navigasi Bawah Arsitektural (P10)
- Tiga tab wajib (`Jelajah`, `Favorit`, `Profil`) di atas permukaan `#FFFCF6` dengan garis atas `1dp #D4C5B1`, menggunakan `IndexedStack` untuk menjaga state lintas tab.
- Indikator tab aktif berupa mistar horizontal Merah Marun `3dp` (`#8B2028`) di tepi atas tab aktif beserta label `Lato Bold 12sp` `#8B2028`.

---

## 4. Spesifikasi Struktur Detail Destinasi Final (`DetailScreen`)

1. **Bilah Atas Monograf Terbuka (`#F4EBDD` Ivory):**
   - Kiri: Tombol kembali `←` `44×44dp` berbentuk potongan asimetris `[2, 12, 2, 12]`, permukaan `#FFFCF6`, border `1dp #D4C5B1`.
   - Tengah: *Bintang Songket* `12×12dp` + penanda nomor urut wilayah `04 / 12 · JURNAL RANTAU RIAU` (`Lato Bold 11sp`, `#174C3C`).
   - Kanan: Tombol Favorit `44×44dp` berbentuk `[2, 12, 2, 12]` yang terhubung ke `FavoritProvider` + SQLite (`♡` `#FFFCF6` saat belum disimpan; `♥` `#8B2028` saat tersimpan; nonaktif selama `isLoading` awal).
2. **Jendela Sampul *Lengkung Serambi* & Atribusi 2 Baris:**
   - Foto autentik wilayah berukuran `353×248dp` dengan lengkung atas `[126, 126, 4, 4]` dan border `1.5dp #D6A84B`.
   - Tepat di bawah foto (tanpa kata `"Foto:"` sesuai aturan proyek):
     - Baris 1: Judul foto (`Lato Bold 11sp`, `#332A25`, contoh: `Istana Siak Sri Indrapura`).
     - Baris 2: `Fotografer · Lisensi` (`Lato Regular 11sp`, `#62564D`, contoh: `Wagino 20100516 · CC BY-SA 3.0`).
3. **Tajuk Editorial Wilayah:**
   - Overline jenis & julukan (`Lato Bold 11sp`, `#8B2028`, tracking `+1.6`).
   - Nama wilayah (`Playfair Display Bold 34sp`, `#332A25`).
4. **Lajur Buku Besar 2 Kolom Terbuka (Geografi & Cuaca OpenWeather P12 — Tanpa Kartu Putih):**
   - Dibatasi garis horizontal atas dan bawah `1dp #D4C5B1` serta pemisah vertikal tengah `1dp #D4C5B1`:
   - **Kolom Kiri:** `IBU KOTA` (`#174C3C`), nilai `ibukota` (`Playfair Display Bold 16sp`), dan koordinat `lat, lon` (`Lato Regular 11sp`).
   - **Kolom Kanan (OpenWeather Live Contract):**
     - *Success:* `CUACA SAAT INI` (`#8B2028`), `{suhu}°C · {deskripsi}` (`Playfair Display Bold 16sp`), `{kelembapan}% · {kecepatanAngin} m/s · OpenWeather` (`Lato Regular 11sp`).
     - *Loading:* `⟳ Memuat OpenWeather…` + batang skeleton tipis `#D4C5B1`.
     - *Error + Retry:* Pesan error ringkas `#9E2A2B` (tanpa mengekspos URL mentah/API key) + tombol Marun `[2, 10, 2, 10]` `COBA LAGI ↻`.
     - *Isolasi State:* Ketukan pada tombol Favorit tidak memicu pembuatan ulang `Future` HTTP cuaca.
5. **Narasi Cerita Perjalanan *Drop-Cap*:**
   - Overline `CATATAN PERJALANAN` (`#8B2028`).
   - Huruf pertama `deskripsi` ditampilkan sebagai *Drop-Cap* `Playfair Display Bold 44sp` berwarna `#8B2028` berdampingan dengan teks narasi `Lato Regular 15sp` (`lineHeight: 23sp`), dilengkapi kutipan editorial ber-spine Marun `3dp` dan penutup *Pucuk Rebung*.
6. **Tindakan Eksternal & Native (P11):**
   - Tombol Utama `[2, 16, 2, 16]` `#8B2028` (state *pressed* `#6B161D`): `Baca Artikel Wikipedia ↗` (`LaunchMode.externalApplication`).
   - Tombol Sekunder `[2, 16, 2, 16]` `#FFFCF6` ber-border `1.5dp #174C3C` (state *pressed* `#E3ECE8`): `Telepon Informasi Wisata · 081234567890` (`tel:081234567890` tanpa permission `CALL_PHONE`).

---

## 5. Pemetaan Kelayakan Implementasi Flutter SDK (Tanpa Package Tambahan)

| Elemen Desain V4 Tahap C | Widget Standar Flutter SDK |
|---|---|
| Jendela *Lengkung Serambi* ber-keyline Emas | `Container(decoration: BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(126), bottom: Radius.circular(4)), border: Border.all(color: Color(0xFFD6A84B), width: 1.5)), clipBehavior: Clip.antiAlias, child: Image.asset(...))` |
| Tombol Potongan Asimetris `[2, 16, 2, 16]` | `Material` + `InkWell` dengan `RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(16), bottomRight: Radius.circular(2), bottomLeft: Radius.circular(16)))` |
| Lajur 2 Kolom Geografi & Cuaca Bergaris Tipis | `DecoratedBox` (border atas/bawah `1dp`) + `IntrinsicHeight(child: Row(children: [Expanded(...), VerticalDivider(width: 24, thickness: 1), Expanded(...)]))` |
| Narasi *Drop-Cap* | `Row(crossAxisAlignment: CrossAxisAlignment.start)` untuk karakter pembuka `44sp` + kalimat pembuka, diikuti paragraf narasi penuh |
| Buku Besar `01`–`12` & Scroll Halaman | `CustomScrollView` dengan `SliverToBoxAdapter` (masthead & kisah terkurasi) dan `SliverList.separated` (baris buku besar `01`–`12`) |
| Pembatas *Pucuk Rebung* & *Bintang Songket* | `CustomPainter` ringan berbasis `Path` geometris (tanpa dependensi SVG eksternal) |

---

## 6. Gate Persetujuan Sebelum Layar Pendukung

Sesuai batasan eksplisit pada Brief Bagian 8 & Bagian 9:
- **Belum ada kode Flutter yang diubah** (`lib/`, `test/`, `android/`, `pubspec.yaml`, dan `BRIEF.md` tetap utuh).
- **Layar Login, Register, Favorite, dan Profile belum dirancang** sampai Anda meninjau dan menyetujui **Home Final** serta **Detail Destinasi Final** pada dokumen dan pratinjau Tahap C ini.
