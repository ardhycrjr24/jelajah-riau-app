# Spesifikasi Adaptasi UI/UX Flutter Web — Jelajah Riau V4 (Concept B)

**Status:** Design Phase Complete — Visual & Audit Verified (NO Flutter Code Modified)
**Arah Desain:** Hybrid Melayu-Modern · Concept B — *Modern Cultural Atlas* (Adaptasi Lintas Platform Web)
**Master FigCraft:** `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft`
**Halaman FigCraft:**
- `06 Web Adaptation — Concept B (Desktop, Tablet & Mobile Web)` (Page ID `1438` — 13 artboard)
- `07 Android V4 Auth — Concept B (Google Sign-In)` (Page ID `2394` — 2 artboard Android Login & Register)
**Direktori Ekspor PNG (2×):**
- `design/v4-hybrid-melayu/exports/web/` (13 artboard Web)
- `design/v4-hybrid-melayu/exports/auth/` (2 artboard Android Auth V4)

---

## 1. Tujuan & Prinsip Adaptasi

Adaptasi Flutter Web ini **bukan redesign dari nol**, melainkan penerjemahan struktural identitas **Concept B — Modern Cultural Atlas** (Halaman 3 & Halaman 5 master V4, serta hasil implementasi Android V4 termasuk peta interaktif OpenStreetMap dan cuaca aktual OpenWeather) ke tiga kelas layar browser: **Desktop (`1440 px`)**, **Tablet (`768 px`)**, dan **Mobile Web (`390 px`)**.

### Prinsip Preservasi Wajib
1. **Identitas Visual Utuh:** Palet Hybrid Melayu-Modern, tipografi editorial *Playfair Display* + *Lato*, motif *Pucuk Rebung* emas, *Jendela Istana* arch, dan *Maroon Spine* tetap identik dengan Android V4.
2. **Aset Lama Tidak Diubah:** Seluruh 5 halaman Android pada master FigCraft (`Pages 1–5`), 16 ekspor PNG Android (`design/v4-hybrid-melayu/exports/01`–`16`), kode Flutter (`lib/`, `test/`, `web/`), `pubspec.yaml`, dan `BRIEF.md` tidak disentuh pada tahap desain ini.
3. **Kejujuran Kontrak Fitur:**
   - Seluruh 5 fitur wajib akademik P8–P12 tetap terjaga (direktori 12 kabupaten/kota + pencarian *case-insensitive*, autentikasi & validasi form P9, navigasi 3 destinasi + edit profil + logout P10, favorit lokal persisten + Wikipedia + kontak P11, cuaca aktual OpenWeather P12) ditambah fitur **Peta Interaktif OpenStreetMap (`flutter_map`) + Google Maps**.
   - **Data Cuaca Jujur:** Tidak ada angka cuaca fiktif pada desain; seluruh `CuacaCard` menggunakan skema runtime `{suhu}°C · {deskripsi}`, `Kelembapan {n}%`, `Angin {v} m/s`.
   - **Batasan Slot Web Auth:** Elemen **`Lanjutkan dengan Google` / `Daftar dengan Google`** dan **`Lupa password?`** pada artboard Login & Register diberi label eksplisit sebagai **Slot Kesiapan Auth / Web UI/UX** — bukan bagian dari kontrak autentikasi dummy akademik P9 (`admin@jelajahriau.id` / `riau123`).

