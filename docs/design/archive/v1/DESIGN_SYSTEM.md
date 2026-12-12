# Design System — Jelajah Riau

Dokumen ini mendefinisikan sistem desain UI/UX resmi proyek **Jelajah Riau** yang disusun di FigCraft ([`design/final/jelajah-riau.figcraft`](../../design/final/jelajah-riau.figcraft)) untuk diimplementasikan secara langsung dengan widget bawaan **Flutter Material 3** tanpa package UI eksternal.

---

## 1. Arah Visual & Prinsip Desain

- **Nama Aplikasi:** Jelajah Riau
- **Gaya Visual:** **Premium Tourism** — permukaan bersih bernuansa *mint-tinted surface* (`#F4FBF8`), kontras tipografi tinggi, kartu bertepi halus, serta aksen *teal* tropis yang selaras dengan identitas alam dan budaya Melayu Riau.
- **Fondasi Komponen:** Flutter Material 3 (`useMaterial3: true`).
- **Seed Warna Wajib:** `ColorScheme.fromSeed(seedColor: Colors.teal)` (`#009688`).
- **Target Perangkat:** Ponsel Android — kanvas acuan **Android Compact (`412 × 917 dp`)**.
- **Bahasa Antarmuka:** 100% Bahasa Indonesia.
- **Batasan Implementasi:** Seluruh komponen, font (`Roboto`), dan ikon (`Icons.*`) menggunakan bawaan Flutter SDK tanpa tambahan package UI eksternal (mematuhi `BRIEF.md`).

Referensi papan visual:
- [`design/exports/00-foundations.png`](../../design/exports/00-foundations.png)
- [`design/exports/00-components.png`](../../design/exports/00-components.png)

---

## 2. Palet Warna (Color Tokens)

Seluruh nilai warna di bawah dihitung eksak dari algoritma Material 3 `SchemeTonalSpot(0xFF009688)` (`material_color_utilities` yang dipakai Flutter untuk `ColorScheme.fromSeed(seedColor: Colors.teal)`) dan disimpan dalam koleksi variabel FigCraft **`ColorScheme M3 Teal`** (`VariableCollectionId:1`, mode `Light` & `Dark`).

