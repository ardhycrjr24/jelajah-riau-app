# Jelajah Riau V4 — Hybrid Melayu-Modern Design System

- **Master FigCraft:** `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft` (4 Halaman · `1.055` node · Skor Audit `100.0/100.0`)
- **Pratinjau Resolusi Tinggi (`2x` PNG):** `design/v4-hybrid-melayu/exports/` (`01`–`12`)
- **Arah Desain Terpilih:** Hybrid Melayu-Modern — **Sintesis Hybrid A+B** (*Struktur Jurnal Terbuka & Buku Besar `01`–`12` Concept A + Aksen Arsitektural Selektif Lengkung Serambi & Koordinat Rantau Concept B*)
- **Status Tahap:** Tahap A, Tahap B, dan **Tahap C (Home Final & Detail Final + Interaction States)** selesai; menunggu persetujuan visual Home Final & Detail Final sebelum merancang Login, Register, Favorite, dan Profile.

---

## 1. Prinsip Utama Redesign Komposisi

Sistem desain V4 dibangun untuk memutus pola template aplikasi wisata generik (hero card membulat penuh, kolom pencarian berbentuk pil abu-abu, grid dua kolom berisi kartu identik, serta halaman detail berisi tumpukan panel putih membulat).

Lima aturan struktural V4:

1. **Kanvas Terbuka di Atas Kartu Seragam:** Permukaan **Ivory (`#F4EBDD`)** dan pita kertas **Warm White (`#FFFCF6`)** menjadi ruang baca utama. Pemisahan informasi dilakukan lewat ritme ruang kosong, tipografi, dan garis tipis (`1px #D4C5B1`), bukan membungkus setiap elemen dalam kotak kartu.
2. **Fotografi Autentik Berformat Variatif:** Seluruh 12 foto dokumentasi asli Provinsi Riau ditampilkan dengan variasi proporsi dan potongan arsitektural (*left-bleed* majalah `[0, 28, 0, 0]`, *Lengkung Serambi* `[86, 86, 6, 6]`, potret `3:4`, lanskap `16:9`, dan persegi offset `1:1`).
3. **Ornamen Melayu Selektif & Fungsional:** Elemen budaya Melayu Riau hadir sebagai struktur arsitektural (lengkung jendela istana, pembatas bab *Pucuk Rebung*, dan tanda bintang *Songket* 8 sudut), maksimal satu penanda ornamen per zona pandang dan tidak pernah menjadi latar padat atau bingkai pada setiap baris daftar.
4. **Variasi Bentuk Komponen Non-Default:** `Rounded rectangle` seragam ditinggalkan; tindakan utama, lencana, dan tombol ikon menggunakan geometri *chamfer/potongan asimetris* (`[2, 12, 2, 12]` hingga `[2, 16, 2, 16]`), garis bawah arsitektural, atau pita penuh.
5. **Kejujuran Kontrak Fungsional P8–P12:** Seluruh fitur wajib (12 kabupaten/kota resmi, pencarian *case-insensitive*, navigasi 3 tab `IndexedStack`, favorit SQLite + Provider, tautan Wikipedia & telepon `081234567890`, serta cuaca OpenWeather live dengan state loading/error/retry tanpa angka cuaca palsu) dipertahankan utuh.

---

## 2. Sistem Token Warna & Kepatuhan Kontras WCAG 2.1

| Token FigCraft | Peran Semantik | Hex | Kontras vs Ivory `#F4EBDD` | Kontras vs Warm White `#FFFCF6` | Aturan Penggunaan Ketat |
|---|---|---|---|---|---|
| `color/primary/maroonMelayu` | Primary Identity | `#8B2028` | `7.61:1` (AAA) | `8.78:1` (AAA) | Aksi utama, indikator tab aktif, nomor indeks jurnal, drop-cap, favorit tersimpan, spine kutipan. |
| `color/secondary/hijauTua` | Secondary Contextual | `#174C3C` | `8.32:1` (AAA) | `9.60:1` (AAA) | Label geografi/ibu kota, kanopi & dock atlas, pita instrumen cuaca, aksi sekunder ber-outline. |
| `color/accent/emasSongket` | Selective Cultural Accent | `#D6A84B` | `1.86:1` (Grafis) | `2.14:1` (Grafis) | **Hanya** untuk elemen grafis/vektor (*Pucuk Rebung*, *Bintang Songket*, keyline lengkung serambi). **Dilarang** dipakai untuk teks kecil di atas latar terang maupun gelap bila di bawah `4.5:1`. |
| `color/surface/ivoryBg` | Dominant Canvas | `#F4EBDD` | — | `1.15:1` | Permukaan latar dominan pada halaman Home dan Detail. |
| `color/surface/warmWhite` | Paper Band / Sheet | `#FFFCF6` | `1.15:1` | — | Pita indeks 12 wilayah, bilah navigasi, dialog konfirmasi, dan bidang baca terpilih. |
| `color/surface/warmSand` | Tonal Transition | `#EADECF` | `1.14:1` | `1.31:1` | Pita atribusi foto dua baris dan penanda metadata sekunder tanpa bayangan kartu. |
| `color/text/cokelatArang` | Text Primary | `#332A25` | `11.86:1` (AAA) | `13.68:1` (AAA) | Judul utama, nama wilayah, dan narasi utama. |
| `color/text/mutedBrownRef` | Text Secondary Ref | `#82766B` | `3.74:1` (AA Large) | `4.31:1` (AA Large) | Subjudul besar (`>= 18pt`), ikon sekunder, dan aksen garis medium. |
| `color/text/mutedBrownInkAA` | Text Secondary Ink (AA) | `#62564D` | `6.06:1` (AA) | `6.99:1` (AA/AAA) | Pasangan tinta cokelat teduh untuk seluruh teks body sekunder, atribusi foto, dan koordinat `< 18pt` agar lulus audit WCAG AA `>= 4.5:1`. |
| `color/border/hairlineRule` | Architectural Hairline | `#D4C5B1` | — | — | Garis pembatas tipis `1px` pada buku besar wilayah, metadata dua kolom, dan pembatas bab. |
| `color/semantic/error` | Error / Retry Alert | `#9E2A2B` | `6.74:1` (AA) | `7.78:1` (AAA) | Pesan gagal muat OpenWeather dan validasi form P9/P10. |

