# Concept B Refinement — Modern Cultural Atlas: Button & Interaction System

- **Master FigCraft:** `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft`
  - **Baseline Asli (Dipertahankan Utuh):** Halaman 3 — `03 Concept B — Modern Cultural Atlas` (`05`, `06`, `07`)
  - **Revisi Tombol & Interaksi:** Halaman 5 — `Button & Interaction Refinement` (`13`, `14`, `15`, `16`)
- **Skor Audit FigCraft (`design.audit`):** `100.0 / 100.0` (`1.435` node · `high: 0` · `medium: 0` · `low: 0` · `missing fonts: 0`)
- **Ruang Lingkup:** Penyempurnaan khusus sistem tombol, navigasi bawah, kontrol pencarian, dan interaction states Concept B tanpa mengubah komposisi utama, fotografi, palet warna, tipografi, maupun kode Flutter.

---

## 1. Daftar Pratinjau Resolusi Tinggi (`2x` PNG)

| Berkas | Isi | Tujuan Perbandingan |
|---|---|---|
| `design/v4-hybrid-melayu/exports/13-concept-b-button-interaction-system.png` | **Unified Button, Control & Navigation System** | Matriks lengkap Primary, Secondary, Tertiary, Icon Buttons (`48×48dp`), Search `"3 Koridor"`, dan Bottom Navigation 3-state. |
| `design/v4-hybrid-melayu/exports/14-concept-b-home-refined.png` | **Home Concept B — Setelah Revisi Tombol** | Bandingkan langsung dengan `05-concept-b-home-viewport.png` (asli). |
| `design/v4-hybrid-melayu/exports/15-concept-b-detail-siak-refined-selected.png` | **Detail Siak Concept B — Setelah Revisi (Favorit Selected)** | Bandingkan langsung dengan `07-concept-b-detail-siak.png` (asli). |
| `design/v4-hybrid-melayu/exports/16-concept-b-detail-siak-refined-unselected.png` | **Detail Siak Concept B — Setelah Revisi (Favorit Unselected)** | Verifikasi kontras & kejelasan state Favorit belum tersimpan vs tersimpan di konteks layar penuh. |

---

## 2. Prinsip Sistem Radius & Geometri Terpadu

Untuk menghilangkan kesan tombol yang dibuat satu per satu dengan banyak radius acak (`[2, 12, 2, 12]`, `[2, 14, 2, 14]`, `[2, 10, 2, 2]`, `16`), seluruh kontrol interaktif Concept B kini memakai **sistem 2 tingkat radius arsitektural**:

| Token Geometri | Nilai | Penerapan |
|---|---|---|
| `radius/control` | **`10 dp`** | Primary Button, Secondary Button, Icon Buttons (`Back`, `Favorit`), Search Field, dan Active Pill Bottom Navigation. Cukup modern dan tenang, tidak terlalu membulat seperti tombol pil generik. |
| `radius/controlInner` | **`6 dp`** | Pemicu bersarang di dalam kontainer `10dp` (filter `"3 Koridor"` di dalam Search Field, *pressed wash* Tertiary Button, dan stempel metadata ringkas). |
| `touchTarget/min` | **`48 × 48 dp`** | Wajib dipenuhi seluruh tombol aksi, tombol ikon, tab navigasi bawah, dan area sentuh teks aksi tersier. |
| `iconStroke` | **`1.6–1.8 dp`** | Ikon vektor garis konsisten (menggantikan karakter Unicode generik seperti `☎` atau `◆`). |

**Aturan Restraint Melayu-Modern:**
- Tidak ada motif songket atau pucuk rebung pada tombol.
- Tidak ada border emas di setiap tombol (Emas `#D6A84B` tetap dibatasi pada frieze kanopi dan keyline *Lengkung Serambi*).
- Tidak ada gradien tombol atau bayangan berat (*drop shadow*).

---

## 3. Ringkasan Perbaikan Sebelum vs Sesudah (Concept B)