### Standar Branding Tombol Google Sign-In (Lintas Platform)
- **Aset Resmi:** Menggunakan logo resmi Google **"G" empat warna** (`#4285F4` Biru, `#EA4335` Merah, `#FBBC05` Kuning, `#34A853` Hijau) dari sumber resmi Google (`gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg`), disimpan pada `design/v4-hybrid-melayu/assets/google-g-official.svg` dan raster transparan simetris `256×256 px` `design/v4-hybrid-melayu/assets/google-g-official.png`.
- **Larangan Ikon Keliru:** Dilarang menggunakan ikon Chrome, ikon browser, globe, atau huruf `"G"` monokrom sebagai pengganti logo resmi Google.
- **Spesifikasi Komponen Tombol:**
  - Permukaan: Putih bersih `#FFFFFF`, border tipis `1 px #D4C5B1` (mengikuti *Hairline Rule* Design System V4), `cornerRadius: 10 px`.
  - Tinggi target: `48 px` (standar Login/Register Desktop, Tablet Login, Mobile Web, Android) / `44 px` (Register compact Tablet).
  - Tata letak: Horizontal terpusat, logo resmi Google `20 × 20 px` di sebelah kiri label dengan `gap: 12 px`.
  - Tipografi label: `Lato Bold 14 sp`, warna `#332A25` (kontras `14.2:1` pada `#FFFFFF`, lulus WCAG AAA).
  - Copy standar lintas platform: **`Lanjutkan dengan Google`** pada seluruh layar Login dan **`Daftar dengan Google`** pada seluruh layar Register.

---

## 2. Sistem Breakpoint & Navigasi Adaptif

| Kelas Viewport | Lebar Target | Max Container | Pola Navigasi Utama | Grid Direktori | Layout Detail |
|---|---|---|---|---|---|
| **Mobile Web** | `< 600 px` (desain: `390 px`) | Full width (`16 px` padding) | Bottom `NavigationBar` (`68 px`, 3 tab) + mobile browser HTTPS bar | 1 kolom (hero + sorotan 2-up + list) | 1 kolom vertikal (Identik Android Concept B) |
| **Tablet** | `600–1023 px` (desain: `768 px`) | `680 px` di kanan `NavigationRail` | `NavigationRail` kiri (`88 px`, 3 tab + crest) + Canopy bar | 2 kolom seimbang | Hero 2 kolom (foto + identitas/cuaca), peta & monograf lebar penuh |
| **Desktop** | `≥ 1024 px` (desain: `1440 px`) | `1200 px` terpusat di atas Ivory `#F4EBDD` | Top Editorial Canopy Bar (`#174C3C` + `8 px` `#D6A84B`, 3 tab pill `#8B2028`) | 3 koridor geografis (2–3 kolom kartu) | 2 kolom editorial (`536 px` kiri foto/info/cuaca + `632 px` kanan peta/monograf/aksi) |

---

## 3. Token Visual Concept B (Konsisten Lintas Platform)

| Kategori | Token | Nilai | Penggunaan Khusus Web |
|---|---|---|---|
| **Primary** | Marun Melayu | `#8B2028` | Primary CTA, active nav pill Desktop, maroon spine monograf, indikator terpilih |
| **Secondary** | Hijau Tua Melayu | `#174C3C` | Top Editorial Canopy Bar, heritage split panel Login/Register, `CuacaCard`, outline tombol sekunder |
| **Deep Surface** | Hijau Tua Dalam | `#103A2D` | Pill metadata di atas Canopy (`12 Wilayah`, user session chip), teks kontras tinggi di atas emas |
| **Accent** | Emas Songket | `#D6A84B` | Frieze *Pucuk Rebung* `8 px`, bingkai arch `1.5–2 px`, rule pemisah tipis (**dilarang untuk teks kecil di latar terang**) |
| **Background** | Ivory | `#F4EBDD` | Latar kanvas utama browser (di luar & dalam container `1200 px`) |
| **Surface** | Warm White | `#FFFCF6` | Permukaan kartu direktori, kartu form auth, `NavigationRail`, `LokasiPetaCard` |
| **Text Primary** | Cokelat Arang | `#332A25` | Judul editorial, isi monograf, nilai input |
| **Text Secondary** | Muted Brown AA | `#62564D` | Subjudul, metadata ibu kota, atribusi foto & OSM (lulus kontras WCAG AA) |
| **Border** | Hairline Rule | `#D4C5B1` | Garis tepi kartu, divider form, batas rail |
| **Error** | Semantic Error | `#9E2A2B` | Validasi form gagal (`#FDF4F4` surface tint) |
| **Tipografi** | Editorial / UI | `Playfair Display` & `Lato` | 0 missing fonts; semua padding & gap mematuhi grid `4 px` |