| Token FigCraft | Peran Flutter (`ColorScheme`) | Light Mode | Dark Mode | Penggunaan Utama |
| :--- | :--- | :---: | :---: | :--- |
| `color/primary` | `primary` | `#006A60` | `#82D5C8` | Tombol utama (`FilledButton`), fokus input, tautan aksi, ikon aktif |
| `color/onPrimary` | `onPrimary` | `#FFFFFF` | `#003731` | Teks & ikon di atas permukaan `primary` |
| `color/primaryContainer` | `primaryContainer` | `#9EF2E4` | `#005048` | Banner header Detail, `CircleAvatar` wilayah & profil, emblem brand |
| `color/onPrimaryContainer` | `onPrimaryContainer` | `#005048` | `#9EF2E4` | Judul & ikon di atas `primaryContainer` |
| `color/secondary` | `secondary` | `#4A635F` | `#B1CCC6` | Ikon sekunder (`chevron_right`, empty state) |
| `color/secondaryContainer` | `secondaryContainer` | `#CCE8E2` | `#334B47` | Indikator pil aktif `NavigationBar`, badge jumlah wilayah |
| `color/onSecondaryContainer` | `onSecondaryContainer` | `#334B47` | `#CCE8E2` | Teks/ikon di atas `secondaryContainer` |
| `color/tertiary` | `tertiary` | `#456179` | `#ADCAE6` | Label aksen cuaca (`CUACA SAAT INI`) |
| `color/tertiaryContainer` | `tertiaryContainer` | `#CCE5FF` | `#2D4961` | Latar lencana ikon cuaca pada `CuacaCard` |
| `color/onTertiaryContainer` | `onTertiaryContainer` | `#2D4961` | `#CCE5FF` | Ikon kondisi cuaca di atas `tertiaryContainer` |
| `color/error` | `error` | `#BA1A1A` | `#FFB4AB` | Validasi form, tombol keluar destruktif, ikon favorit aktif di AppBar |
| `color/onError` | `onError` | `#FFFFFF` | `#690005` | Teks di atas tombol `error` |
| `color/errorContainer` | `errorContainer` | `#FFDAD6` | `#93000A` | Lencana ikon error cuaca & dialog logout |
| `color/onErrorContainer` | `onErrorContainer` | `#93000A` | `#FFDAD6` | Ikon di atas `errorContainer` |
| `color/surface` | `surface` | `#F4FBF8` | `#0E1513` | Latar belakang utama seluruh `Scaffold` |
| `color/surfaceContainerLowest` | `surfaceContainerLowest` | `#FFFFFF` | `#090F0E` | Kartu utama (`Card`, form auth, `KabKotaCard`, `CuacaCard`) |
| `color/surfaceContainerLow` | `surfaceContainerLow` | `#EFF5F2` | `#161D1C` | Input nonaktif (loading), chip metrik cuaca, lencana ikon info |
| `color/surfaceContainer` | `surfaceContainer` | `#E9EFED` | `#1A2120` | Latar `NavigationBar` M3, medali empty state |
| `color/surfaceContainerHigh` | `surfaceContainerHigh` | `#E3EAE7` | `#252B2A` | Latar `AlertDialog` konfirmasi logout, divider halus |
| `color/onSurface` | `onSurface` | `#161D1C` | `#DDE4E1` | Judul utama, isi teks penting, ikon utama |
| `color/onSurfaceVariant` | `onSurfaceVariant` | `#3F4947` | `#BEC9C6` | Subjudul, deskripsi, label tab tidak aktif |
| `color/outline` | `outline` | `#6F7977` | `#899390` | Border input normal, teks placeholder |
| `color/outlineVariant` | `outlineVariant` | `#BEC9C6` | `#3F4947` | Border kartu halus (1 dp), garis pemisah `NavigationBar` |
| `color/inverseSurface` | `inverseSurface` | `#2B3230` | `#DDE4E1` | Latar `SnackBar` pesan error login |
| `color/onInverseSurface` | `onInverseSurface` | `#ECF2EF` | `#2B3230` | Teks di atas `SnackBar` |

> **Aksesibilitas Kontras (WCAG AA):** Seluruh pasangan warna teks utama (`#161D1C` pada `#F4FBF8`/`#FFFFFF`, `#FFFFFF` pada `#006A60`, `#005048` pada `#9EF2E4`, `#BA1A1A` pada `#FFFFFF`) memiliki rasio kontras ≥ 4.5:1 (AA/AAA).

---

## 3. Tipografi (`Roboto` — Material 3)

Aplikasi menggunakan font sistem Android **`Roboto`** (bawaan Flutter di Android, nol asset font eksternal) yang didefinisikan sebagai 10 *Text Styles* (`S:1`–`S:10`) di FigCraft:

| Style FigCraft | Mapping Flutter (`TextTheme`) | Ukuran | Berat | Line Height | Penggunaan |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `M3/Headline Medium` (`S:1`) | `headlineMedium` | `28 sp` | Bold (700) | `34 sp` | Nama aplikasi di Login, suhu utama `CuacaCard` (`29°C`) |
| `M3/Headline Small` (`S:2`) | `headlineSmall` | `24 sp` | Bold (700) | `32 sp` | Judul dialog konfirmasi / nama tampilan Profil |
| `M3/Title Large` (`S:3`) | `titleLarge` | `22 sp` | Medium / Bold | `28 sp` | Judul `AppBar`, judul banner `namaLengkap` di Detail |
| `M3/Title Medium` (`S:4`) | `titleMedium` | `16 sp` | Bold (700) | `22 sp` | Nama wilayah pada `KabKotaCard`, judul bagian kartu |
| `M3/Title Small` (`S:5`) | `titleSmall` | `14 sp` | Bold (700) | `20 sp` | Sub-heading kecil & tombol teks penekanan |
| `M3/Body Large` (`S:6`) | `bodyLarge` | `15–16 sp` | Regular (400) | `22 sp` | Nilai teks dalam `TextFormField` |
| `M3/Body Medium` (`S:7`) | `bodyMedium` | `14 sp` | Regular (400) | `20–21 sp` | Deskripsi kabupaten/kota, isi `AlertDialog`, pesan empty state |
| `M3/Body Small` (`S:10`) | `bodySmall` | `12–13 sp` | Regular (400) | `16–18 sp` | Subjudul `KabKotaCard` (`Jenis • Ibu Kota`), teks validasi error |
| `M3/Label Large` (`S:8`) | `labelLarge` | `14–15 sp` | Medium (500) | `20 sp` | Label tombol `FilledButton`, `OutlinedButton`, `TextButton` |
| `M3/Label Medium` (`S:9`) | `labelMedium` | `11–12 sp` | Medium / Bold | `14–16 sp` | Label tab `NavigationBar`, eyebrow uppercase (`CUACA SAAT INI`), chip |