| Kontrol | Concept B Asli (`05` & `07`) | Concept B Revisi (`14`, `15`, `16`) |
|---|---|---|
| **Home · Search `"3 Koridor"`** | Kotak hijau gelap solid `#174C3C` berdiri terpisah di kanan search bar. | Kontrol filter terintegrasi di dalam search bar `48dp` (`r=10dp`), dipisahkan *hairline* vertikal `1px #D4C5B1`, berlatar tint lembut `#EEF3F0` (`r=6dp`) dengan ikon sliders vektor + `"3 Koridor"` + chevron bawah. |
| **Home · `"Buka lembar atlas"`** | Teks polos tanpa garis penanda aksi. | Tetap sebagai **Tertiary Text Button** ringan tanpa container berat, kini dilengkapi garis bawah halus (`#C78D91`), ikon panah vektor `14dp`, dan area sentuh nyaman. |
| **Home · Bottom Navigation** | Dock gelap mengambang berisi kapsul merah solid yang tampak seperti tombol Primary di dalam kotak. | **Grounded Navigation Bar `#FFFCF6` (`68dp`)** dengan *hairline* atas `1px #D4C5B1`. Tab aktif memakai indikator tonal lembut `#F6E6E7` (`56×32dp`, `r=10dp`) di belakang ikon Marun `#8B2028` + label Marun tebal; tab nonaktif memakai ikon garis & label Hijau Tua `#34574A`. |
| **Detail · Back Button** | `44×44dp` dengan sudut potong miring `[2, 12, 2, 12]`. | **`48×48dp`**, radius terpadu `10dp`, permukaan `#FFFCF6`, border `1px #D4C5B1`, ikon panah kiri vektor `18dp` `#332A25`. |
| **Detail · Favorite Button** | Blok merah solid `#8B2028` `44×44dp` yang terlalu mendominasi area atas. | **`48×48dp`**, radius terpadu `10dp`: **Unselected** memakai `#FFFCF6` + border `#D4C5B1` + ikon hati garis `#332A25`; **Selected** memakai tint lembut `#F6E6E7` + border `1.5px #8B2028` + ikon hati terisi `#8B2028` (jelas tanpa menjadi blok merah berat). |
| **Detail · Wikipedia & Telepon** | Lebar timpang, radius `[2, 14, 2, 14]`, label panjang + ikon Unicode `☎`. | **Pasangan aksi sejajar 50% / 50%** dengan tinggi identik `48dp`, radius identik `10dp`, dan bobot tipografi identik (`Lato Bold 13sp`). `Wikipedia` = Primary `#8B2028` + ikon tautan eksternal vektor; `Telepon` = Secondary `#FFFCF6` + outline `1.5px #174C3C` + ikon gagang telepon vektor; nomor `081234567890` tampil jelas pada baris konteks tepat di atas tombol. |

---

## 4. Matriks Lengkap Komponen & Interaction States

### A. Primary Button (`Wikipedia`)
- **Dimensi:** Tinggi `48 dp`, padding horizontal `16–20 dp`, radius `10 dp`, tipografi `Lato Bold 13 sp`.
- **States:**
  - `Default`: Fill `#8B2028`, teks & ikon `#FFFCF6` (`8.78:1` AAA).
  - `Pressed`: Fill `#6E181F`, teks & ikon `#FFFCF6`.
  - `Focused`: Fill `#8B2028` + *focus ring* luar `2 dp #174C3C` (celah `4 dp`).
  - `Loading`: Fill `#9B3D44`, spinner vektor `16 dp #FFFCF6` + label `Membuka…`.
  - `Disabled`: Fill `#E2D7C6`, teks `#62564D` (terbaca namun non-interaktif).

### B. Secondary Button (`Telepon`)
- **Dimensi:** Tinggi `48 dp`, padding horizontal `16–20 dp`, radius `10 dp`, tipografi `Lato Bold 13 sp` (identik dengan Primary).
- **States:**
  - `Default`: Fill `#FFFCF6`, border `1.5 dp #174C3C`, teks & ikon `#174C3C` (`9.60:1` AAA — tegas & jelas bukan tombol *disabled*).
  - `Pressed`: Fill `#E3ECE8`, border `1.5 dp #174C3C`, teks & ikon `#174C3C`.
  - `Focused`: Fill `#FFFCF6`, border `2 dp #174C3C` + *focus ring* luar `2 dp #8B2028`.
  - `Loading`: Fill `#E3ECE8`, spinner vektor `16 dp #174C3C` + label `Menghubungi…`.
  - `Disabled`: Fill `#EFE7DA`, border `1 dp #C9BCAA`, teks `#62564D`.