---

## 4. Spesifikasi Layar per Breakpoint (15 Artboard: 13 Web + 2 Android V4 Auth)

### A. Desktop — `1440 px` (6 Artboard)

1. **`01 Desktop 1440 — Homepage / Jelajah`** (`01-web-desktop-1440-home.png`, `2880×3260 px @2x`)
   - **Top Editorial Canopy Bar:** Brand crest + wordmark di kiri, 3 tab navigasi (`Jelajah` aktif `#8B2028`, `Favorit (3)`, `Profil`) di tengah, pill `12 Wilayah` dan chip sesi `admin@jelajahriau.id` di kanan, diikuti pita emas `8 px`.
   - **Search & Filter Row:** Kolom pencarian `48 px` di kiri (`Cari kabupaten atau kota di Provinsi Riau...`) dan 4 filter koridor di kanan (`Semua (12)`, `I · Pesisir (4)`, `II · Sungai (5)`, `III · Hulu (3)`).
   - **Editorial Hero & Sorotan:** Layout asimetris — kiri menampilkan arch *Lengkung Serambi* **Kabupaten Siak** + metadata & link `Buka lembar atlas →`; kanan menampilkan Sorotan Budaya (**Kuantan Singingi — Pacu Jalur** dengan maroon spine, **Bengkalis**, dan tile marun **Kota Pekanbaru**).
   - **Direktori 3 Koridor (12 Wilayah Lengkap):** Seluruh 12 kabupaten/kota Riau tampil dengan foto autentik lokal dari `assets/images/` (Koridor I: 4 wilayah 2×2; Koridor II: 5 wilayah grid 3+2; Koridor III: 3 wilayah 3-kolom), ditutup footer 3 baris resmi.

2. **`02 Desktop 1440 — Detail Kabupaten Siak`** (`02-web-desktop-1440-detail-siak.png`, `2880×2028 px @2x`)
   - **Breadcrumb & Aksi Atas:** Tombol `← Kembali ke Jelajah`, breadcrumb `Jelajah / Koridor II · Aliran Sungai Besar / Kabupaten Siak`, dan tombol toggle `♥ Tersimpan di Favorit` (`#F6E6E7` / `#8B2028`).
   - **Kolom Kiri (`536 px`):** Foto *Jendela Istana* (`siak-istana-sri-indrapura.jpg`), atribusi 2 baris tanpa label `"Foto:"`, judul `Kabupaten Siak`, dua stempel metadata (`Ibu Kota: Siak Sri Indrapura`, `Koordinat: 0.8000, 102.0500`), dan `CuacaCard` Hijau Tua (`{suhu}°C · {deskripsi}`).
   - **Kolom Kanan (`632 px`):** `LokasiPetaCard` **OpenStreetMap** dengan kontrol `+`, `-`, recenter, badge koordinat, atribusi OSM, dan tombol `Buka di Google Maps (0.8000, 102.0500) ↗`; diikuti **Monograf Tentang Wilayah** bermaroon spine serta tombol sejajar `Baca di Wikipedia ↗` (Primary `#8B2028`) dan `Telepon / Salin Nomor` (Secondary `#174C3C` dengan disclaimer nomor contoh latihan `081234567890`).

3. **`03 Desktop 1440 — Login`** (`03-web-desktop-1440-login.png`, `2880×1920 px @2x`)
   - **Asymmetric Split (`600 px` + `840 px`):** Panel kiri Hijau Tua menampilkan crest, identitas *Jelajah Riau*, arch foto *Pantai Pesona Pulau Rupat*, dan pita emas bawah; panel kanan Ivory menengahkan kartu form `448 px` (`Email`, `Password`, `Lupa password?`, Primary `Masuk`, tombol putih `#FFFFFF` + border `#D4C5B1` dengan logo resmi Google 4 warna + **`Lanjutkan dengan Google`**, tautan `Daftar sekarang`) + panel referensi **State Validasi Error & Loading (`1 detik`)**.

