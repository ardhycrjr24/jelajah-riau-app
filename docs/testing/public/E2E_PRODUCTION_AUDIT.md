# Laporan End-to-End Production Audit — Jelajah Riau

> **Catatan Publikasi:** Salinan laporan audit publik tersanitasi (email pribadi, nama akun pribadi, ID internal D1/user, dan path lokal perangkat telah disamarkan; arsip bukti asli tetap dipertahankan secara lokal tanpa perubahan).

**Tanggal Audit:** 14 Desember 2026 (diperbarui pasca penyelesaian pengujian browser Playwright Chromium)
**Repository:** `<root-proyek>` (branch `main`, tanpa perubahan kode aplikasi, backend, D1, secrets, deployment, maupun commit/push Git)
**Target Production:**
- **Backend API:** `https://api.jelajahriau.web.id` (`jelajah-riau-api`, Version ID `9e9c3262-d3b1-43b3-afa4-36e1021d1458`, validasi geospasial BIG 1:50.000 aktif)
- **Flutter Web:** `https://jelajahriau.web.id` (`jelajah-riau-web`, Version ID `bcaab951-eeab-483d-8a74-b16569d3dcbc`)
- **Android Emulator Aktif:** `emulator-5554` (`1080×2400`, `420 dpi`)
- **Browser Automation Tersedia:** Playwright `1.64.1` + Headless Chromium `156.0.8078.4` (`~/Library/Caches/ms-playwright/chromium-1248`, independen dari Chrome aktif & tidak membutuhkan `DevToolsActivePort`)

---

## 1. Ringkasan Hasil

| Lapisan Pengujian | Status | Ringkasan Bukti Aktual |
|---|---|---|
| **Audit Konfigurasi & Bundle Web Live** | **PASS** | `https://jelajahriau.web.id/main.dart.js` (`2.97 MB`) merujuk `https://api.jelajahriau.web.id` (`3` ref) & `https://jelajahriau.web.id` (`2` ref), **`0` referensi `localhost`/`127.0.0.1`**, **`0` secret / `riau123`**, dan memuat `cuaca_card_overline`. |
| **HTTP Production Web & Aset Statis (20/20)** | **PASS** | Seluruh `20/20` rute/aset kritis (`/`, SPA `/jelajah/siak`, `main.dart.js`, `flutter_bootstrap.js`, `manifest.json`, logo Google 4 warna, 12 foto destinasi, font Playfair & Lato) mengembalikan `HTTP/2 200` + security headers. |
| **Browser E2E Live Production (`https://jelajahriau.web.id`) — Pra-Login, Validasi, SPA, CORS & Responsive** | **PASS** | Kendala `ENOENT: DevToolsActivePort` teratasi menggunakan Playwright `1.64.1` + Headless Chromium `156.0.8078.4` lokal (tanpa instalasi dependency baru). Splash → Login, Register, validasi form sisi klien (`0` request backend tidak sah), toggle password, logo Google 4 warna, SPA `/jelajah/siak` (`HTTP 200`), CORS `GET /api/auth/get-session` (`HTTP 200`, `ACAO=https://jelajahriau.web.id`, `ACAC=true`), seluruh font/gambar (`26/26` request `200`/`204`), `CLS = 0`, **`0` JS console error**, **`0` uncaught exception**, **`0` overflow** di Desktop (`1440×900`), Tablet (`768×1024`), dan Mobile (`390×844`) — terverifikasi dengan **7 screenshot live production**. |
| **Browser E2E Live Production (`https://jelajahriau.web.id`) — Alur Pasca-Login & Sinkronisasi Akun Produksi** | **BLOCKED (Auth Gate / Kebijakan Audit)** | `https://jelajahriau.web.id` secara sengaja mewajibkan sesi Better Auth (`allowDummyAuth = false`, tidak ada rute *guest*) dan aturan audit melarang pembuatan akun produksi maupun pengiriman email verifikasi. Tidak dilakukan bypass/mocking autentikasi pada origin produksi. |
| **Browser E2E Suplemen Flutter Web Chromium (Build Release Lokal Scratch Mode P9/P12, Non-Produksi)** | **PASS (Suplemen CanvasKit Lokal)** | Untuk memverifikasi rendering CanvasKit, responsivitas pasca-login, tile OpenStreetMap di browser, dan pergantian cuaca tanpa mengganggu produksi atau menimpa `build/web/`, dijalankan bundle release identik di direktori scratch (`http://127.0.0.1:8765`, `env.json` lokal). Terverifikasi: Homepage, 12/12 kab/kota, pencarian `"Hilir"`, Detail **Bengkalis / Pekanbaru / Kepulauan Meranti / Indragiri Hilir**, **`118/118` tile OSM HTTP 200** (78 Desktop + 24 Tablet + 16 Mobile), pergantian cuaca tanpa data stale & tanpa bocor `owmName`, Favorit `localStorage` (`[3,12]`), Profil, Dialog Logout, **`0` console error**, **`0` page error**, **`0` failed request**, **`0` overflow** di `1440×900`, `768×1024`, `390×844` (**15 screenshot**). |
| **Live Production Weather Proxy (4 Wilayah Uji)** | **PASS** | `GET https://api.jelajahriau.web.id/api/weather` untuk `Bengkalis`, `Pekanbaru`, `Kepulauan Meranti`, dan `Indragiri Hilir` seluruhnya `HTTP 200` dengan koordinat dataset tepat — sekaligus membuktikan OpenWeather mengembalikan `owmName` luar daerah (`"Kota Dumai"`, `"Pontian Kechil"`, `"Kuala Tungkal"`) yang **tidak** dipakai UI. |
| **Flutter Static Analysis & Automated Tests** | **PASS** | `flutter analyze`: **`0 issues`** · `flutter test -j 1`: **`128 / 128` lulus** (`126` test lama + `2` test UX polish Login/Register, `0` gagal, `0` regresi). |
| **Android Emulator E2E Nyata (`emulator-5554`)** | **PASS (Mode Lokal/P12)** | Login, Home/Jelajah 12 wilayah, pencarian `"Hilir"`, navigasi Detail & pergantian 4 wilayah, OpenStreetMap live, cuaca live dengan nama lokal, Favorit SQLite, dan Profil terverifikasi visual (**9 screenshot nyata** & **`0` crash/exception** di `logcat`). |
| **Android APK Release Build** | **BLOCKED (By Design)** | `flutter build apk --release` berhenti cepat (`11.9s`) karena `android/key.properties` belum dibuat pemilik (guard keamanan melarang fallback ke debug keystore). |