### C. Tertiary / Text Button (`Buka lembar atlas`)
- **Dimensi:** Area sentuh minimal tinggi `48 dp`, tanpa latar kotak pada kondisi default, tipografi `Lato Bold 13 sp`.
- **States:**
  - `Default`: Teks & panah vektor `14 dp` `#8B2028` + garis bawah halus `1 dp #C78D91`.
  - `Pressed`: Latar *wash* `#F5E4E3` (`r=6 dp`), teks & garis bawah `#6E181F`.
  - `Focused`: Outline `1.5 dp #174C3C` (`r=6 dp`).
  - `Disabled`: Teks `#62564D` tanpa garis bawah aksen.

### D. Icon Buttons (`Back` & `Favorit`)
- **Dimensi:** Tepat `48 × 48 dp`, radius `10 dp`, ikon vektor `18 dp` terpusat.
- **States Back:**
  - `Default`: Fill `#FFFCF6`, border `1 dp #D4C5B1`, ikon `#332A25`.
  - `Pressed`: Fill `#EADECF`, border `1 dp #BFA98E`, ikon `#332A25`.
  - `Focused`: Fill `#FFFCF6`, border `1.5 dp #174C3C` + *focus ring* `2 dp #174C3C`.
- **States Favorit (P11 SQLite + Provider):**
  - `Unselected`: Fill `#FFFCF6`, border `1 dp #D4C5B1`, ikon hati garis (`stroke 1.7 dp #332A25`).
  - `Selected`: Fill `#F6E6E7`, border `1.5 dp #8B2028`, ikon hati terisi (`#8B2028`).
  - `Loading (DB Sync)`: Fill `#EADECF`, border `1 dp #D4C5B1`, spinner vektor `16 dp #174C3C`.
  - `Disabled`: Fill `#EFE7DA`, border `1 dp #D4C5B1`, ikon hati garis `#8A7F75`.

### E. Integrated Search & `"3 Koridor"` Control
- **Dimensi:** Tinggi total `48 dp`, radius luar `10 dp`, pemicu filter dalam tinggi `36 dp` (dengan area sentuh penuh `48 dp` pada segmen kanan), radius dalam `6 dp`.
- **States:**
  - `Default`: Fill `#FFFCF6`, border `1 dp #D4C5B1`, *hairline* vertikal `1 dp`, segmen `"3 Koridor"` `#EEF3F0` dengan ikon & teks `#174C3C`.
  - `Focused & Filter Selected`: Border luar `2 dp #174C3C`, ikon cari `#8B2028`, segmen filter aktif `#F6E6E7` dengan ikon & label `#8B2028` (contoh: `Sungai (1)`).

### F. Bottom Navigation Control (`Jelajah`, `Favorit`, `Profil`)
- **Dimensi:** Tinggi bar `68 dp` (lebar penuh `393 dp`), masing-masing tab `~120 × 56 dp` (`>= 48×48 dp`), indikator aktif `56 × 32 dp` (`r=10 dp`).
- **States:**
  - `Selected / Active`: Pil tonal `#F6E6E7`, ikon vektor `#8B2028`, label `Lato Bold 11 sp #8B2028`.
  - `Unselected`: Tanpa latar kotak, ikon garis `#34574A` (`7.8:1` AAA), label `Lato Regular 11 sp #34574A`.

---

## 5. Kesiapan Implementasi Flutter Material 3 (Blueprint Read-Only)

Seluruh kontrol di atas dipetakan langsung ke widget standar Flutter SDK tanpa package eksternal:
- **Primary Button:** `FilledButton.icon` dengan `minimumSize: Size.fromHeight(48)`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))`, `backgroundColor: Color(0xFF8B2028)`.
- **Secondary Button:** `OutlinedButton.icon` dengan `minimumSize: Size.fromHeight(48)`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))`, `side: BorderSide(color: Color(0xFF174C3C), width: 1.5)`.
- **Tertiary Button:** `TextButton` dengan `minimumSize: Size(48, 48)`, `overlayColor: Color(0xFFF5E4E3)`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))`.
- **Icon Button:** `IconButton.outlined` / `SizedBox(width: 48, height: 48)` dengan `RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))` dan `isSelected` untuk sinkronisasi `FavoritProvider`.
- **Bottom Navigation:** `NavigationBar` Material 3 dengan `height: 68`, `backgroundColor: Color(0xFFFFFCF6)`, `indicatorColor: Color(0xFFF6E6E7)`, dan `indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))`.
