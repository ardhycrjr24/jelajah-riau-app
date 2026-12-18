<p align="center">
  <img src="assets/images/splash-crest.png" alt="Logo Resmi Jelajah Riau (Lancang Kuning)" width="112" />
</p>

<h1 align="center">Jelajah Riau</h1>

<p align="center">
  <strong>Atlas Budaya &amp; Panduan Wilayah Provinsi Riau (Lintas Platform Android &amp; Flutter Web)</strong>
</p>

<p align="center">
  Aplikasi lintas platform yang memetakan 12 kabupaten/kota dan 172 kecamatan resmi di Provinsi Riau dengan pendekatan editorial Melayu <em>Modern Cultural Atlas</em>, dilengkapi fotografi destinasi berlisensi, peta interaktif OpenStreetMap, data cuaca OpenWeather aktual bervalidasi geospasial BIG, serta autentikasi dan sinkronisasi cloud berbasis Cloudflare Workers, D1, dan Better Auth.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47%20Stable-174C3C?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.47 Stable" />
  <img src="https://img.shields.io/badge/Dart-3.13-174C3C?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.13" />
  <img src="https://img.shields.io/badge/Cloudflare%20Workers-Hono%20%2B%20D1-C49A3A?style=flat-square&logo=cloudflareworkers&logoColor=172722" alt="Cloudflare Workers Hono dan D1" />
  <img src="https://img.shields.io/badge/Auth-Better%20Auth%20%2B%20Google%20OAuth-174C3C?style=flat-square" alt="Better Auth dan Google OAuth" />
  <img src="https://img.shields.io/badge/Automated%20Tests-186%2F186%20PASS-174C3C?style=flat-square" alt="186 dari 186 Pengujian Otomatis Lulus" />
</p>