---

## 2. Penyelesaian Kendala Browser Automation & Environment

### A. Akar Masalah Sebelumnya & Solusi
- **Kendala Sebelumnya:** Browser subagent gagal tersambung ke Chrome desktop yang sedang berjalan karena remote debugging tidak aktif (`ENOENT: <user-home>/Library/Application Support/Google/Chrome/DevToolsActivePort`).
- **Pemeriksaan Environment Lokal (Tanpa Instalasi Baru):**
  - Binary browser terpasang: Google Chrome `159.0.8154.58`, Brave `158.1.100.62`, Arc `154.0.8037.58`.
  - Node.js `v26.4.0` + cache Playwright lokal yang sudah tersedia di `~/.npm/_npx/e41f203b7505f1fb/node_modules/playwright` (**Playwright `1.64.1`**).
  - Binary Chromium khusus Playwright sudah tersedia di `~/Library/Caches/ms-playwright/chromium-1248/chrome-mac-arm64/Google Chrome for Testing.app` (**Chromium `156.0.8078.4`**).
- **Resolusi:** Menjalankan Playwright Chromium dalam mode `headless: true` yang meluncurkan instance terisolasi sendiri (tidak bergantung pada Chrome pengguna maupun `DevToolsActivePort`), mengaktifkan pohon aksesibilitas Flutter Web (`flt-semantics-placeholder`), serta merekam `console`, `pageerror`, `requestfailed`, `response`, CLS, overflow, dan screenshot resolusi penuh.
- **Integritas Produksi & Repository:** Checksum `build/web/main.dart.js` diverifikasi tetap identik sebelum dan sesudah pengujian (`336c2a557ce1aef57e02f3f22c2c3a1c578690e24c975bb8646babdff55fae46`); tidak ada package baru dipasang dan tidak ada file sumber yang diubah.

### B. Audit Konfigurasi & Bundle Live (`https://jelajahriau.web.id/main.dart.js`)
- Ukuran bundle live: `2.973.855` byte.
- Referensi `https://api.jelajahriau.web.id`: `3` · Referensi `https://jelajahriau.web.id`: `2`.
- Referensi `http://localhost:*` / `http://127.0.0.1:*`: **`0`**.
- Referensi secret (`BETTER_AUTH_SECRET`, `GOOGLE_CLIENT_SECRET`, `RESEND_API_KEY`, `OWM_API_KEY`) & kredensial dummy (`riau123`): **`0`**.
- Key identitas cuaca lokal (`cuaca_card_overline`): **`1`** (terkonfirmasi aktif di bundle produksi).

---

## 3. Daftar Skenario Pengujian & Status (PASS / FAIL / BLOCKED)

### A. Pengujian Langsung pada Production (`https://jelajahriau.web.id` & `https://api.jelajahriau.web.id`)