---

## 4. Spacing, Shape & Elevation

Seluruh ukuran tata letak mengikuti grid kelipatan **4 dp** (tersimpan di koleksi variabel **`Layout & Shape`**, `VariableCollectionId:2`):

### 4.1 Skala Spacing
| Token | Nilai | Penggunaan |
| :--- | :---: | :--- |
| `space/1` | `4 dp` | Jarak ikon–label tab, label–error input |
| `space/2` | `8 dp` | Jarak antar elemen rapat, padding vertikal kecil |
| `space/3` | `12 dp` | Jarak antar `KabKotaCard`, padding baris info |
| `space/4` | `16 dp` | Margin horizontal layar (`EdgeInsets.symmetric(horizontal: 16)`), padding kartu |
| `space/5` | `20 dp` | Padding kartu form Login/Registrasi/Profil, margin horizontal auth |
| `space/6` | `24 dp` | Padding `AlertDialog`, jarak antar bagian besar |
| `space/8` | `32 dp` | Ruang bernapas vertikal hero/empty state |

### 4.2 Border Radius (Shape)
| Token | Nilai | Komponen Flutter |
| :--- | :---: | :--- |
| `radius/sm` | `8 dp` | `SnackBar`, chip metrik cuaca |
| `radius/md` | `12 dp` | `TextFormField` (`OutlineInputBorder`), lencana ikon kecil |
| `radius/lg` | `16 dp` | `KabKotaCard`, `CuacaCard`, Info Card, Deskripsi Card, indikator pil `NavigationBar` |
| `radius/xl` | `20–24 dp` | Kartu Form Auth, Banner Header Detail, Search Field (`24 dp`), Tombol Pill (`24–25 dp`) |
| `radius/dialog` | `28 dp` | `AlertDialog` Material 3 |
| `radius/full` | `999 dp` | `CircleAvatar`, medali empty state, badge pill |

### 4.3 Elevation & Shadow
Tiga *Effect Styles* (`S:11`–`S:13`) di FigCraft yang selaras dengan elevasi Material 3:
- **`Elevation/Level 1 Card` (`S:11`):** `offset (0, 1)`, `radius 4`, `#00373112` + border 1 dp `#BEC9C6` → dipetakan ke `Card` (`elevation: 0`–`1` + `RoundedRectangleBorder` ber-`BorderSide`).
- **`Elevation/Level 3 Dialog` (`S:12`):** `offset (0, 8)`, `radius 24`, `#00000038` → bawaan `AlertDialog` Material 3 (`surfaceContainerHigh` `#E3EAE7`).
- **`Elevation/SnackBar` (`S:13`):** `offset (0, 4)`, `radius 12`, `#00000033` → bawaan `SnackBar(behavior: SnackBarBehavior.floating)`.

### 4.4 Target Sentuh Minimum
- Tinggi tombol aksi utama & sekunder: **48–50 dp** (memenuhi standar aksesibilitas Android ≥ 48×48 dp).
- Tinggi `TextFormField`: **46–50 dp**.
- Area sentuh tombol ikon (`Back`, `Favorit` AppBar, ikon mata password): **40–48 dp** (`IconButton` bawaan Flutter memiliki `minSize` 48×48 dp).
- Tinggi `NavigationBar`: **80 dp** (standar Material 3).

---

## 5. Ikonografi (100% Material Icons Bawaan Flutter)