4. **`04 Desktop 1440 — Register`** (`04-web-desktop-1440-register.png`, `2880×1920 px @2x`)
   - **Asymmetric Split (`600 px` + `840 px`):** Panel kiri Hijau Tua dengan arch *Istana Asserayah Hasyimiah* dan credit footer; panel kanan menengahkan kartu pendaftaran `504 px` (`Nama Lengkap ≥ 3 karakter`, `Alamat Email`, baris 2-kolom `Password ≥ 6 karakter` & `Konfirmasi Password` dengan contoh state validasi merah `Konfirmasi password belum cocok`, CTA `Daftar Sekarang`, tombol putih `#FFFFFF` + border `#D4C5B1` dengan logo resmi Google 4 warna + **`Daftar dengan Google`**, tautan `Masuk ke Jelajah Riau`) + kartu catatan kontrak P9.

5. **`05 Desktop 1440 — Favorit`** (`05-web-desktop-1440-favorit.png`, `2880×1914 px @2x`)
   - **Header & Status:** Overline `KOLEKSI TERSIMPAN · LOKAL BROWSER (INDEXEDDB)`, badge `3 dari 12 Wilayah Tersimpan`, tombol `Jelajahi Semua Wilayah`.
   - **Grid 3 Kolom:** Kartu bergambar arch untuk `Kabupaten Siak`, `Kabupaten Bengkalis`, dan `Kabupaten Kepulauan Meranti` dengan pill `♥ Tersimpan` dan tautan `Buka Lembar →`.
   - **Referensi Empty State:** Panel bawah mendokumentasikan tampilan saat favorit kosong (`Belum ada favorit` + Primary CTA `Jelajahi 12 Wilayah`).

6. **`06 Desktop 1440 — Profil`** (`06-web-desktop-1440-profil.png`, `2880×1902 px @2x`)
   - **Workspace 2 Kolom Asimetris (`400 px` + `768 px`):**
     - Kiri: Kartu identitas dengan header Hijau Tua, avatar inisial `AP` bermaroon + cincin emas, statistik `3 Wilayah Favorit` & `12 Atlas Riau`, catatan penyimpanan lokal Web, tombol outlined `Keluar dari Akun`, dan blok kredit developer (`Developer · @ardhycrjr24 · By Anak Terubuk Dev`).
     - Kanan: Kartu **Edit Nama Profil** (input `Nama Tampilan`, tombol `Simpan Perubahan` & `Batal`, preview **Branded Toast** `#174C3C` dengan badge cek emas `Nama berhasil diperbarui`) + panel referensi **Dialog Konfirmasi Logout** yang menegaskan bahwa data favorit lokal tidak dihapus saat logout.

---

### B. Tablet — `768 px` (3 Artboard)

7. **`07 Tablet 768 — Homepage / Jelajah`** (`07-web-tablet-768-home.png`, `1536×2196 px @2x`)
   - `NavigationRail` `88 px` di sisi kiri (crest + 3 tab dengan indikator pill `#F6E6E7` / `#8B2028`), sisi kanan `680 px` memuat Canopy Hijau Tua + pencarian + Hero Siak horizontal + Sorotan 2-kolom + Direktori 2-kolom.
8. **`08 Tablet 768 — Detail Kabupaten Siak`** (`08-web-tablet-768-detail-siak.png`, `1536×2168 px @2x`)
   - `NavigationRail` `88 px` tetap konsisten; konten kanan memuat top action bar, spread foto arch + metadata + `CuacaCard`, `LokasiPetaCard` OpenStreetMap lebar penuh, monograf maroon spine, dan dua tombol aksi 50%/50%.
9. **`09 Tablet 768 — Login & Register`** (`09-web-tablet-768-auth.png`, `1536×2058 px @2x`)
   - Banner Hijau Tua atas + pita emas + switcher `Masuk (Login) | Daftar (Register)` di atas kartu terpusat `504 px` beserta referensi kartu Register di bawahnya. Kedua kartu menggunakan tombol putih `#FFFFFF` + border `#D4C5B1` dengan logo resmi Google 4 warna (`Lanjutkan dengan Google` pada Login dan `Daftar dengan Google` pada Register).