| ID | Skenario Pengujian | Metode Aktual | Status | Bukti / Catatan |
|---|---|---|---|---|
| `CFG-01` | Base URL API & Origin produksi di bundle live `main.dart.js` | Inspeksi bundle live `curl` | **PASS** | `api.jelajahriau.web.id` (`3`), `jelajahriau.web.id` (`2`), `0` `localhost` |
| `CFG-02` | Nol secret & nol password dummy (`riau123`) di bundle Web live | Inspeksi bundle live `grep` | **PASS** | `0` kemunculan |
| `PROD-WEB-01` | Website `https://jelajahriau.web.id/` & 20 aset kritis dapat diakses | Live HTTP `HEAD` (20 URL) + Playwright | **PASS** | `20/20` `HTTP/2 200`; `26/26` request browser `200`/`204` |
| `PROD-WEB-02` | Boot Flutter Web CanvasKit: Splash → LoginScreen | Playwright Chromium `156.0.8078.4` | **PASS** | Render bersih, `CLS = 0`, `0` console error, `0` page error |
| `PROD-WEB-03` | Refresh/direct-load subpath SPA `/jelajah/siak` | Playwright Chromium + Live HTTP | **PASS** | `HTTP 200`, URL tetap `/jelajah/siak`, Flutter boot normal (`semanticsCount: 22`, `overflowX: false`) |
| `PROD-WEB-04` | Validasi form Login (kosong & format tidak valid) + toggle password | Playwright Chromium pada `jelajahriau.web.id` | **PASS** | Pesan `Email wajib diisi`, `Password wajib diisi`, `Format email tidak valid`, `Password minimal 6 karakter`, eye toggle berfungsi, **`0` request POST dikirim ke backend** |
| `PROD-WEB-05` | Navigasi Login → Register & validasi form Register | Playwright Chromium pada `jelajahriau.web.id` | **PASS** | Split layout Heritage Green + Istana Siak tampil; validasi 4 field berfungsi dengan **`0` request backend**; logo Google 4 warna tampil pada Login & Register |
| `PROD-WEB-06` | Koneksi CORS Web Production ↔ Worker `GET /api/auth/get-session` | Playwright Network Inspector | **PASS** | `HTTP 200 application/json`, header `Access-Control-Allow-Origin: https://jelajahriau.web.id`, `Access-Control-Allow-Credentials: true` |
| `PROD-WEB-07` | Responsivitas Login & Register Live Production (`1440×900`, `768×1024`, `390×844`) | Playwright Chromium (7 screenshot live) | **PASS** | Desktop split-screen 42/58, Tablet & Mobile single-column card terpusat; **`overflowX: false`** di semua viewport |
| `PROD-WEB-08` | Alur pasca-login pada origin live `https://jelajahriau.web.id` (Homepage, 12 wilayah, Detail + `GET /api/weather` dari UI produksi, Favorit sync D1, Profil sync D1, Google OAuth) | Dibatasi Auth Gate + Kebijakan Audit | **BLOCKED** | `https://jelajahriau.web.id` mewajibkan akun Better Auth (`allowDummyAuth = false`) dan aturan melarang pembuatan akun produksi / pengiriman email verifikasi. Lihat prosedur manual §9 dan verifikasi suplemen CanvasKit §3.B. |
| `PROD-WTH-01` | `GET https://api.jelajahriau.web.id/api/weather` live untuk Bengkalis, Pekanbaru, Kepulauan Meranti, Indragiri Hilir | Live HTTP `GET` ke Worker `9e9c3262-...` | **PASS** | Seluruh `4/4` wilayah `HTTP 200` dengan koordinat tepat sesuai `kab_kota_data.dart` |

### B. Verifikasi Suplemen Browser Flutter Web (Chromium CanvasKit Release Lokal Mode P9/P12, Non-Produksi)

> **Catatan Kejujuran Ruang Lingkup:** Pengujian pada tabel §3.B ini dijalankan menggunakan **bundle Flutter Web release yang dikompilasi dari kode sumber identik ke direktori scratch** (`http://127.0.0.1:8765`, `env.json` lokal, `allowDummyAuth = true`) untuk memverifikasi rendering nyata CanvasKit, tile OpenStreetMap di browser, pergantian cuaca di UI Web, penyimpanan Web `localStorage`, dialog, dan tata letak responsif `1440×900` / `768×1024` / `390×844`. Hasil ini **bukan** pengganti pengujian sesi akun produksi `PROD-WEB-08` yang tetap berstatus `BLOCKED`.

| ID | Skenario Pengujian (Chromium Web Lokal) | Viewport | Status | Bukti / Catatan |
|---|---|---|---|---|
| `SUP-WEB-01` | Homepage & navigasi menu responsif (Top Canopy Bar / NavigationRail / NavigationBar) | `1440×900`, `768×1024`, `390×844` | **PASS** | Desktop: Top Canopy Bar + Pucuk Rebung; Tablet: NavigationRail kiri; Mobile: Bottom NavigationBar; `overflowX: false` |
| `SUP-WEB-02` | Daftar seluruh 12 kabupaten/kota Provinsi Riau pada Homepage | `1440×900` | **PASS** | Seluruh **`12 / 12` wilayah** terverifikasi tampil (`missing: []`) melalui scroll direktori 3 koridor |
| `SUP-WEB-03` | Pencarian wilayah (`"Hilir"`, `"Bengkalis"`, `"Pekanbaru"`, `"Meranti"`, `"Indragiri Hilir"`) | `1440×900` | **PASS** | Query `"Hilir"` menampilkan tepat `2` hasil (`Rokan Hilir`, `Indragiri Hilir`) dengan tombol `Reset` |
| `SUP-WEB-04` | Detail **Kabupaten Bengkalis** + Peta OSM + Cuaca Live | `1440×900`, `768×1024`, `390×844` | **PASS** | `CUACA KABUPATEN BENGKALIS · OPENWEATHER` (`30°C · Hujan sedang`, `74%`, `3.1 m/s`), `hasKotaDumaiLeak: false`, peta OSM Bengkalis + `© OpenStreetMap contributors` |
| `SUP-WEB-05` | Detail **Kota Pekanbaru** (perpindahan dari Bengkalis) | `1440×900` | **PASS** | `CUACA KOTA PEKANBARU · OPENWEATHER` (`25°C · Hujan sedang`, `100%`, `2.6 m/s`), **`hasStaleBengkalisWeather: false`**, peta OSM Pekanbaru |
| `SUP-WEB-06` | Detail **Kabupaten Kepulauan Meranti** | `1440×900` | **PASS** | `CUACA KABUPATEN KEPULAUAN MERANTI · OPENWEATHER` (`29°C · Hujan sedang`, `82%`, `1.9 m/s`), **`hasPontianKechilLeak: false`**, peta OSM Selatpanjang |
| `SUP-WEB-07` | Detail **Kabupaten Indragiri Hilir** | `1440×900` | **PASS** | `CUACA KABUPATEN INDRAGIRI HILIR · OPENWEATHER` (`30°C · Awan pecah`, `79%`, `1.1 m/s`), **`hasKualaTungkalLeak: false`**, peta OSM Tembilahan |
| `SUP-WEB-08` | Peta OpenStreetMap pada Chromium Web (CORS, HTTP tile, atribusi, kontrol zoom) | `1440×900`, `768×1024`, `390×844` | **PASS** | **`118 / 118` tile `tile.openstreetmap.org` mengembalikan `HTTP 200`** (`78` Desktop + `24` Tablet + `16` Mobile), `0` gagal, `0` error CORS |
| `SUP-WEB-09` | Favorit & persistensi Web `localStorage` | `1440×900` | **PASS** | Tambah Bengkalis & Meranti → badge Top Bar `Favorit (2)` → 2 kartu tampil di tab Favorit; `localStorage["jelajah_riau_favorites_v1"] = "[3,12]"` |
| `SUP-WEB-10` | Profil & Dialog Konfirmasi Logout | `1440×900` | **PASS** | Tab Profil tampil rapi (`admin`, `admin@jelajahriau.id`, Edit Nama, Keluar, kredit footer); Dialog `Keluar dari akun?` (`Batal` / `Keluar`) terpusat tanpa clipping |

