# Jelajah Riau — Natural Riau Stage 1 Prototype & Developer Handoff

**Master FigCraft:** `design/v3-natural-riau/jelajah-riau-natural-riau.figcraft`
**Folder Ekspor 2× PNG:** `design/v3-natural-riau/exports/`
**Status Tahap:** **Stage 1 Complete (Foundations + Home Discovery + Destination Detail)**
**Stage 2 (Favorites, Profile, Edit Profile, Login, Registration):** **Menunggu Persetujuan Review Stage 1**

---

## 1. Struktur Halaman FigCraft & Daftar Ekspor Stage 1

| Halaman FigCraft | Frame / Deliverable | Dimensi Desain (`dp`) | Ekspor 2× PNG (`design/v3-natural-riau/exports/`) |
| --- | --- | :---: | --- |
| `01 Foundations — Natural Riau` | `01 — Foundations · Natural Riau (Stage 1)` | `1360 × 1599` | `01-foundations-natural-riau.png` (`2720 × 3198 px`) |
| `02 Components & States` | `02 — Components & States · Natural Riau (Stage 1)` | `1360 × 1041` | `02-components-and-states.png` (`2720 × 2082 px`) |
| `03 Stage 1 — Home Discovery` | `01 — Home Default` | `393 × 852` | `03-home-default.png` (`786 × 1704 px`) |
| `03 Stage 1 — Home Discovery` | `02 — Home Directory · Regions 4–12` | `393 × 1284` | `04-home-directory-all-12.png` (`786 × 2568 px`) |
| `03 Stage 1 — Home Discovery` | `03 — Home Search Results ("kam")` | `393 × 852` | `05-home-search-results.png` (`786 × 1704 px`) |
| `03 Stage 1 — Home Discovery` | `04 — Home Search Empty ("xyz")` | `393 × 852` | `06-home-search-empty.png` (`786 × 1704 px`) |
| `04 Stage 1 — Destination Detail` | `01 — Detail Siak · Full Editorial` | `393 × 1122` | `07-detail-siak-full.png` (`786 × 2245 px`) |
| `04 Stage 1 — Destination Detail` | `02 — Detail Bengkalis · Weather Loading` | `393 × 852` | `08-detail-bengkalis-weather-loading.png` (`786 × 1704 px`) |
| `04 Stage 1 — Destination Detail` | `03 — Detail Meranti · Weather Error & Retry` | `393 × 852` | `09-detail-meranti-weather-error.png` (`786 × 1704 px`) |

**Hasil Audit Otomatis FigCraft:**
- `file.fontReport`: `0` missing fonts (`Playfair Display` & `Lato`).
- `design.audit (minSeverity: "high", scope: "document")`: **`0` high findings (`score: 100.0`, 698 nodes)** — seluruh kontras WCAG AA, batas clip, dan ukuran minimum teks (`≥ 11 px`) terpenuhi.

---

## 2. Component Inventory & Layout Measurements (Flutter-Ready)