---

## 3. Sistem Tipografi (`Playfair Display` + `Lato`)

Seluruh wajah huruf telah diverifikasi terhadap font TTF lokal proyek dan engine FigCraft (`missing: 0`):
- **`Playfair Display`** (`Regular`, `Italic`, `SemiBold`, `Bold`): khusus judul editorial, nama destinasi unggulan, nomor indeks jurnal, *drop-cap*, dan kutipan perjalanan (*pull-quote*).
- **`Lato`** (`Regular`, `Italic`, `Bold`): khusus teks isi, label navigasi, koordinat, pencarian, cuaca fungsional, dan tombol tindakan.

| Token Peran | Keluarga & Gaya | Ukuran (`sp`) | Tinggi Baris | Tracking | Penggunaan |
|---|---|---|---|---|---|
| `display/masthead` | `Playfair Display Bold` | `30–34` | `36–40` (`1.18x`) | `0` | Judul aplikasi di masthead & judul wilayah pada pembuka Detail. |
| `headline/section` | `Playfair Display Bold` | `20–22` | `25–27` (`1.23x`) | `0` | Judul sorotan utama dan kepala bagian direktori 12 wilayah. |
| `title/destination` | `Playfair Display Bold` | `15–18` | `20–23` (`1.28x`) | `0` | Nama kabupaten/kota pada cerita terkurasi, indeks buku besar, dan nilai utama cuaca/ibu kota. |
| `editorial/pullquote` | `Playfair Display Italic` | `14–19` | `21–27` (`1.45x`) | `0` | Kutipan kuratorial ber-spine Marun `3px` di sela cerita perjalanan. |
| `body/narrative` | `Lato Regular` | `14–15` | `22–23` (`1.55x`) | `0` | Paragraf cerita perjalanan pada Detail (panjang baris dijaga `45–65` karakter). |
| `body/compact` | `Lato Regular` | `12–13` | `18–19` (`1.45x`) | `0` | Ringkasan wilayah pada Home dan teks placeholder pencarian. |
| `label/overline` | `Lato Bold` (UPPERCASE) | `11–12` | `15–16` (`1.33x`) | `+0.8` s.d. `+1.8` | Penanda bab (`I · SOROTAN`), jenis wilayah, koridor geografis, dan label tindakan. |

---

## 4. Aturan Spacing, Grid & Tata Letak Non-Card

- **Grid Dasar:** Kelipatan `4dp` (`4, 8, 12, 16, 20, 24, 28, 32, 40`). Seluruh `673` node pada master FigCraft lulus audit `spacing.off-grid: 0`.
- **Margin Horizontal Layar (`393dp`):** `20dp` kiri dan kanan untuk kolom baca; elemen foto pembuka *left-bleed* (Concept A) atau pita cuaca penuh (Concept B) diizinkan menyentuh tepi layar (`x = 0`) untuk menciptakan ritme visual dinamis.
- **Transisi Antarbagian:**
  - *Jeda Bab Naratif:* `1px` garis `#D4C5B1` dengan sisipan vektor *Pucuk Rebung* `#D6A84B` (`36×10dp`) tepat satu kali per layar.
  - *Pergantian Permukaan:* Kanvas `#F4EBDD` Ivory beralih langsung ke pita kertas `#FFFCF6` Warm White untuk direktori 12 wilayah, atau pita `#174C3C` Hijau Tua untuk instrumen cuaca kontekstual.

---