### C. Pengujian Android & Otomatis (Tetap Berlaku dari Audit Sebelumnya)

| ID | Skenario Pengujian | Metode Aktual | Status | Bukti / Catatan |
|---|---|---|---|---|
| `AND-01` | `flutter analyze` & `flutter test -j 1` | CLI Lokal | **PASS** | `0 issues`, **`128 / 128` tests passed** (`126` lama + `2` UX polish) |
| `AND-02` | `flutter build apk --release` | CLI Lokal | **BLOCKED (By Design)** | Gagal cepat (`11.9s`) karena `android/key.properties` belum dibuat pemilik |
| `AND-03` | Android Emulator UI (Login, Home 12 wilayah, Search `"Hilir"`, 4 Detail, OSM, Cuaca, Favorit SQLite, Profil) | Android Emulator `emulator-5554` (mode lokal P12) | **PASS** | **9 screenshot nyata** terverifikasi visual; `adb logcat`: `0` crash / `0` unhandled exception |
| `AND-04` | Android ↔ Production Auth/Sync D1 | Dibatasi kebijakan audit | **BLOCKED (By Policy)** | Tidak membuat akun production tanpa persetujuan; `13/13` mock/widget test lulus |

---

## 4. Diagnostik Browser (Console, Network, Font, Gambar, Layout Shift)

### A. Live Production (`https://jelajahriau.web.id`)

| Metrik Diagnostik | Desktop `1440×900` | Tablet `768×1024` | Mobile `390×844` | Klasifikasi |
|---|---|---|---|---|
| **JavaScript Console Errors** | **`0`** | **`0`** | **`0`** | Bersih (0 error aplikasi) |
| **Uncaught Exceptions (`pageerror`)** | **`0`** | **`0`** | **`0`** | Bersih |
| **Console Warnings** | `4` *(WebGL driver)* | `0` | `0` | **Eksternal browser/driver headless**, bukan error aplikasi (lihat catatan di bawah) |
| **Total Network Requests** | `51` *(termasuk SPA `/jelajah/siak`)* · `26` *(sesi bersih)* | `25` | `25` | Seluruhnya sukses (`HTTP 200` / `204`) |
| **Failed Network Requests / HTTP ≥ 400** | **`0`** / **`0`** | **`0`** / **`0`** | **`0`** / **`0`** | Bersih |
| **Cumulative Layout Shift (CLS)** | **`0`** (`0` entri) | `0` | `0` | Stabil tanpa pergeseran tata letak |
| **Horizontal Overflow (`scrollWidth > innerWidth`)** | **`false`** (`1440/1440`) | **`false`** (`768/768`) | **`false`** (`390/390`) | Bebas overflow horizontal |
| **CORS `GET api.jelajahriau.web.id/api/auth/get-session`** | `HTTP 200` (`ACAO=https://jelajahriau.web.id`, `ACAC=true`) | `HTTP 200` | `HTTP 200` | Valid & aman |