| Komponen | Spesifikasi Ukuran & Spacing | Token Warna & Bentuk | State Terdesain |
| --- | --- | --- | --- |
| **Masthead Home** | Margin horizontal `20 dp`, jarak antar-blok `12 dp`, chip jumlah wilayah padding `7 × 12 dp` | `#1C2420`, `#244B3C`, chip `#D5E3DB` / `#EAE1D0` (`999 dp`) | Default (`12 Wilayah`), Filtered (`1 Wilayah`), Empty (`0 Wilayah`) |
| **Search Field** | Tinggi `48 dp`, padding horizontal `16 dp`, ikon `17 dp`, tombol clear `28 × 28 dp` (area sentuh `48 × 48 dp`) | Default `#EAE1D0` / stroke `#DFD6C5`; Active `#FCF9F2` / stroke `1.5 px #244B3C` (`999 dp`) | Default, Focused, Filled + Clear `✕` |
| **Featured Hero Card** | Lebar `fill` (`353 dp`), tinggi `202 dp`, scrim gelap bawah `136 dp`, tombol panah `36 × 36 dp` | Foto autentik `BoxFit.cover`, tag `#F5F1E8EB`, scrim `#1C242000 → #1C2420DB` (`22 dp`) | Default (tap → Detail Siak); sembunyi saat search aktif |
| **Editorial Lead Card (Wide)** | Tinggi `106–112 dp`, foto `112–116 dp` kiri/kanan, padding teks `10 × 14 dp` | Surface `#FCF9F2`, stroke `1 px #DFD6C5`, shadow lembut (`16 dp`) | Normal & hasil pencarian |
| **Editorial Grid Pair (2-Col)** | 2 kolom `gap: 12 dp`, tinggi `190 dp`, foto atas `100 dp`, padding bawah `9 × 12 dp` | Surface `#FCF9F2`, stroke `1 px #DFD6C5` (`16 dp`) | Digunakan berpasangan agar ritme direktori 12 wilayah tidak monoton |
| **Detail Hero Media** | Full-bleed `393 × 270–300 dp`, tombol melayang Back & Favorit `48 × 48 dp` pada `(16, 44)` & `(329, 44)` | Scrim atas `#1C242085 → 00`, scrim bawah `#1C242000 → E0`, atribusi 2 baris tanpa label `"Foto:"` | Unselected (`#FCF9F2EB` outline heart) & Selected (`#FCF9F2F2` + `#B8795B` heart) |
| **Key Info Panel** | Padding baris `12–14 × 16 dp`, kotak ikon `38–40 dp` (`12 dp`), divider `1 px #DFD6C5` | `#FCF9F2` (`16 dp`), ikon `#244B3C` dalam `#D5E3DB` | Ibu Kota & Koordinat Geografis |
| **Weather Panel (`CuacaCard`)** | Padding `16–18 dp`, ikon cuaca `50 × 50 dp` (`14 dp`), 2 pil metrik `gap: 10 dp` (`8 dp`) | Loading/Success `#FCF9F2`; Error `#FCF6F4` + stroke `#EBCBC4` + CTA `Coba lagi` `44 dp` pill | Loading, Success Schema (tanpa data palsu), Error + Retry |
| **Primary / Secondary CTAs** | Tinggi `50 dp` (`min 48 dp`), lebar penuh di Detail | Primary `#244B3C` / `#FBF9F4`; Secondary `#FCF9F2` / stroke `1.5 px #244B3C` (`999 dp`) | Default, Pressed, Disabled (`#EAE1D0`) |
| **Empty Search State** | Ikon dalam lingkaran `68 × 68 dp` (`#D5E3DB`), CTA `Reset pencarian` tinggi `48 dp` | Judul wajib **`"Tidak ditemukan"`** (`Playfair Display Bold 22 px`) | Ditampilkan saat hasil pencarian `0` |
| **Branded Toast (`SnackBar`)** | Compact floating `maxWidth: 320 dp`, padding `12 × 18 dp`, durasi `2,5 dtk` | Success `#244B3C` + `check_circle`; Error `#A9382B`; radius `24 dp` | Melayang di atas `NavigationBar` tanpa mengganggu navigasi |
| **Bottom Navigation Bar** | 3 tab: `Jelajah`, `Favorit`, `Profil`, pill aktif `60 × 30 dp` (`#D5E3DB`), top hairline `1 px #DFD6C5` | Surface `#EAE1D0`, aktif `#1C2420` Bold, non-aktif `#4F5E56` Regular | Tab 1 (`Jelajah`) aktif pada Stage 1 |

---

## 3. Interaction, Motion & Reduced-Motion Specification

Prototype interaktif telah dihubungkan pada FigCraft (Flow `Stage 1 — Home Discovery Flow` & `Stage 1 — Destination Detail Flow`):

1. **Search Input & Reset:** Fokus pada search menyembunyikan Featured Hero (*Hero Search Recovery*) dengan transisi `dissolve` `220 ms easeOut`; mengetik menyaring `nama` secara *case-insensitive* (`setState`); mengetuk `✕`, `Reset`, atau `Reset pencarian` membersihkan kueri, melepaskan fokus, dan memulihkan Hero serta seluruh 12 wilayah.
2. **Destination Selection & Back Navigation:** Mengetuk Hero atau kartu wilayah membuka `DetailScreen` dengan `MaterialPageRoute` (`Navigator.push`); tombol Back (`48 × 48 dp`) kembali ke Home sambil mempertahankan posisi gulir dan kueri pencarian (via `IndexedStack`).
3. **Favorite Toggle (P11):** Mengetuk ikon hati (`48 × 48 dp`) memicu `FavoritProvider.toggle(id)` ke SQLite (`jelajah_riau.db`) dengan guard anti-tap-ganda; warna berubah halus dari outline charcoal ke terracotta `#B8795B` hanya setelah database berhasil.
4. **Weather Retry (P12):** Mengetuk `Coba lagi` pada error state mengganti `Future<Cuaca>` dalam `setState` dan beralih ke loading state (`dissolve` `200 ms`) tanpa memuat ulang widget induk.
5. **Scroll Behavior:** Menggunakan `NoOverscrollScrollBehavior` (tanpa efek stretch Android) dengan gulir vertikal mulus (`ListView.builder` di Home, `SingleChildScrollView` di Detail) sehingga `NavigationBar` tidak menutupi konten.
6. **Reduced Motion:** Ketika `MediaQuery.disableAnimationsOf(context)` aktif di Flutter, seluruh transisi animasi durasi `200–240 ms` disederhanakan menjadi pergantian status instan tanpa pergerakan spasial, namun tetap mempertahankan seluruh perubahan warna, ikon, dan umpan balik semantik.