---

### C. Mobile Web — `390 px` (4 Artboard)

10. **`10 Mobile Web 390 — Homepage / Jelajah`** (`10-web-mobile-390-home.png`, `780×1884 px @2x`)
    - Mempertahankan struktur Concept B Android secara penuh dengan penyesuaian browser: bar HTTPS ringan (`🔒 jelajahriau.id/jelajah`) di atas Canopy, Hero arch Siak, Sorotan Kuansing + 2-up tile Bengkalis & Pekanbaru, serta `NavigationBar` bawah `68 px` (3 tab).
11. **`11 Mobile Web 390 — Detail Kabupaten Siak`** (`11-web-mobile-390-detail-siak.png`, `780×2452 px @2x`)
    - Bar HTTPS (`🔒 jelajahriau.id/wilayah/siak`) + top bar Detail + *Jendela Istana* arch + atribusi 2 baris + metadata + `CuacaCard` Hijau Tua + `LokasiPetaCard` OpenStreetMap + monograf + tombol vertikal `Baca di Wikipedia ↗` & `Telepon / Salin Nomor`.
12. **`12 Mobile Web 390 — Login`** (`12-web-mobile-390-login.png`, `780×1552 px @2x`)
    - Bar HTTPS (`🔒 jelajahriau.id/login`) + header Hijau Tua Concept B (crest + wordmark + pita emas `8 px`) + kartu Login Ivory/Warm White lengkap dengan tombol putih **`Lanjutkan dengan Google`** menggunakan logo resmi Google 4 warna (`20×20 px`).
13. **`13 Mobile Web 390 — Register`** (`13-web-mobile-390-register.png`, `780×1460 px @2x`)
    - Bar HTTPS (`🔒 jelajahriau.id/daftar`) + top bar `← Masuk` / `Daftar Akun` + pita emas `8 px` + kartu pendaftaran lengkap dengan tombol putih **`Daftar dengan Google`** menggunakan logo resmi Google 4 warna (`20×20 px`).

---

### D. Android V4 — `393 px` (2 Artboard Auth pada Halaman `07 Android V4 Auth`)

14. **`14 Android 393 — Login (Concept B)`** (`exports/auth/14-android-393-login.png`, `786×1568 px @2x`)
    - Status bar Android + Canopy crest Hijau Tua + pita emas `8 px` + form Login Concept B + tombol putih `#FFFFFF` dengan border `#D4C5B1` dan logo resmi Google 4 warna di kiri label **`Lanjutkan dengan Google`** + developer credit & gesture bar.
15. **`15 Android 393 — Register (Concept B)`** (`exports/auth/15-android-393-register.png`, `786×1476 px @2x`)
    - Status bar Android + AppBar Hijau Tua (`←` / `Daftar Akun`) + pita emas `8 px` + form Register Concept B + tombol putih `#FFFFFF` dengan border `#D4C5B1` dan logo resmi Google 4 warna di kiri label **`Daftar dengan Google`** + gesture bar.

---

## 5. Adaptasi Interaksi Khusus Browser (Handoff Flutter Web)

- **Hover & Focus Ring:** Semua tombol, kartu direktori, link breadcrumb, dan tab navigasi wajib menyediakan `MouseRegion` cursor pointer dan focus outline `#174C3C` (`2 px`) untuk navigasi keyboard (`Tab` / `Shift+Tab`).
- **Aksi `tel:` pada Desktop Browser:** Pada perangkat desktop yang umumnya tidak memiliki dialer telepon, tombol `Telepon / Salin Nomor` tetap mencoba membuka URI `tel:081234567890` atau menyediakan fallback **Salin ke Clipboard** (`Clipboard.setData`) + SnackBar konfirmasi nomor tersalin.
- **Persistence Web:** Pada tahap implementasi Flutter Web nanti, penyimpanan favorit dan nama profil perlu abstraksi repository (`SQLite` pada Android, `IndexedDB` / `localStorage` pada Web) sesuai temuan *Audit Kesiapan Flutter Web*.
- **Peta OpenStreetMap:** Tetap menggunakan `flutter_map` + atribusi `© OpenStreetMap contributors` yang dapat diklik serta tombol `Buka di Google Maps` (membuka tab baru pada browser via `url_launcher`).