**Pemisahan Error Aplikasi vs Eksternal Browser/Pihak Ketiga:**
- **Error Aplikasi:** **`0`** (tidak ada JS error, Dart exception, aset gagal, maupun HTTP 4xx/5xx).
- **Peringatan Driver Browser Eksternal (Non-Aplikasi):** Pada viewport Desktop muncul 4 pesan warning WebGL bawaan driver headless Chromium macOS (`GL Driver Message (OpenGL, Performance, GL_CLOSE_PATH_NV, High): GPU stall due to ReadPixels`). Pesan ini berasal dari renderer WebGL headless Chromium saat `screenshot`/CanvasKit readback dan bukan bug kode Jelajah Riau.
- **Verifikasi Font & Gambar pada Live Production (`26/26` `HTTP 200`/`204`):**
  - Font CanvasKit (`HTTP 200`): `PlayfairDisplay-{Regular,SemiBold,Bold}.ttf`, `Lato-{Regular,Medium,SemiBold,Bold}.ttf`, `MaterialIcons-Regular.otf`, `CupertinoIcons.ttf`, `AttributionLayerInfoIcons.ttf`, serta fallback `Roboto` (`fonts.gstatic.com`, `200`).
  - Gambar aset (`HTTP 200`): `bengkalis-pantai-pesona-rupat.jpg`, `siak-istana-sri-indrapura.jpg`, `splash-crest.png`, `splash-motif.png`, `google_g_logo.png`.
  - Layanan Cloudflare pihak ketiga: `static.cloudflareinsights.com/beacon.min.js` (`200`) dan `/cdn-cgi/rum` (`204`).

### B. Suplemen Chromium Web Lokal (Layar Pasca-Login + OSM + OpenWeather)
- **Console Errors:** **`0`** di Desktop, Tablet, dan Mobile.
- **Uncaught Exceptions (`pageerror`):** **`0`**.
- **Failed Network Requests / HTTP ≥ 400:** **`0`** / **`0`**.
- **Tile OpenStreetMap (`tile.openstreetmap.org`):** **`118 / 118` `HTTP 200`** (`78` Desktop untuk 4 kabupaten/kota, `24` Tablet, `16` Mobile), `0` gagal, `0` error CORS.
- **OpenWeather (`api.openweathermap.org` mode lokal `env.json`):** **`6 / 6` `HTTP 200`** (data + ikon cuaca).

---

## 5. Matriks Responsive Testing (`1440×900`, `768×1024`, `390×844`)

| Elemen UI | Desktop `1440×900` | Tablet `768×1024` | Mobile `390×844` | Hasil |
|---|---|---|---|---|
| **Overflow Horizontal** | `1440 / 1440` (`false`) | `768 / 768` (`false`) | `390 / 390` (`false`) | **PASS** |
| **Login & Register (Live Production)** | Split-screen 42% Heritage Green + arch photo & 58% Ivory card | Single-column centered card (`maxWidth: 480`), AppBar bersih di Register | Full-width card dengan padding 20px, tombol proporsional, tidak terpotong | **PASS** |
| **Navigasi Responsif (Suplemen Chromium)** | Top Editorial Canopy Bar (`Jelajah`, `Favorit (2)`, `Profil`, badge `12 Wilayah`, chip akun) | Material 3 `NavigationRail` kiri (`88px`) + crest Lancang Kuning | Bottom Material 3 `NavigationBar` (`Jelajah`, `Favorit`, `Profil`) | **PASS** |
| **Card, Gambar & Direktori 12 Wilayah** | Grid editorial + Siak arch Hero + Kuansing/Bengkalis/Pekanbaru + 3 koridor | Proporsional, tidak menumpuk, daftar koridor langsung terlihat | Ellipsis rapi pada deskripsi kartu Pekanbaru tanpa overflow | **PASS** |
| **Detail, Peta OSM & Cuaca** | Tata letak 2 kolom (kiri: Hero + Cuaca; kanan: Peta OSM + Monograf + Wikipedia/Telepon) muat 1 layar utuh | 1 kolom vertikal, header sticky `Bengkalis` saat scroll, Peta OSM & tombol jelas | 1 kolom vertikal nyaman dibaca, Peta OSM + kontrol `+`/`-`/recenter & tombol Wikipedia/Telepon sejajar rapi | **PASS** |
| **Dialog & Form** | Validasi Login/Register live tanpa tumpang tindih; Dialog `Keluar dari akun?` terpusat rapi | Validasi & form terpusat rapi | Form scrollable tanpa terpotong | **PASS** |

---

## 6. Bukti Hasil Uji Cuaca 4 Wilayah (API Production vs Browser Chromium vs Emulator Android)