<p align="center">
  <a href="https://jelajahriau.web.id"><strong>Aplikasi Web Produksi (https://jelajahriau.web.id)</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="https://api.jelajahriau.web.id/api/health"><strong>Status API Produksi (api.jelajahriau.web.id)</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#preview-aplikasi"><strong>Lihat Preview Aplikasi</strong></a>
</p>

---

## Preview Aplikasi

Seluruh tangkapan layar di bawah ini diambil langsung dari aplikasi aktual Jelajah Riau yang berjalan pada Flutter Web (Desktop, Tablet, Mobile) dan Android Emulator (Android 16 / API 36), tanpa menggunakan mockup atau manipulasi visual.

### Landing Page — Web Public

![Landing Page Publik Jelajah Riau](docs/screenshots/landing/landing-page-desktop.png)

Landing Page publik Jelajah Riau, sebagai pintu masuk utama untuk mengenal destinasi, budaya, dan wilayah Provinsi Riau.

**Rute Utama Website:**

- `/` — Landing Page publik.
- `/app/` — Aplikasi utama Flutter Web.
- `/download/` — Download aplikasi Android.

### 1. Web Desktop (`1440×900`)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-home.png" alt="Web Desktop - Beranda Jelajah Riau" width="440" />
      <br />
      <sub><strong>Beranda Editorial</strong>: Navigasi atas desktop, pencarian 12 kabupaten/kota, sorotan budaya, dan pintu masuk 172 Kecamatan Explorer.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-daftar-wilayah.png" alt="Web Desktop - Daftar 12 Kabupaten dan Kota" width="440" />
      <br />
      <sub><strong>Daftar Wilayah</strong>: Direktori 12 kabupaten/kota terkelompok dalam 3 koridor geografis (<em>Pesisir</em>, <em>Sungai</em>, dan <em>Hulu</em>).</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-detail-cuaca.png" alt="Web Desktop - Detail Kabupaten Bengkalis dan Cuaca OpenWeather" width="440" />
      <br />
      <sub><strong>Detail Wilayah &amp; Cuaca</strong>: Lembar atlas Kabupaten Bengkalis dengan foto berlisensi, cuaca OpenWeather aktual, rujukan Wikipedia, dan Telepon.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-detail-kecamatan.png" alt="Web Desktop - Detail Kota Dumai dan Daftar 7 Kecamatan" width="440" />
      <br />
      <sub><strong>Hierarki Kecamatan di Detail</strong>: Peta OpenStreetMap Kota Dumai dan daftar 7 kecamatan resmi BIG dalam tata letak 3 kolom.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-kecamatan-explorer-riau.png" alt="Web Desktop - Kecamatan Explorer 172 Kecamatan Riau" width="440" />
      <br />
      <sub><strong>Kecamatan Explorer (172 Kecamatan)</strong>: Peta interaktif Provinsi Riau dengan klaster marker dan pembedaan status koordinat BIG.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-kecamatan-explorer-selected.png" alt="Web Desktop - Sinkronisasi Daftar dan Peta Kecamatan" width="440" />
      <br />
      <sub><strong>Navigasi Dua Arah Daftar &harr; Peta</strong>: Pemilihan Kecamatan Dumai Selatan menampilkan koordinat, luas wilayah, Google Maps, dan tautan <em>Lihat Detail</em>.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-favorit.png" alt="Web Desktop - Halaman Favorit" width="440" />
      <br />
      <sub><strong>Halaman Favorit</strong>: Koleksi wilayah tersimpan dalam grid 3 kolom dengan penyimpanan lokal dan sinkronisasi lintas perangkat.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-desktop-profil.png" alt="Web Desktop - Halaman Profil dan Pengaturan Akun" width="440" />
      <br />
      <sub><strong>Profil &amp; Pengaturan Akun</strong>: Kartu identitas penjelajah, pengaturan nama tampilan, dan kontrol keamanan sesi akun.</sub>
    </td>
  </tr>
</table>

### 2. Web Tablet (`768×1024`)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-tablet-home.png" alt="Web Tablet - Beranda dengan NavigationRail" width="360" />
      <br />
      <sub><strong>Beranda Tablet</strong>: Navigasi samping (<code>NavigationRail</code>), sorotan Kabupaten Siak, dan kartu koridor 2 kolom.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-tablet-detail-cuaca-peta.png" alt="Web Tablet - Detail Kabupaten Bengkalis, Cuaca, dan Peta" width="360" />
      <br />
      <sub><strong>Detail Wilayah &amp; Peta</strong>: Cuaca OpenWeather aktual, peta interaktif OpenStreetMap, dan tombol <em>Buka di Google Maps</em>.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-tablet-kecamatan-explorer.png" alt="Web Tablet - Kecamatan Explorer Bengkalis" width="360" />
      <br />
      <sub><strong>Kecamatan Explorer Tablet</strong>: Panel daftar kecamatan dan peta OpenStreetMap berdampingan untuk Kabupaten Bengkalis.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/readme/web-tablet-favorit.png" alt="Web Tablet - Halaman Favorit" width="360" />
      <br />
      <sub><strong>Favorit Tablet</strong>: Daftar wilayah tersimpan dalam tata letak grid 2 kolom responsif.</sub>
    </td>
  </tr>
</table>

### 3. Web Mobile (`390×844`)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/web-mobile-home.png" alt="Web Mobile - Beranda Jelajah Riau" width="200" />
      <br />
      <sub><strong>Beranda</strong>: Kanopi Hijau Tua Melayu, pencarian wilayah, dan navigasi bawah 3 tab.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/web-mobile-detail-cuaca.png" alt="Web Mobile - Detail Wilayah dan Cuaca" width="200" />
      <br />
      <sub><strong>Detail &amp; Cuaca</strong>: Foto destinasi berbingkai lengkung Melayu, cuaca aktual, dan peta lokasi.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/web-mobile-kecamatan-list.png" alt="Web Mobile - Daftar Kecamatan Kota Dumai" width="200" />
      <br />
      <sub><strong>Daftar Kecamatan</strong>: Hierarki 7 kecamatan Kota Dumai beserta tombol Wikipedia, Telepon, dan Explorer.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/web-mobile-kecamatan-explorer.png" alt="Web Mobile - Kecamatan Explorer Mode Peta" width="200" />
      <br />
      <sub><strong>Kecamatan Explorer</strong>: Peta mobile dengan kartu detail Kecamatan Bengkalis dan tautan Google Maps.</sub>
    </td>
  </tr>
</table>

### 4. Android Mobile (Android Emulator, Android 16 / API 36)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-login.png" alt="Android - Halaman Masuk dengan Email dan Google OAuth" width="200" />
      <br />
      <sub><strong>Masuk Akun</strong>: Form email/password dan autentikasi <em>Lanjutkan dengan Google</em>.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-home.png" alt="Android - Beranda Jelajah Riau" width="200" />
      <br />
      <sub><strong>Beranda Android</strong>: Sorotan Istana Siak, Kuantan Singingi, Bengkalis, dan Kota Pekanbaru.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-detail-cuaca-peta.png" alt="Android - Detail Kabupaten Bengkalis, Cuaca, dan Peta OSM" width="200" />
      <br />
      <sub><strong>Detail, Cuaca &amp; Peta</strong>: Cuaca OpenWeather aktual (<code>30&deg;C</code>), peta OpenStreetMap, dan Google Maps.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-detail-kecamatan.png" alt="Android - Daftar Kecamatan di Detail Kota Dumai" width="200" />
      <br />
      <sub><strong>Hierarki Kecamatan</strong>: Daftar 7 kecamatan Kota Dumai dan tombol pintasan ke Explorer.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-kecamatan-detail.png" alt="Android - Halaman Detail Kecamatan Bukit Kapur" width="200" />
      <br />
      <sub><strong>Detail Kecamatan</strong>: Informasi Bukit Kapur (<code>14.72.03</code>), luas wilayah, peta titik, dan sumber BIG.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-kecamatan-explorer.png" alt="Android - Kecamatan Explorer Kota Dumai" width="200" />
      <br />
      <sub><strong>Kecamatan Explorer</strong>: Peta 7 kecamatan Kota Dumai dengan navigasi dua arah ke Detail Kecamatan.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-favorit.png" alt="Android - Tab Favorit" width="200" />
      <br />
      <sub><strong>Tab Favorit</strong>: Koleksi wilayah favorit tersimpan lokal di SQLite dan tersinkron ke cloud.</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/readme/android-profil.png" alt="Android - Tab Profil" width="200" />
      <br />
      <sub><strong>Tab Profil</strong>: Status akun aktif, pengelolaan <em>Edit Nama</em>, dan tombol <em>Keluar</em> dengan konfirmasi.</sub>
    </td>
  </tr>
</table>

---

## Tentang Proyek

**Jelajah Riau** adalah aplikasi panduan wilayah dan atlas budaya Provinsi Riau yang dibangun menggunakan **Flutter** (Android dan Flutter Web) serta backend serverless **Cloudflare Workers**. Proyek ini bermula dari pengerjaan bertahap proyek akademik **Pertemuan 8 hingga Pertemuan 12 (P8–P12)** sesuai [`BRIEF.md`](BRIEF.md), kemudian dikembangkan lebih lanjut hingga siap digunakan lintas platform dengan infrastruktur produksi di [https://jelajahriau.web.id](https://jelajahriau.web.id).

Ruang lingkup aplikasi mencakup seluruh **12 kabupaten/kota** dan **172 kecamatan** resmi di Provinsi Riau, informasi cuaca aktual berbasis koordinat geografis masing-masing wilayah, pemetaan interaktif berbasis OpenStreetMap, serta pengelolaan akun dan koleksi favorit yang tersimpan lokal (*offline-first*) sekaligus tersinkronisasi antarperangkat. Identitas visual aplikasi mengangkat palet **Hijau Tua Melayu (`#174C3C`)**, **Emas Lancang Kuning (`#D6A84B` / `#C49A3A`)**, **Marun Melayu (`#8B2028`)**, dan **Ivory (`#F4EBDD`)** dengan tipografi *Playfair Display* dan *Lato* di atas fondasi Material 3.

---

## Fitur Utama (Jobsheet P8 sampai P12)

Bagian ini merangkum **fitur wajib akademik** sesuai rangkaian Jobsheet Pertemuan 8 sampai Pertemuan 12. Seluruh kontrak fungsional wajib dipertahankan utuh di Android maupun Web:

- **P8 (Direktori Wilayah, Pencarian, & Detail):** Menampilkan daftar seluruh 12 kabupaten/kota di Provinsi Riau, pencarian *case-insensitive* secara langsung, status hasil kosong dengan aksi reset, serta halaman detail wilayah (ibu kota, koordinat, dan deskripsi).
- **P9 (Registrasi, Login, & Validasi Formulir):** Halaman masuk dan daftar akun dengan validasi format email, panjang kata sandi, konfirmasi kata sandi, tombol visibilitas kata sandi, indikator loading, dan umpan balik pesan error.
- **P10 (Navigasi Utama, Profil, & Manajemen Sesi):** Navigasi tiga bagian utama (**Jelajah**, **Favorit**, **Profil**) yang menjaga posisi state antar-tab, halaman ubah nama profil (*Edit Nama*) dengan notifikasi konfirmasi, serta dialog konfirmasi keluar (*Logout*).
- **P11 (Penyimpanan Lokal SQLite, Favorit, & Fitur Native):** Persistensi daftar favorit pada perangkat Android menggunakan `sqflite` (`jelajah_riau.db`), pengelolaan state favorit bersama dengan `Provider` (`FavoritProvider`), serta integrasi fitur native melalui `url_launcher` (membuka rujukan Wikipedia pada browser dan panggilan nomor contoh latihan pada dialer).
- **P12 (Integrasi OpenWeather API):** Pengambilan data cuaca aktual berbasis koordinat latitude dan longitude masing-masing kabupaten/kota, lengkap dengan tampilan suhu, deskripsi cuaca, kelembapan, kecepatan angin, serta penanganan state *loading*, *error*, dan coba lagi.

---

## Fitur Tambahan

Di luar kebutuhan wajib Jobsheet P8–P12, proyek ini dilengkapi pengembangan lanjutan yang seluruhnya telah diimplementasikan dan diverifikasi:

- **Google OAuth Android & Web:** Autentikasi akun Google melalui Better Auth dengan alur *Mobile OAuth Bridge* + *one-time token (OTT)* deep link (`jelajahriau://auth/callback`) pada Android dan redirect *same-tab* pada Flutter Web, dilengkapi *account linking* aman tanpa duplikasi pengguna ketika email sudah terverifikasi.
- **Verifikasi Email Menggunakan Resend:** Pengiriman email verifikasi akun manual melalui `noreply@jelajahriau.web.id` (DNS SPF, DKIM, dan MX terverifikasi), penanganan kegagalan pengiriman tanpa *silent failure*, serta pembatasan laju (*rate limiting*) kirim ulang verifikasi.
- **Sinkronisasi Profil & Favorit Lintas Perangkat:** Pendekatan *offline-first* (SQLite di Android, `localStorage` di Web) yang tersinkronisasi otomatis ke Cloudflare D1 melalui `GET/PUT /api/profile` dan `GET/PUT /api/favorites`, dengan isolasi data antar-akun saat berganti pengguna.
- **Kecamatan Explorer (172 Kecamatan Resmi BIG):** Eksplorasi seluruh 172 kecamatan dari 12 kabupaten/kota Provinsi Riau bersumber dari data resmi Badan Informasi Geospasial (BIG) & kode Kemendagri, dilengkapi pencarian, filter kabupaten/kota, klaster marker peta, serta pembedaan transparan antara *163 titik Kantor Camat BIG* dan *9 titik Poligon BIG*.
- **Detail Kecamatan & Navigasi Dua Arah:** Setiap halaman Detail Kabupaten/Kota menampilkan daftar kecamatan di wilayahnya (contoh: Kota Dumai menampilkan 7 kecamatan) yang terhubung ke halaman Detail Kecamatan dan terintegrasi dua arah dengan Kecamatan Explorer.
- **Peta Interaktif OpenStreetMap:** Integrasi `flutter_map` pada halaman Detail Kabupaten/Kota, Detail Kecamatan, dan Kecamatan Explorer dengan kontrol *zoom*, *recenter*, atribusi OpenStreetMap, dan *HTTP tile caching* (`BuiltInMapCachingProvider`, batas 100 MB).
- **Integrasi Google Maps:** Pintasan koordinat langsung ke Google Maps dari Detail Kabupaten/Kota, Detail Kecamatan, dan kartu kecamatan terpilih di Kecamatan Explorer.
- **Validasi Geografis Wilayah Riau (Point-in-Polygon):** Proxy cuaca backend memvalidasi koordinat permintaan terhadap geometri batas administratif resmi Provinsi Riau dari BIG skala `1:50.000` (12 fitur, 83 poligon daratan dan pulau) sehingga permintaan di luar wilayah Riau ditolak dengan HTTP `400`.
- **Responsive Layout Desktop, Tablet, & Mobile:** Adaptasi tata letak khusus lintas ukuran layar, meliputi *Top Editorial Canopy Bar* dan layout multi-kolom untuk Desktop (`≥1024 px`), `NavigationRail` dan grid 2 kolom untuk Tablet (`600–1023 px`), serta `NavigationBar` mobile untuk layar kecil (`<600 px`).
- **Backend Cloudflare Workers & Better Auth:** Layanan API terpadu menggunakan Hono, Better Auth, Kysely-D1, *rate limiting*, dan proxy server-side `/api/weather` agar API key OpenWeather tidak pernah tertanam dalam bundle JavaScript Flutter Web.

---

## Teknologi

Daftar di bawah ini diverifikasi langsung dari [`pubspec.yaml`](pubspec.yaml), [`backend/package.json`](backend/package.json), dan konfigurasi deployment aktual:

| Kategori | Teknologi & Paket Utama |
| :--- | :--- |
| **Mobile & Web** | Flutter `3.47.2` stable, Dart `3.13.2`, Material 3 (`ColorScheme.fromSeed`), `provider` `^6.1.5+1`, `http` `^1.6.0`, `url_launcher` `^6.3.3`, font lokal *Playfair Display* & *Lato* (OFL) |
| **Backend & API** | Cloudflare Workers (`nodejs_compat`), TypeScript `5.9`, Hono `4.13`, OpenWeatherMap Current Weather API (melalui proxy server-side `/api/weather`), Resend API |
| **Database** | SQLite lokal Android (`sqflite` `^2.4.6`, `path` `^1.9.1`), Browser `localStorage` untuk Web offline-first, Cloudflare D1 (`jelajah-riau-db`) + Kysely (`kysely`, `kysely-d1`) untuk cloud |
| **Authentication** | Better Auth `1.7.30` (Email/Password + Google OAuth + Bearer & HttpOnly Cookie + Account Linking), AndroidKeyStore AES-256-GCM + Android Deep Link (`jelajahriau://auth/callback`) |
| **Maps & Geospatial** | `flutter_map` `^8.4.0`, `latlong2` `^0.10.1`, OpenStreetMap Tile Layer + `BuiltInMapCachingProvider`, Google Maps deep link, GeoJSON Batas Provinsi Riau BIG `1:50.000` (83 poligon) & 172 Kecamatan BIG (`TASWIL10000`) |
| **Testing & Deployment** | `flutter_test`, `flutter_lints` `^6.0.0`, Vitest `3.2.7`, Playwright (uji Web multi-viewport), Android Emulator API 36, Wrangler `4.173.1` (Cloudflare Workers & Static Assets) |

---

## Arsitektur Sistem

```mermaid
flowchart LR
  subgraph Klien["Aplikasi Klien (Satu Codebase Flutter)"]
    AND["Flutter Android<br/>(SQLite + AndroidKeyStore + Deep Link)"]
    WEB["Flutter Web<br/>(localStorage + HttpOnly Cookie)"]
  end

  subgraph Edge["Backend API - Cloudflare Workers (jelajah-riau-api)"]
    HONO["Hono Router & Rate Limiter"]
    BA["Better Auth<br/>(Email/Password, Google OAuth, OTT)"]
    SYNC["Sync Routes<br/>(/api/profile, /api/favorites)"]
    WPROXY["Weather Proxy (/api/weather)<br/>Validasi Point-in-Polygon BIG 1:50.000"]
  end

  subgraph Layanan["Database & Layanan Eksternal"]
    D1[("Cloudflare D1<br/>(jelajah-riau-db)")]
    GOOGLE["Google OAuth 2.0"]
    RESEND["Resend<br/>(Verifikasi Email)"]
    OWM["OpenWeatherMap API"]
    MAPS["OpenStreetMap Tiles &<br/>Google Maps"]
  end

  AND -->|"HTTPS + Bearer / Deep Link"| HONO
  WEB -->|"HTTPS + Cookie (CORS)"| HONO
  AND -.->|"Peta & Rute"| MAPS
  WEB -.->|"Peta & Rute"| MAPS

  HONO --> BA
  HONO --> SYNC
  HONO --> WPROXY

  BA --> D1
  BA --> GOOGLE
  BA --> RESEND
  SYNC --> D1
  WPROXY --> OWM
```

---

## Struktur Folder

```text
jelajah-riau-app/
├── assets/
│   ├── fonts/                 # Font lokal Playfair Display & Lato (OFL)
│   └── images/                # Logo resmi splash-crest.png, logo Google G, 12 foto destinasi Riau
├── android/                   # Konfigurasi Android, Adaptive Icon resmi, deep link OAuth, signing guard
├── web/                       # Entry point Flutter Web SPA, manifest, dan security _headers
├── lib/
│   ├── config/                # AppConfig (--dart-define APP_ENV, API_BASE_URL, WEB_APP_ORIGIN)
│   ├── data/                  # Dataset 12 kab/kota, 172 kecamatan BIG, SQLite & Web storage
│   ├── models/                # Model KabKota, Kecamatan, dan Cuaca
│   ├── providers/             # FavoritProvider (offline-first + sinkronisasi cloud)
│   ├── screens/               # Splash, Login, Register, Home, Daftar, Detail, Kecamatan Detail & Explorer, Favorit, Profil, Edit Profil
│   ├── services/              # AuthService, SyncService, SessionStorage, AndroidAuthCallback, CuacaService
│   ├── theme/                 # Token warna Melayu-Modern, tipografi, dan ThemeData Material 3
│   ├── utils/                 # Validator form, ResponsiveLayout, KecamatanClustering, NetworkErrorHelper
│   └── widgets/               # Komponen navigasi & layout Desktop/Tablet/Mobile, CuacaCard, LokasiPetaCard, KecamatanWilayahSection
├── backend/
│   ├── migrations/            # Migrasi SQL skema Cloudflare D1 (0001_init.sql)
│   ├── src/                   # Hono API, Better Auth, routes sync & weather, geometri BIG Point-in-Polygon
│   ├── test/                  # Suite pengujian Vitest (geo, API, auth hardening)
│   └── wrangler.toml          # Konfigurasi Cloudflare Worker API (jelajah-riau-api)
├── test/                      # 158 unit & widget test Flutter (P8–P12, peta, kecamatan, responsif, auth/sync)
├── design/                    # Master desain FigCraft (V1–V4) beserta ekspor visual
├── docs/
│   ├── screenshots/readme/    # 24 screenshot kurasi resmi untuk README
│   ├── design/                # Spesifikasi sistem desain & kredit atribusi foto
│   ├── technical/             # Audit dataset 172 kecamatan, batas BIG, dan peta interaktif
│   ├── testing/               # Bukti pengujian P08–P12, E2E Web/Android, dan audit rilis
│   ├── ANDROID_RELEASE_SIGNING.md
│   ├── DEPLOYMENT.md
│   └── FINAL_TEST_REPORT.md
├── BRIEF.md                   # Brief resmi & batasan akademik P8–P12
├── ROADMAP.md                 # Peta jalan pengembangan & status milestone
├── env.example.json           # Template konfigurasi OpenWeather untuk pengujian lokal
├── wrangler.jsonc             # Konfigurasi deployment Flutter Web (jelajah-riau-web)
└── pubspec.yaml
```

---

## Instalasi dan Menjalankan Proyek

### Prasyarat

- **Flutter SDK** `3.xx` stable dan **Dart** `3.xx` (diverifikasi pada Flutter `3.47.2` / Dart `3.13.2`).
- **Android SDK & Emulator** (atau perangkat Android dengan USB Debugging) untuk target Android.
- **Node.js** `20+` dan **npm** untuk menjalankan atau menguji backend Cloudflare Workers secara lokal.

### 1. Clone Repository dan Pasang Dependency

```bash
git clone https://github.com/ardhycrjr24/jelajah-riau-app.git
cd jelajah-riau-app
flutter pub get
```

### 2. Konfigurasi Environment Lokal (Tanpa Secret di Git)

Aplikasi tidak pernah menyimpan API key atau rahasia produksi di dalam source code. Gunakan berkas contoh yang tersedia:

```bash
# Opsional: untuk uji langsung OpenWeather P12 lokal tanpa backend proxy
cp env.example.json env.json

# Opsional: untuk menjalankan backend Cloudflare Workers secara lokal
cp backend/.dev.vars.example backend/.dev.vars
```

Isi nilai lokal pada `env.json` atau `backend/.dev.vars` sesuai kebutuhan pengujian. Kedua berkas tersebut otomatis diabaikan oleh `.gitignore`.

### 3. Menjalankan Flutter Web

```bash
# Mode pengembangan lokal (tanpa backend produksi)
flutter run -d chrome

# Mode terhubung ke API backend produksi
flutter run -d chrome \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=http://localhost:8080
```

### 4. Menjalankan Android

```bash
# Mode lokal (termasuk uji akademik P8–P12 dengan env.json opsional)
flutter run --dart-define-from-file=env.json

# Mode terhubung ke API backend produksi
flutter run \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=https://jelajahriau.web.id
```

### 5. Menjalankan Backend Secara Lokal (Opsional)

```bash
cd backend
npm install
npm run db:migrate:local
npm run dev
```

---

## Build Android APK

### Build Release APK (Konfigurasi Produksi)

Gunakan konfigurasi `--dart-define` resmi proyek agar autentikasi dummy dinonaktifkan saat *compile-time* dan aplikasi terhubung ke API produksi:

```bash
flutter pub get
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=https://jelajahriau.web.id
```

Hasil build tersimpan di `build/app/outputs/flutter-apk/app-release.apk`.

> **Catatan Release Signing:** `android/app/build.gradle.kts` menerapkan *guardrail* ketat sehingga build `--release` **tidak pernah fallback ke debug key**. Proses build release mensyaratkan keystore lokal (`android/app/upload-keystore.jks`) dan konfigurasi `android/key.properties` pada mesin pengembang. Kedua berkas tersebut berada di daftar `.gitignore` dan **tidak disimpan di Git**. Panduan penyiapan keystore tersedia di [`docs/ANDROID_RELEASE_SIGNING.md`](docs/ANDROID_RELEASE_SIGNING.md).

Untuk pengujian cepat tanpa keystore release, gunakan build debug:

```bash
flutter build apk --debug
```

---

## Pengujian

Hasil pengujian di bawah ini dibedakan secara tegas antara **pengujian otomatis**, **Android Emulator**, **Web lintas viewport**, dan **perangkat Android fisik** berdasarkan laporan verifikasi aktual proyek ([`docs/FINAL_TEST_REPORT.md`](docs/FINAL_TEST_REPORT.md) dan [`docs/testing/public/ANDROID_RELEASE_BUILD.md`](docs/testing/public/ANDROID_RELEASE_BUILD.md)):

| Kategori Pengujian | Cakupan & Perintah | Lingkungan | Status | Hasil Terverifikasi |
| :--- | :--- | :--- | :--- | :--- |
| **Analisis Statis Flutter** | `flutter analyze` | Otomatis (Lokal) | **PASS** | `0 issues` (*No issues found*) |
| **Unit & Widget Test Flutter** | `flutter test -j 1` (P8–P12, peta, kecamatan, responsif, auth/sync) | Otomatis (Lokal / Mock) | **PASS** | **158 / 158 lulus** |
| **Typecheck & Unit Test Backend** | `cd backend && npm run typecheck && npm test` (geospasial BIG, API, auth) | Otomatis (Vitest) | **PASS** | **0 errors** & **28 / 28 lulus** |
| **Android Emulator** | P8–P12, OpenWeather live, OSM & Google Maps, 172 Kecamatan, Google OAuth produksi, cold restart, sync profil D1 | Emulator (`emulator-5554`, Android 16 / API 36) | **PASS** | Seluruh alur terverifikasi dengan bukti tangkapan layar & logcat |
| **Web Lintas Viewport** | Desktop (`1440×900`, `1366×768`, `1920×1080`), Tablet (`768×1024`), Mobile (`320–430 px`, `390×844`), Google OAuth, verifikasi email Resend, account linking D1 | Live Web (`jelajahriau.web.id`) & Playwright | **PASS** | Bebas overflow, verifikasi inbox nyata & audit read-only D1 lulus |
| **Build & Signing Release APK** | `flutter build apk --release` + `apksigner verify --verbose --print-certs` | Lokal (Keystore RSA 4096-bit) | **PASS** | APK `62.1 MB` terverifikasi `Verifies` (Scheme v2, cocok dengan keystore) |
| **Pengujian Perangkat Android Fisik** | Pemasangan dan uji langsung `app-release.apk` pada ponsel Android fisik (dikonfirmasi pemilik) | Perangkat Fisik | **PASS** | Instalasi APK, ikon aplikasi, peta kabupaten/kota, peta kecamatan, login/logout, favorit & persistensi, edit profil, serta cuaca berjalan lancar |

Total pengujian otomatis lintas Flutter dan backend saat ini: **186 / 186 lulus**.

---

## Deployment

Aplikasi di-deploy pada infrastruktur **Cloudflare Free Plan** (tanpa VPS):

- **Flutter Web (`jelajah-riau-web`):** Disajikan melalui **Cloudflare Workers Static Assets** dengan konfigurasi [`wrangler.jsonc`](wrangler.jsonc) pada domain [https://jelajahriau.web.id](https://jelajahriau.web.id) (dukungan *single-page application* dan *security headers*).
- **Backend API (`jelajah-riau-api`):** Dijalankan melalui **Cloudflare Workers** dengan konfigurasi [`backend/wrangler.toml`](backend/wrangler.toml) pada domain `https://api.jelajahriau.web.id`, terhubung ke database **Cloudflare D1** (`jelajah-riau-db`, 6 tabel migrasi `0001_init.sql`).
- **Keamanan Kredensial:** Seluruh kredensial pihak ketiga (`BETTER_AUTH_SECRET`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `OWM_API_KEY`, dan `RESEND_API_KEY`) disimpan menggunakan *Cloudflare Secrets* (`wrangler secret put`) dan tidak pernah disertakan dalam repository maupun bundle aplikasi.

Prosedur build, migrasi, dan redeploy selengkapnya tersedia pada [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md).

---

## Status Proyek dan Kredit

### Status Proyek

Seluruh modul wajib **Jobsheet P8–P12** dan pengembangan lanjutan (Flutter Web responsif, backend Cloudflare Workers + D1 + Better Auth, Google OAuth Android & Web, verifikasi email Resend, validasi geospasial BIG `1:50.000`, serta 172 Kecamatan Explorer & Detail Kecamatan) telah selesai diimplementasikan, diverifikasi secara otomatis (`186/186 PASS`), serta aktif di lingkungan produksi (`jelajahriau.web.id` dan `api.jelajahriau.web.id`). Signed Release APK Android juga telah dibangun, terverifikasi tanda tangannya, dan lulus pengujian pada perangkat Android fisik.

### Kredit & Atribusi

- **Konteks Akademik:** Dikembangkan sebagai proyek aplikasi mobile Flutter bertahap (Pertemuan 8–12) mengacu pada [`BRIEF.md`](BRIEF.md) dengan arsip bukti pengujian lengkap pada [`docs/testing/P08/`](docs/testing/P08/) sampai [`docs/testing/P12/`](docs/testing/P12/).
- **Pengembang:** `@ardhycrjr24` (**Anak Terubuk Dev**).
- **Atribusi Data & Peta:**
  - Data batas wilayah Provinsi Riau dan 172 kecamatan beserta kode administratif bersumber dari **Badan Informasi Geospasial (BIG)** (dokumentasi lengkap di [`docs/technical/RIAU_BOUNDARY_DATA.md`](docs/technical/RIAU_BOUNDARY_DATA.md) dan [`docs/technical/KECAMATAN_RIAU_DATASET_AUDIT.md`](docs/technical/KECAMATAN_RIAU_DATASET_AUDIT.md)).
  - Peta interaktif menggunakan tile **OpenStreetMap** (`© OpenStreetMap contributors`).
  - Data cuaca aktual bersumber dari **OpenWeatherMap**.
  - Atribusi fotografer dan lisensi fotografi destinasi (Wikimedia Commons) terdokumentasi di [`docs/design/v2.1/PHOTO_ASSET_CREDITS.md`](docs/design/v2.1/PHOTO_ASSET_CREDITS.md).
  - Arsip rujukan sistem desain terdokumentasi di [`docs/design/RUJUKAN_DESAIN_FINAL.md`](docs/design/RUJUKAN_DESAIN_FINAL.md).