Tidak menggunakan package ikon pihak ketiga. Seluruh vektor di FigCraft dipetakan 1:1 ke `Icons.*`:

| Fungsi UI | Flutter `Icons.*` |
| :--- | :--- |
| Tab Jelajah (aktif / nonaktif) & emblem brand | `Icons.explore` / `Icons.explore_outlined` |
| Tab Favorit & toggle favorit AppBar Detail | `Icons.favorite` / `Icons.favorite_border` |
| Tab Profil & input Nama | `Icons.person` / `Icons.person_outline` |
| Kolom pencarian & empty search | `Icons.search`, `Icons.close` |
| Input Email & Password | `Icons.mail_outline`, `Icons.lock_outline` |
| Toggle lihat/sembunyikan password (disetujui) | `Icons.visibility` / `Icons.visibility_off` |
| Validasi error inline & SnackBar | `Icons.error_outline` |
| Navigasi kembali & penanda kartu | `Icons.arrow_back`, `Icons.chevron_right` |
| Header Detail, Ibu Kota, Koordinat | `Icons.location_city`, `Icons.place_outlined`, `Icons.my_location` |
| Cuaca (kondisi, kelembapan, angin, error, retry) | `Icons.cloud`, `Icons.water_drop_outlined`, `Icons.air`, `Icons.wifi_off`, `Icons.refresh` |
| Aksi eksternal Detail | `Icons.open_in_new` (Wikipedia), `Icons.phone_outlined` (Telepon) |
| Aksi Profil & dialog logout | `Icons.edit_outlined`, `Icons.logout` |

---

## 6. Pustaka Komponen Reusable (`02 Components`)

Seluruh komponen dibangun sebagai *component* terstruktur di Halaman 2 FigCraft dan dipetakan langsung ke widget Flutter bawaan:

| Komponen FigCraft | Widget Flutter Bawaan | Lokasi Target Implementasi |
| :--- | :--- | :--- |
| `KabKotaCard` *(anchor component)* | `Card` + `ListTile` (`CircleAvatar`, `Text`, `Icons.chevron_right`) | `lib/widgets/kab_kota_card.dart` |
| `CuacaCard` *(Sukses, Loading, Error)* | `Card` + `CircularProgressIndicator` / data cuaca / `OutlinedButton.icon` (`Coba lagi`) | `lib/widgets/cuaca_card.dart` |
| `NavigationBar / M3` | `NavigationBar` + 3 `NavigationDestination` + `IndexedStack` | `lib/screens/home_screen.dart` |
| `Button / Primary`, `Loading`, `Outlined`, `Destructive` | `FilledButton`, `FilledButton.icon`, `OutlinedButton.icon` | Dipakai ulang via `ThemeData` |
| `Input / Normal`, `Password Focused`, `Error` | `TextFormField` + `InputDecoration` (`OutlineInputBorder`) | `lib/screens/login_screen.dart`, `register_screen.dart`, `edit_profil_screen.dart` |
| `Dialog / Konfirmasi Logout` | `showDialog` + `AlertDialog` (`TextButton` Batal, `FilledButton` Keluar) | `lib/screens/profil_screen.dart` |
| `SnackBar / Error` & `Success` | `ScaffoldMessenger.of(context).showSnackBar` (`SnackBarBehavior.floating`) | `login_screen.dart`, `register_screen.dart`, `detail_screen.dart` |

---

## 7. Struktur File Master FigCraft

File utama [`design/final/jelajah-riau.figcraft`](../../design/final/jelajah-riau.figcraft) disusun bersih (tanpa frame uji MCP lama) ke dalam 4 halaman:

1. **`01 Foundations`** — Papan palet warna Light & Dark (`ColorScheme.fromSeed(seedColor: Colors.teal)`), skala tipografi Roboto M3, spacing, radius, dan elevasi.
2. **`02 Components`** — Papan komponen reusable (15 komponen Material 3 termasuk `KabKotaCard` sebagai komponen jangkar dan 3 state `CuacaCard`).
3. **`03 Screens — Core`** — 7 layar utama Android Compact (`412 × 917 dp`).
4. **`04 States & Variations`** — 9 variasi state interaktif (`S01`–`S09`).