| Wilayah (Dataset Lokal) | Koordinat Dataset | Live API Production `api.jelajahriau.web.id` (`owmName`) | Browser Chromium Web (Suplemen Lokal) | Android Emulator Nyata (`emulator-5554`) |
|---|---|---|---|---|
| **Kabupaten Bengkalis** | `1.4700, 102.1000` | `HTTP 200` · `owmName: "Kota Dumai"` | `CUACA KABUPATEN BENGKALIS · OPENWEATHER` · `30°C · Hujan sedang` (`74%`, `3.1 m/s`) · `Kota Dumai` tidak bocor | `CUACA KABUPATEN BENGKALIS · OPENWEATHER` · `30°C · Hujan sedang` (`73%`, `3.1 m/s`) |
| **Kota Pekanbaru** | `0.5071, 101.4478` | `HTTP 200` · `owmName: "Kota Pekanbaru"` | `CUACA KOTA PEKANBARU · OPENWEATHER` · `25°C · Hujan sedang` (`100%`, `2.6 m/s`) · tidak stale dari Bengkalis | `CUACA KOTA PEKANBARU · OPENWEATHER` · `26°C · Awan tersebar` (`94%`, `3.6 m/s`) |
| **Kabupaten Kepulauan Meranti** | `1.0100, 102.7100` | `HTTP 200` · `owmName: "Pontian Kechil"` *(Malaysia)* | `CUACA KABUPATEN KEPULAUAN MERANTI · OPENWEATHER` · `29°C · Hujan sedang` (`82%`, `1.9 m/s`) · `Pontian Kechil` tidak bocor | `CUACA KABUPATEN KEPULAUAN MERANTI · OPENWEATHER` · `29°C · Hujan sedang` (`83%`, `1.9 m/s`) |
| **Kabupaten Indragiri Hilir** | `-0.3300, 103.1500` | `HTTP 200` · `owmName: "Kuala Tungkal"` *(Jambi)* | `CUACA KABUPATEN INDRAGIRI HILIR · OPENWEATHER` · `30°C · Awan pecah` (`79%`, `1.1 m/s`) · `Kuala Tungkal` tidak bocor | `CUACA KABUPATEN INDRAGIRI HILIR · OPENWEATHER` · `30°C · Awan pecah` (`79%`, `1.1 m/s`) |

---

## 7. Indeks Lengkap Screenshot Bukti (`34` Berkas Terverifikasi Visual)

### A. Live Production Browser — `https://jelajahriau.web.id` (`7` Screenshot)
1. Desktop `1440×900` Login: `docs/testing/e2e/screenshots/web-prod-desktop-1440-login.png`
2. Desktop `1440×900` Validasi Form Login (sisi klien): `docs/testing/e2e/screenshots/web-prod-desktop-1440-login-validation.png`
3. Desktop `1440×900` Register: `docs/testing/e2e/screenshots/web-prod-desktop-1440-register.png`
4. Tablet `768×1024` Login: `docs/testing/e2e/screenshots/web-prod-tablet-768-login.png`
5. Tablet `768×1024` Register: `docs/testing/e2e/screenshots/web-prod-tablet-768-register.png`
6. Mobile `390×844` Login: `docs/testing/e2e/screenshots/web-prod-mobile-390-login.png`
7. Mobile `390×844` Register: `docs/testing/e2e/screenshots/web-prod-mobile-390-register.png`

### B. Suplemen Browser Chromium Flutter Web — Layar Pasca-Login Lokal Mode P9/P12 (`15` Screenshot)
8. Desktop `1440×900` Homepage: `docs/testing/e2e/screenshots/web-local-desktop-1440-home.png`
9. Desktop `1440×900` Pencarian `"Hilir"`: `docs/testing/e2e/screenshots/web-local-desktop-1440-search-hilir.png`
10. Desktop `1440×900` Detail Bengkalis (Cuaca + OSM): `docs/testing/e2e/screenshots/web-local-desktop-1440-detail-bengkalis.png`
11. Desktop `1440×900` Detail Pekanbaru (Cuaca + OSM): `docs/testing/e2e/screenshots/web-local-desktop-1440-detail-pekanbaru.png`
12. Desktop `1440×900` Detail Kepulauan Meranti (Cuaca + OSM): `docs/testing/e2e/screenshots/web-local-desktop-1440-detail-meranti.png`
13. Desktop `1440×900` Detail Indragiri Hilir (Cuaca + OSM): `docs/testing/e2e/screenshots/web-local-desktop-1440-detail-inhil.png`
14. Desktop `1440×900` Tab Favorit (`Favorit (2)`): `docs/testing/e2e/screenshots/web-local-desktop-1440-favorit.png`
15. Desktop `1440×900` Tab Profil: `docs/testing/e2e/screenshots/web-local-desktop-1440-profil.png`
16. Desktop `1440×900` Dialog Konfirmasi Logout: `docs/testing/e2e/screenshots/web-local-desktop-1440-dialog-logout.png`
17. Tablet `768×1024` Homepage (`NavigationRail`): `docs/testing/e2e/screenshots/web-local-tablet-768-home.png`
18. Tablet `768×1024` Detail Bengkalis (atas): `docs/testing/e2e/screenshots/web-local-tablet-768-detail-bengkalis.png`
19. Tablet `768×1024` Detail Bengkalis (scroll Peta OSM & aksi): `docs/testing/e2e/screenshots/web-local-tablet-768-detail-bengkalis-map.png`
20. Mobile `390×844` Homepage (`NavigationBar`): `docs/testing/e2e/screenshots/web-local-mobile-390-home.png`
21. Mobile `390×844` Detail Bengkalis (atas): `docs/testing/e2e/screenshots/web-local-mobile-390-detail-bengkalis.png`
22. Mobile `390×844` Detail Bengkalis (scroll Peta OSM & aksi): `docs/testing/e2e/screenshots/web-local-mobile-390-detail-bengkalis-map.png`