## 5. Spesifikasi Komponen & Interaction States (P8–P12)

Seluruh komponen dirancang pada Halaman 1 (`01-foundations-and-components-v4.png`) dengan variasi bentuk fungsional non-default:

1. **Bottom Navigation (3 Tab Wajib P10: `Jelajah`, `Favorit`, `Profil`):**
   - *Varian A (Architectural Ledger Bar):* Bilah `#FFFCF6` penuh di tepi bawah dengan garis atas `1px #D4C5B1` dan indikator aktif berupa mistar atas Merah Marun `3dp` (`#8B2028`) di atas tab aktif — tanpa kapsul pil Material standar.
   - *Varian B (Floating Hijau Tua Cultural Dock):* Bilah mengambang `#174C3C` ber-keyline tipis `#D6A84B` dengan tab aktif berbentuk potongan asimetris `[2, 12, 2, 12]` berwarna `#8B2028`.
2. **Search Field & State Pencarian (P8):**
   - *Default:* Kolom pencarian garis bawah arsitektural (`1.5px #332A25`) menyatu dengan masthead Ivory (Concept A), atau bilah komando `#FFFCF6` berpotongan `[2, 14, 2, 14]` di kaki kanopi Hijau Tua (Concept B).
   - *Active / Typing (`"kam"`):* Garis bawah berubah menjadi `2px #8B2028`, menampilkan penghitung `1 WILAYAH` dan tombol hapus `✕`; bagian cerita pembuka menyusut agar daftar hasil langsung naik ke paruh atas layar.
   - *Empty State (`"xyz"`):* Bidang editorial tenang bertajuk `"Tidak ditemukan untuk 'xyz'"` dengan tombol asimetris `[2, 10, 2, 10]` ber-outline Marun `RESET PENCARIAN ↺`.
3. **Destination Item (3 Format Non-Identik):**
   - *Editorial Story Spread:* Foto *left-bleed* `[0, 28, 0, 0]` atau esai lebar `16:9` ber-spine Marun `3px` atau pasangan foto *staggered* (potret `3:4` vs persegi offset `+24dp`).
   - *Open Ledger Row (Concept A):* Nomor indeks Marun (`01`–`12`), foto miniatur ritme bergantian (`54×40` lanskap / `42×52` potret, sudut tajam `2dp`), nama `Playfair Display`, metadata `Jenis · Ibu Kota` Hijau Tua, dan panah `↗` di atas garis tipis `1px`.
   - *Geographic Corridor Strip (Concept B):* Miniatur berlengkung kiri `[18, 2, 2, 2]`, nama wilayah, ibu kota, serta lintang geografis di bawah pita tajuk koridor `#174C3C`.
4. **Contextual Weather Information (P12 OpenWeather Contract — Tanpa Data Palsu):**
   - *Live Schema / Success:* Menyajikan `{suhu}°C · {deskripsi}`, `Kelembapan {kelembapan}%`, `Angin {kecepatanAngin} m/s`, dan `{ikon}` langsung pada lajur buku besar dua kolom (Concept A) atau pita instrumen `#174C3C` (Concept B) — tanpa kartu putih terpisah dan tanpa angka suhu karangan pada spesifikasi desain.
   - *Loading:* Indikator teks `⟳ Memuat data cuaca OpenWeather…` dengan batang skeleton tipis `#D4C5B1`.
   - *Error + Retry:* Pita peringatan `#F5E4E3` ber-border `#9E2A2B` (`! Gagal memuat cuaca`) dilengkapi tombol Marun `[2, 10, 2, 10]` `COBA LAGI ↻` yang memicu pembaruan `Future` cuaca tanpa memuat ulang halaman.
5. **Favorite Action (P11 SQLite + Provider):**
   - Tombol ikon `44×44dp` berbentuk potongan asimetris `[2, 12, 2, 12]`: latar `#FFFCF6` ber-ikon `♡` saat belum disimpan, berubah menjadi `#8B2028` penuh ber-ikon `♥` putih hangat saat tersimpan di SQLite, serta state nonaktif `#EADECF` (`Memuat…`) selama inisialisasi awal `FavoritProvider.muat()`.
6. **Action Buttons & Confirmation Dialog (P10 & P11):**
   - *Primary External Action:* Tombol potongan asimetris `[2, 16, 2, 16]` Merah Marun `#8B2028` untuk `Baca Artikel Wikipedia ↗`.
   - *Secondary Native Action:* Tombol potongan asimetris `[2, 16, 2, 16]` `#FFFCF6` ber-outline `1.5px #174C3C` untuk `Telepon Informasi Wisata · 081234567890`.
   - *Modal Dialog (Konfirmasi Logout P10):* Lembar `#FFFCF6` bersudut `[2, 16, 2, 2]` dengan mistar atas Merah Marun `4dp`, menegaskan bahwa daftar favorit SQLite tetap tersimpan saat pengguna keluar ke halaman Login.