---

## 4. Authentic Riau Photography & License Attribution (12/12 Regions Covered)

Seluruh 12 kabupaten/kota memakai foto dokumentasi asli Riau yang terverifikasi pada [PHOTO_ASSET_CREDITS.md](file:///Users/ardhycrjr24/Documents/jelajah-riau-app/docs/design/v2.1/PHOTO_ASSET_CREDITS.md) (`assets/images/`):

| ID | Wilayah | Ibu Kota | Foto Terverifikasi | Kredit Fotografer & Lisensi (Wajib di Detail) |
| :-: | --- | --- | --- | --- |
| 1 | Kota Pekanbaru | Pekanbaru | `pekanbaru-anjung-seni-idrus-tintin.jpg` | Anjung Seni Idrus Tintin · D.W. Fisher-Freberg · CC BY-SA 3.0 |
| 2 | Kota Dumai | Dumai | `dumai-bandar-bakau.jpg` | Bandar Bakau Dumai · Diana Wahyuni · CC BY-SA 4.0 |
| 3 | Kabupaten Bengkalis | Bengkalis | `bengkalis-rumah-melayu.jpg` | Rumah Tradisional Melayu Bengkalis · T. A. Devonny · CC BY-SA 4.0 |
| 4 | Kabupaten Siak | Siak Sri Indrapura | `siak-istana-sri-indrapura.jpg` | Istana Siak Sri Indrapura · Wagino 20100516 · CC BY-SA 3.0 |
| 5 | Kabupaten Kampar | Bangkinang | `kampar-candi-muara-takus.jpg` | Candi Muara Takus · Taufik Hadris · CC BY 4.0 |
| 6 | Kabupaten Pelalawan | Pangkalan Kerinci | `pelalawan-tesso-nilo.jpg` | Taman Nasional Tesso Nilo · Afrianto silalahi · CC BY-SA 4.0 |
| 7 | Kabupaten Rokan Hilir | Bagansiapiapi | `rokan-hilir-bakar-tongkang.jpg` | Festival Bakar Tongkang · Agustinuselwan · CC BY-SA 4.0 |
| 8 | Kabupaten Rokan Hulu | Pasir Pengaraian | `rokan-hulu-masjid-agung-madani.jpg` | Masjid Agung Madani Islamic Centre · Syurida · CC0 1.0 |
| 9 | Kabupaten Kuantan Singingi | Teluk Kuantan | `kuantan-singingi-pacu-jalur.jpg` | Festival Pacu Jalur · Nocomentapapun · CC BY-SA 4.0 |
| 10 | Kabupaten Indragiri Hulu | Rengat | `indragiri-hulu-bukit-tiga-puluh.jpg` | Taman Nasional Bukit Tiga Puluh · Ipongk 99 · CC BY-SA 4.0 |
| 11 | Kabupaten Indragiri Hilir | Tembilahan | `indragiri-hilir-menongkah.jpg` | Tradisi Menongkah Suku Duanu · Photo lepas / Afrianto silalahi · CC BY-SA 4.0 |
| 12 | Kabupaten Kepulauan Meranti | Selatpanjang | `kepulauan-meranti-pulang-merawai.jpg` | Laut Senja Pulang Merawai · Megat Kalti Takwa · CC BY-SA 4.0 |

**Kepatuhan Kejujuran Data:** Tidak ada angka cuaca palsu, rating bintang, jumlah pengunjung, maupun statistik destinasi yang dikarang.

---

## 5. Follow-Up Direction for Stage 2 (Menunggu Persetujuan Stage 1)

Setelah Stage 1 disetujui, bahasa visual **Natural Riau** yang sama akan diperluas pada 5 layar lanjutan tanpa mengubah kontrak P9–P11:
1. **Favorites (`FavoritScreen`):** Memakai ulang `Editorial Lead Card`, empty state `"Belum ada favorit"` dengan aksen terracotta halus, loading & error retry `FavoritProvider`.
2. **Profile (`ProfilScreen`):** Avatar tonal Forest/Sage, kartu identitas Soft Paper `#FCF9F2`, CTA pill Forest `Edit Nama`, CTA sekunder Earthy Red `Keluar` + dialog konfirmasi, dan branded toast `"Nama berhasil diperbarui"`.
3. **Edit Profile (`EditProfilScreen`):** Form tunggal `TextFormField` dengan border fokus `#244B3C` & pesan validasi inline `validateNama`.
4. **Login (`LoginScreen`):** Komposisi editorial tenang di kanvas Ivory `#F5F1E8`, kredensial demo P9, loading state, validasi, dan SnackBar error.
5. **Registration (`RegisterScreen`):** 4 field dengan validator reusable `validators.dart`, simulasi registrasi P9, dan SnackBar `"Registrasi berhasil (simulasi)"`.