### C. Android Emulator Nyata — `emulator-5554` (`9` Screenshot)
23. Login: `docs/testing/e2e/screenshots/01-android-login.png`
24. Homepage: `docs/testing/e2e/screenshots/02-android-home.png`
25. Detail Bengkalis: `docs/testing/e2e/screenshots/03-android-detail-bengkalis.png`
26. Detail Pekanbaru: `docs/testing/e2e/screenshots/04-android-detail-pekanbaru.png`
27. Detail Kepulauan Meranti: `docs/testing/e2e/screenshots/05-android-detail-meranti.png`
28. Pencarian `"Hilir"`: `docs/testing/e2e/screenshots/06a-android-search-hilir.png`
29. Detail Indragiri Hilir: `docs/testing/e2e/screenshots/06-android-detail-inhil.png`
30. Tab Favorit (SQLite): `docs/testing/e2e/screenshots/07-android-favorit.png`
31. Tab Profil: `docs/testing/e2e/screenshots/08-android-profil.png`

### D. Verifikasi Visual Sesudah UX Polish Login & Register (Scratch Release Build Chromium — Belum Dideploy ke Produksi) (`3` Screenshot)
32. Desktop `1440×900` Login sesudah perbaikan (`nama@email.com`): `docs/testing/e2e/screenshots/web-after-ux-desktop-1440-login.png`
33. Mobile `390×844` Login sesudah perbaikan (`nama@email.com`): `docs/testing/e2e/screenshots/web-after-ux-mobile-390-login.png`
34. Desktop `1440×900` Register sesudah perbaikan (`Masukkan password` + helper `Minimal 6 karakter`): `docs/testing/e2e/screenshots/web-after-ux-desktop-1440-register.png`

---

## 8. Tahap UX Polish — Audit & Perbaikan Minor Login dan Registrasi

### A. Hasil Audit 7 Aspek UX Login & Registrasi

| Aspek UX | Kondisi Awal | Temuan & Tindakan |
|---|---|---|
| **1. Konsistensi Placeholder** | `LoginScreen` email memakai `'admin@jelajahriau.id'` (tidak konsisten dengan `RegisterScreen` `'nama@email.com'`); `RegisterScreen` password memakai `hintText: 'Minimal 6 karakter'` sekaligus `helperText: 'Minimal 6 karakter'` tepat di bawahnya (duplikat). | **DIPERBAIKI:** Email `LoginScreen` diganti menjadi `'nama@email.com'`; password `RegisterScreen` diganti menjadi `hintText: 'Masukkan password'` (konsisten dengan `LoginScreen`) sembari mempertahankan `helperText: 'Minimal 6 karakter'`. |
| **2. Label & Pesan Validasi** | Seluruh label (`Email`, `Password`, `Nama Lengkap`, `Konfirmasi Password`) dan pesan error di `lib/utils/validators.dart` jelas serta konsisten. | **OK — Dipertahankan utuh** (tidak mengubah validasi maupun alur autentikasi). |
| **3. Toggle Password** | Ikon mata & tooltip `Tampilkan`/`Sembunyikan password` berfungsi di Login & Register; namun tombol mata di `RegisterScreen` sebelumnya belum ikut dinonaktifkan saat `_isSubmitting`. | **DIPERBAIKI:** Tombol mata pada `RegisterScreen` ikut dinonaktifkan saat `_isSubmitting == true`. |
| **4. Loading State** | `LoginScreen` sudah menonaktifkan input/tombol + menampilkan spinner `'Memproses...'`. Sebaliknya, `RegisterScreen` sudah memiliki state `_isSubmitting`, tetapi **belum dihubungkan ke UI** (input, tombol `Daftar`, tombol Google, dan tombol `Masuk` tetap aktif tanpa indikator proses saat request registrasi produksi berjalan). | **DIPERBAIKI:** Menghubungkan `_isSubmitting` pada `RegisterScreen` ke `enabled: !_isSubmitting`, `disabledBorder`, spinner `'Memproses...'` pada tombol `Daftar`, serta menonaktifkan `GoogleSignInButton` dan tautan `Masuk` selama submit (mode simulasi lokal P9 tetap 100% identik karena `_isSubmitting` tetap `false`). |
| **5. Tombol Google** | `GoogleSignInButton` memakai logo resmi Google G 4 warna (`assets/images/google_g_logo.png`), tombol putih border tipis, tinggi `48dp`, label konsisten (`Lanjutkan dengan Google` / `Daftar dengan Google`). | **OK — Dipertahankan** (terhubung ke guard `_isSubmitting` di Register). |
| **6. Responsive Layout** | Desktop `1440×900` split 42/58 Heritage Green/Ivory; Tablet `768×1024` & Mobile `390×844` centered single-column card, `0` overflow horizontal. | **OK — Dipertahankan utuh.** |
| **7. Kontras & Keterbacaan** | Teks utama `#172722` pada `#FCFBF7` (`>14:1` AAA), tombol utama `#006A60` + putih (`~6.6:1` AA+), error `#BA1A1A` (`~6.2:1` AA+), teks panel kiri `#FFFCF6`/`#D7E4DE` pada `#174C3C` (`>7:1` AAA). | **OK — Memenuhi kontras baca tanpa perlu redesign tema.** |