---

## 6. Hasil Audit Kualitas FigCraft & Daftar Ekspor

Hasil `design.audit` (`scope: "page"`) pada halaman **`06 Web Adaptation`** (`Page 1438`) dan **`07 Android V4 Auth`** (`Page 2394`):

| Kategori Pemeriksaan | Page 06 (Web — 13 Artboard) | Page 07 (Android Auth — 2 Artboard) | Status |
|---|---|---|---|
| Missing Fonts (`text.missingFonts`) | `0` | `0` | **PASS** |
| High Severity (`layout.clipped`, `color.contrast`) | `0` | `0` | **PASS** |
| Off-Grid Spacing (`spacing.off-grid`, grid `4 px`) | `0` | `0` | **PASS** |
| Off-Scale Corner Radii (`radius.off-scale`) | `0` | `0` | **PASS** |
| Audit Ikon Google (Chrome / browser / monokrom tersisa) | `0` (seluruhnya logo resmi Google 4 warna) | `0` (seluruhnya logo resmi Google 4 warna) | **PASS** |
| Medium Severity (`type.sizes`) | `1` (3 kelas viewport pada 1 halaman) | `1` (6 ukuran tipografi standar) | **INFO** |

### Daftar 15 Berkas PNG (2×) — Web & Android Auth

| No | Nama Berkas | Dimensi (2×) | Artboard |
|---|---|---|---|
| 1 | `exports/web/01-web-desktop-1440-home.png` | `2880 × 3260 px` | Desktop `1440` — Homepage / Jelajah |
| 2 | `exports/web/02-web-desktop-1440-detail-siak.png` | `2880 × 2028 px` | Desktop `1440` — Detail Kabupaten Siak |
| 3 | `exports/web/03-web-desktop-1440-login.png` | `2880 × 1920 px` | Desktop `1440` — Login (`Lanjutkan dengan Google`) |
| 4 | `exports/web/04-web-desktop-1440-register.png` | `2880 × 1920 px` | Desktop `1440` — Register (`Daftar dengan Google`) |
| 5 | `exports/web/05-web-desktop-1440-favorit.png` | `2880 × 1914 px` | Desktop `1440` — Favorit |
| 6 | `exports/web/06-web-desktop-1440-profil.png` | `2880 × 1902 px` | Desktop `1440` — Profil |
| 7 | `exports/web/07-web-tablet-768-home.png` | `1536 × 2196 px` | Tablet `768` — Homepage / Jelajah |
| 8 | `exports/web/08-web-tablet-768-detail-siak.png` | `1536 × 2168 px` | Tablet `768` — Detail Kabupaten Siak |
| 9 | `exports/web/09-web-tablet-768-auth.png` | `1536 × 2058 px` | Tablet `768` — Login & Register (Google 4 warna) |
| 10 | `exports/web/10-web-mobile-390-home.png` | `780 × 1884 px` | Mobile Web `390` — Homepage / Jelajah |
| 11 | `exports/web/11-web-mobile-390-detail-siak.png` | `780 × 2452 px` | Mobile Web `390` — Detail Kabupaten Siak |
| 12 | `exports/web/12-web-mobile-390-login.png` | `780 × 1552 px` | Mobile Web `390` — Login (`Lanjutkan dengan Google`) |
| 13 | `exports/web/13-web-mobile-390-register.png` | `780 × 1460 px` | Mobile Web `390` — Register (`Daftar dengan Google`) |
| 14 | `exports/auth/14-android-393-login.png` | `786 × 1568 px` | Android `393` — Login (`Lanjutkan dengan Google`) |
| 15 | `exports/auth/15-android-393-register.png` | `786 × 1476 px` | Android `393` — Register (`Daftar dengan Google`) |