### B. Ringkasan Berkas yang Dimodifikasi pada Tahap UX Polish
1. `lib/screens/login_screen.dart` — mengubah `hintText: 'admin@jelajahriau.id'` menjadi `hintText: 'nama@email.com'` (baris 505).
2. `lib/screens/register_screen.dart` — mengubah `hintText` password menjadi `'Masukkan password'` (mempertahankan `helperText: 'Minimal 6 karakter'`) dan menyambungkan state `_isSubmitting` ke input, border nonaktif, tombol mata, tombol `Daftar` (`Memproses...`), tombol Google, serta tautan `Masuk`.
3. `test/auth_sync_client_test.dart` — menambah 2 widget test UX polish (konsistensi placeholder Login/Register & loading state `RegisterScreen` saat submit produksi).
4. `docs/testing/E2E_PRODUCTION_AUDIT.md` — pembaruan dokumentasi audit, hasil regression test, dan bukti visual sebelum/sesudah.

### C. Hasil Regression Testing
- `flutter analyze`: **`No issues found!`** (`0 issues`, `3.4s`)
- `flutter test -j 1`: **`128 / 128` All tests passed!**
  - Sebelum UX polish: `126 / 126` lulus.
  - Tambahan test baru: `+2` widget test pada `test/auth_sync_client_test.dart`.
  - Sesudah UX polish: **`128 / 128` lulus** (`0` gagal, `0` regresi P8–P12/Peta/Web/Auth/Sync/Cuaca).

### D. Perbandingan Screenshot Sebelum & Sesudah

| Layar & Viewport | Sebelum (Live Production `bcaab951`) | Sesudah (Scratch Release Build Lokal — Belum Dideploy) | Perubahan Terverifikasi |
|---|---|---|---|
| **Desktop `1440×900` Login** | `docs/testing/e2e/screenshots/web-prod-desktop-1440-login.png` | `docs/testing/e2e/screenshots/web-after-ux-desktop-1440-login.png` | Placeholder email berubah dari `admin@jelajahriau.id` → `nama@email.com` |
| **Mobile `390×844` Login** | `docs/testing/e2e/screenshots/web-prod-mobile-390-login.png` | `docs/testing/e2e/screenshots/web-after-ux-mobile-390-login.png` | Placeholder email berubah dari `admin@jelajahriau.id` → `nama@email.com`, 0 overflow |
| **Desktop `1440×900` Register** | `docs/testing/e2e/screenshots/web-prod-desktop-1440-register.png` | `docs/testing/e2e/screenshots/web-after-ux-desktop-1440-register.png` | Duplikasi `Minimal 6 karakter` hilang: placeholder `Masukkan password` + helper `Minimal 6 karakter` di bawah field |

> **Catatan Deployment:** Sesuai batasan audit, perubahan UX polish ini **belum** di-build ke `build/web/` maupun di-deploy ke `https://jelajahriau.web.id` (bundle live tetap `bcaab951-eeab-483d-8a74-b16569d3dcbc`).

---

## 9. Prosedur Verifikasi Manual Terakhir untuk Skenario `BLOCKED` (`PROD-WEB-08`)

Satu-satunya skenario Web produksi yang masih `BLOCKED` adalah alur pasca-login pada origin live `https://jelajahriau.web.id` (karena keterbatasan kebijakan tidak membuat akun produksi). Saat pemilik menyetujui 1 akun uji produksi, jalankan verifikasi singkat berikut (~3 menit):

1. Buka `https://jelajahriau.web.id` di Chrome (DevTools tab **Console** & **Network** terbuka).
2. Login menggunakan 1 akun uji produksi (email terverifikasi atau **Lanjutkan dengan Google**).
3. Verifikasi `GET https://api.jelajahriau.web.id/api/auth/get-session` dan `GET /api/sync/favorites` mengembalikan `HTTP 200`.
4. Buka Detail **Bengkalis → Pekanbaru → Kepulauan Meranti → Indragiri Hilir**, pastikan Network memanggil `GET https://api.jelajahriau.web.id/api/weather?lat=...&lon=...` (`HTTP 200`, tanpa parameter `appid`), dan UI menampilkan nama kabupaten/kota lokal tanpa data stale.
5. Tambah 1 favorit & ubah nama profil, lalu lakukan **hard refresh (`Cmd+Shift+R`)** untuk memastikan data tetap bertahan dari Cloudflare D1.
6. Klik **Keluar**, pastikan sesi tercabut dan halaman kembali ke `LoginScreen`.

---

## 10. Prioritas Tindak Lanjut

1. **P1 (Uji 1 Akun Produksi Terkendali):** Jalankan prosedur §9 pada `https://jelajahriau.web.id` dan 1 uji lintas perangkat Android ↔ Web sebelum pembukaan uji coba 10–20 pengguna.
2. **P2 (Redeploy Web UX Polish):** Setelah disetujui pemilik, build ulang Flutter Web produksi dan deploy ke `jelajah-riau-web` agar perbaikan UX polish Login & Register (`nama@email.com`, hilangnya duplikasi hint password, dan loading state `RegisterScreen`) aktif di `https://jelajahriau.web.id`.
3. **P2 (Android Release Signing):** Buat `android/app/upload-keystore.jks` dan `android/key.properties` sesuai `docs/ANDROID_RELEASE_SIGNING.md` saat siap mendistribusikan APK sideload release.
4. **P3 (Pengamanan Tambahan Cloudflare):** Pertimbangkan menambah Cloudflare WAF Rate Limiting Rule pada zona `jelajahriau.web.id` untuk `/api/auth/*` dan `/api/weather` di atas rate limiter per-isolate Worker.
