# Final Release Readiness Audit — Jelajah Riau

**Tanggal Audit & Deploy Web:** 14 Desember 2026 (Deploy Web selesai `13:40:48 WIB` / `06:40:48 UTC`)
**Repository:** `jelajah-riau-app`
**Branch / HEAD:** `main` @ `f61d72b` *(seluruh perubahan pasca-`f61d72b` berada di working tree, belum di-commit/push sesuai batasan)*
**Target Production:**
- **Backend API (Cloudflare Worker):** `https://api.jelajahriau.web.id` — `jelajah-riau-api` (Version ID live tetap: `9e9c3262-d3b1-43b3-afa4-36e1021d1458`, tidak dideploy ulang)
- **Frontend Web (Cloudflare Workers Static Assets):** `https://jelajahriau.web.id` — `jelajah-riau-web` (Version ID live terbaru: **`40f45a10-3ce1-4690-8982-a87fdcb0fb5c`**, menggantikan `bcaab951-eeab-483d-8a74-b16569d3dcbc`)
- **Database:** Cloudflare D1 `jelajah-riau-db` (migrasi `0001_init.sql` aktif)

---

## 1. Ringkasan Status Release

| Domain Audit | Status | Ringkasan Bukti Aktual |
|---|---|---|
| **Audit Git & Kebersihan Repository** | **PASS** | `24` berkas termodifikasi (`+3424/-875`), `109` berkas baru belum terlacak; `git diff --check` bersih (`0` isu whitespace/konflik); `env.json`, `android/key.properties`, `.dev.vars`, `.jks`, `node_modules`, `.wrangler` seluruhnya terabaikan `.gitignore` (`0` berkas rahasia ikut terlacak). |
| **Flutter Static Analysis & Unit/Widget Tests** | **PASS** | `flutter analyze`: **`0 issues`** (`3.1s`); `flutter test -j 1`: **`128 / 128` All tests passed!** (`126` test lama + `2` test UX polish Login/Register). |
| **Flutter Web Production Build & Deployment (`jelajah-riau-web`)** | **PASS (DEPLOYED)** | Build produksi `build/web/` (`26.7s`, `main.dart.js` `2.8 MB`, SHA-256 `c1482d1634fc...`, `0` localhost/secret/dummy/`admin@jelajahriau.id`) berhasil dideploy via `wrangler.jsonc` root (`Version ID: 40f45a10-3ce1-4690-8982-a87fdcb0fb5c`, `2026-12-14T06:40:48Z`). |
| **Verifikasi Pasca-Deploy Live Web (`https://jelajahriau.web.id`)** | **PASS** | Homepage & `/jelajah/siak` `HTTP/2 200`; SHA-256 live `main.dart.js` identik dengan build lokal; Playwright Chromium (`1440×900`, `768×1024`, `390×844`) memverifikasi Login/Register tampil, placeholder `nama@email.com` & `Masukkan password`, helper `Minimal 6 karakter`, `overflowX: false`, `0` console error, `0` failed request, Weather API `4/4` `HTTP 200`, Worker tetap `9e9c3262-...`. |
| **Backend Worker (Typecheck, Vitest, Wrangler Dry-Run)** | **PASS** | `npm run typecheck` (`0` error); `npm test` (`19/19` lulus: `geo.test.ts` 9/9 + `api.test.ts` 10/10); `wrangler deploy --config wrangler.toml --dry-run`: `2492.26 KiB` (`443.59 KiB` gzip), binding D1 & env tepat, BIG GeoJSON (`TASWIL50000`, `Kepulauan Meranti`, `isPointInRiau`) terverifikasi ikut terbundel di `index.js`. |
| **Integrasi Live Production API, Geospasial & CORS** | **PASS** | `/api/health` `HTTP 200` (`status: ok`, semua fitur aktif); `/api/weather` `4/4` wilayah uji Riau `HTTP 200` (Bengkalis, Pekanbaru, Kepulauan Meranti, Indragiri Hilir); `5/5` titik luar Riau (Jambi, Padang/Sumbar, Medan/Sumut, Batam/Kepri, Singapura) ditolak `HTTP 400`; CORS `/api/auth/get-session` menerima `https://jelajahriau.web.id` (`ACAO` + `ACAC: true`) dan menolak origin asing (`https://evil.example.com`). |
| **Konsistensi UX Login/Register & Responsivitas 3 Viewport** | **PASS** | Terverifikasi pada bundle RC via Playwright Chromium (`1440×900`, `768×1024`, `390×844`): Login & Register konsisten memakai `nama@email.com` + `Masukkan password` (`admin@jelajahriau.id` = `0`), helper `Minimal 6 karakter` tanpa duplikasi, loading state `_isSubmitting` aktif di keduanya, `overflowX: false`, `pageErrors: 0`. |
| **Android Emulator E2E (Mode Lokal P12)** | **PASS** | Terverifikasi pada `emulator-5554` (`1080×2400`): Login, Home 12 wilayah, pencarian `"Hilir"`, 4 Detail wilayah + OSM + Cuaca nama lokal, Favorit SQLite, Profil, `0` crash / `0` unhandled exception (`docs/testing/E2E_PRODUCTION_AUDIT.md`). |
| **Android APK Release Signed Build** | **BLOCKED (By Design)** | `android/key.properties` belum dibuat pemilik proyek (signing sengaja ditunda karena bukan prioritas UAS; guard Gradle melarang fallback debug). |
| **Live Production Web Post-Login E2E (Akun Produksi)** | **BLOCKED (By Policy)** | `https://jelajahriau.web.id` mewajibkan sesi Better Auth (`allowDummyAuth = false`) dan kebijakan audit melarang pembuatan akun produksi / pengiriman email verifikasi tanpa persetujuan. |

**Status Release Saat Ini:** **PRODUCTION WEB TERPUBLIKASI & TERVERIFIKASI (`40f45a10-3ce1-4690-8982-a87fdcb0fb5c`)** — Backend Worker (`9e9c3262-...`) dan Frontend Web (`40f45a10-...`) kini 100% sinkron dengan seluruh perbaikan geospasial BIG 1:50.000, cuaca, dan UX polish Login/Register (`147 / 147` automated tests lulus). Kondisi yang masih tersisa: (1) 1 smoke test manual pasca-login dengan akun uji yang disetujui pemilik, (2) commit checkpoint Git pada branch `main`, dan (3) keystore Android jika ingin distribusi sideload APK release.

---

## 2. Daftar Perubahan Sejak Deployment Terakhir

### A. Status Sinkronisasi Terhadap Deployment Live Saat Ini
| Komponen | Versi Live Production | Perubahan Lokal Belum Dideploy | Perlu Redeploy? |
|---|---|---|---|
| **Backend Worker (`jelajah-riau-api`)** | `9e9c3262-d3b1-43b3-afa4-36e1021d1458` *(sudah memuat validasi geospasial BIG 1:50.000)* | **Tidak ada perubahan kode backend** sejak deploy `9e9c3262-...` | **Tidak perlu** (live sudah sinkron dengan kode working tree) |
| **Frontend Flutter Web (`jelajah-riau-web`)** | `40f45a10-3ce1-4690-8982-a87fdcb0fb5c` *(dideploy `2026-12-14T06:40:48Z`, sudah memuat fix cuaca & UX polish Login/Register)* | **Tidak ada perubahan kode Web yang tertinggal** | **Sudah sinkron (Live)** |

### B. Ringkasan Lengkap Perubahan Sejak Commit Git Terakhir (`f61d72b`)
Seluruh pekerjaan besar berikut berada di working tree `main` (belum di-commit) dan terverifikasi lengkap tanpa ada yang tertinggal:
1. **Peta Interaktif OpenStreetMap:** `flutter_map 8.4.0`, `latlong2 0.10.1`, `lib/widgets/lokasi_peta_card.dart`, `test/peta_lokasi_test.dart`, integrasi di `DetailScreen` dengan tombol Google Maps & atribusi OSM.
2. **Adaptasi Cross-Platform Flutter Web & Responsivitas V4 Concept B:** `lib/utils/responsive_layout.dart`, `lib/data/platform_storage_*`, `lib/data/web_storage.dart`, `lib/data/web_kv_store*`, `lib/services/http_client_factory*`, `lib/utils/network_error_*`, `web/index.html`, `web/manifest.json`, `web/_headers`, `wrangler.jsonc`, `lib/main.dart` (SPA subpath handling), `test/web_responsive_v4_test.dart`, serta pembaruan desain FigCraft & ekspor Web/Auth.
3. **Backend Cloudflare Workers + D1 + Better Auth + Keamanan:** `backend/` (`src/auth.ts`, `src/index.ts`, `src/routes/sync.ts`, `src/routes/weather.ts`, `src/middleware/rate-limit.ts`, `migrations/0001_init.sql`, `wrangler.toml`), Flutter `AuthService`, `SyncService`, `SessionStorage`, `AndroidAuthCallbackBridge` (Keystore AES-256-GCM + deep link `jelajahriau://auth/callback`), logo resmi Google 4 warna (`assets/images/google_g_logo.png`, `lib/widgets/google_sign_in_button.dart`), dan `test/auth_sync_client_test.dart`.
4. **Integrasi Cuaca Akurat & Validasi Geospasial BIG 1:50.000:**
   - Frontend: `CuacaCard` & `DetailScreen` memakai `namaLokasi: kabKota.namaLengkap` (`cuaca_card_overline`), bukan `name` dari OpenWeather.
   - Backend: `backend/src/data/riau-boundary.geojson.json` (`80.7 KB`, 12 kab/kota, 83 poligon resmi BIG `TASWIL50000`), `backend/src/geo/point-in-polygon.ts`, `backend/src/geo/riau-boundary.ts` (toleransi `0°` di seluruh perbatasan darat Sumbar/Jambi/Sumut, toleransi pesisir sempit `0.0035°` khusus Bengkalis/Kepulauan Meranti/Kota Dumai), `backend/test/geo.test.ts`, dan `docs/technical/RIAU_BOUNDARY_DATA.md`.
5. **UX Polish Login & Registrasi:**
   - `lib/screens/login_screen.dart`: `hintText: 'admin@jelajahriau.id'` → `'nama@email.com'`.
   - `lib/screens/register_screen.dart`: `hintText` password → `'Masukkan password'` (mempertahankan `helperText: 'Minimal 6 karakter'`) + paritas loading state `_isSubmitting` (`Memproses...`, input/tombol nonaktif, `disabledBorder`).
   - `test/auth_sync_client_test.dart`: `+2` widget test UX polish.
6. **Android Release Signing Guard:** `android/app/build.gradle.kts` fail-fast jika `android/key.properties` tidak tersedia (tanpa fallback debug keystore) + panduan `docs/ANDROID_RELEASE_SIGNING.md`.
7. **Dokumentasi Audit & Bukti Pengujian:** `ROADMAP.md`, `docs/SPRINT_72_HOURS.md`, `docs/PRE_DEPLOYMENT_AUDIT.md`, `docs/DEPLOYMENT.md`, `docs/FINAL_TEST_REPORT.md`, `docs/VIDEO_DEMO_SCRIPT.md`, `docs/testing/E2E_PRODUCTION_AUDIT.md`, `docs/testing/e2e/screenshots/` (`34` screenshot), dan dokumen ini (`docs/release/RELEASE_READINESS.md`).

---

## 3. Hasil Seluruh Pengujian

| Suite / Pengujian | Perintah / Metode | Hasil Aktual | Status |
|---|---|---|---|
| **Flutter Static Analysis** | `flutter analyze` | `No issues found!` (`3.1s`) | **PASS** |
| **Flutter Automated Regression Suite** | `flutter test -j 1` | **`128 / 128` All tests passed!** (`57s`, 0 gagal) | **PASS** |
| **Flutter Web Production RC Build (Scratch)** | `flutter build web --release --output .../scratch/release-readiness-web` dengan `APP_ENV=production`, `API_BASE_URL`, `WEB_APP_ORIGIN` | Berhasil (`27.2s`), `main.dart.js` `2.8 MB`, `0` localhost/secret/dummy/`admin@jelajahriau.id`, `build/web/` repo tetap utuh (`SHA-256` identik) | **PASS** |
| **Backend TypeScript Check** | `cd backend && npm run typecheck` | `tsc --noEmit` exit `0` (`0` error) | **PASS** |
| **Backend Vitest Suite** | `cd backend && npm test` | **`19 / 19` passed** (`test/geo.test.ts` 9/9 + `test/api.test.ts` 10/10, `1.05s`) | **PASS** |
| **Worker Bundle Dry-Run** | `cd backend && npx wrangler deploy --config wrangler.toml --dry-run` | Exit `0`, `2492.26 KiB` (`443.59 KiB` gzip), `TASWIL50000` (`1`), `Kepulauan Meranti` (`2`), `isPointInRiau` (`3`) terbundel | **PASS** |
| **Live Production Healthcheck** | `GET https://api.jelajahriau.web.id/api/health` | `HTTP 200`, `status: ok`, semua provider auth & weather proxy `true` | **PASS** |
| **Live Production Weather (4 Wilayah Riau)** | `GET https://api.jelajahriau.web.id/api/weather` | Bengkalis (`HTTP 200`, `30.91°C`), Pekanbaru (`HTTP 200`, `27.15°C`), Kepulauan Meranti (`HTTP 200`, `31.97°C`), Indragiri Hilir (`HTTP 200`, `31°C`) | **PASS** |
| **Live Production Boundary Negative (5 Luar Riau)** | `GET https://api.jelajahriau.web.id/api/weather` | Jambi, Padang (Sumbar), Medan (Sumut), Batam (Kepri), Singapura — seluruhnya **`HTTP 400`** | **PASS** |
| **Live Production CORS Policy** | `GET /api/auth/get-session` dengan origin tepercaya vs asing | `https://jelajahriau.web.id` → `ACAO` + `ACAC: true` + `Vary: Origin`; `https://evil.example.com` → tanpa `ACAO` | **PASS** |
| **RC Web Playwright Chromium 3 Viewport** | Playwright Chromium `156.0.8078.4` (`1440×900`, `768×1024`, `390×844`) | Login & Register di 3 viewport: `overflowX: false`, `hasNamaEmail: true`, `hasAdminEmail: false`, `hasMasukkanPwd: true`, `hasMin6Helper: true`, `pageErrors: 0` | **PASS** |
| **Git Diff Whitespace & Secret Hygiene** | `git diff --check` & inspeksi untracked | `DIFF_CHECK_CLEAN`; `0` berkas `.env`/`.dev.vars`/`.jks`/`key.properties` terlacak | **PASS** |
| **Android APK Release Signed Build** | Cek `android/key.properties` | Tidak tersedia (`NO_ANDROID_KEY_PROPERTIES`) — build release dilewati sesuai aturan | **BLOCKED (By Design)** |
| **Live Production Post-Login Account E2E** | Origin `https://jelajahriau.web.id` | Dibatasi Auth Gate + larangan membuat akun produksi/email | **BLOCKED (By Policy)** |

---

## 4. Status Android & Web

### A. Status Flutter Web (Sudah Dideploy & Aktif di Production)
- **Web Deployment Metadata:**
  - **Resource Cloudflare:** `jelajah-riau-web` (`wrangler.jsonc` root) → custom domain `https://jelajahriau.web.id`
  - **Web Deployment Version ID:** `40f45a10-3ce1-4690-8982-a87fdcb0fb5c` (sebelumnya `bcaab951-eeab-483d-8a74-b16569d3dcbc`)
  - **Waktu Deployment:** `2026-12-14T06:40:31Z` – `2026-12-14T06:40:48Z` UTC (`13:40:31` – `13:40:48` WIB)
  - **Aset Terunggah:** `2` berkas baru/berubah (`/flutter_bootstrap.js`, `/main.dart.js`), `62` aset tetap tersimpan di Cloudflare, `build/web/_headers` (`477 B`) aktif.
- **Keamanan Bundle Produksi (`build/web/main.dart.js`, `2.8 MB`, SHA-256 `c1482d1634fc3b494bb6f34798af75b54ac8a9a1775d7db64cd0c2d0590d191c`):**
  - `https://api.jelajahriau.web.id`: `3` referensi · `https://jelajahriau.web.id`: `2` referensi.
  - `localhost` / `127.0.0.1`: **`0`** · `riau123`: **`0`** · `admin@jelajahriau.id`: **`0`** · nama secret: **`0`**.
  - `nama@email.com`: `2` (Login + Register) · `cuaca_card_overline`: `1`.
  - SHA-256 `https://jelajahriau.web.id/main.dart.js` live terverifikasi **bit-for-bit identik** dengan `build/web/main.dart.js`.

### A.1. Hasil Smoke Test Pasca-Deploy Live (`https://jelajahriau.web.id`)

| Pemeriksaan Pasca-Deploy | Hasil Aktual | Status |
|---|---|---|
| **Homepage `HTTP 200` & Security Headers** | `HTTP/2 200 text/html`, `x-frame-options: DENY`, `x-content-type-options: nosniff`, `referrer-policy: strict-origin-when-cross-origin` | **PASS** |
| **SPA Subpath `/jelajah/siak`** | `HTTP/2 200 text/html` | **PASS** |
| **Integritas Live Bundle `main.dart.js`** | SHA-256 live = SHA-256 lokal (`c1482d16...`) | **PASS** |
| **Login & Register Tampil Live** | Desktop (`1440×900`), Tablet (`768×1024`), Mobile (`390×844`): Login `2` input + Google button; Register `4` input + Google button | **PASS** |
| **Placeholder Email Login & Register** | `hasNamaEmail: true`, **`hasAdminEmail: false`** di semua viewport | **PASS** |
| **Placeholder Password & Helper Register** | `hasMasukkanPassword: true` (Login & Register), `hasMin6Helper: true` (Register) | **PASS** |
| **Responsive 3 Viewport (`1440×900`, `768×1024`, `390×844`)** | `overflowX: false` di Login & Register pada seluruh 3 viewport | **PASS** |
| **Console Error, Page Error & Network** | **`0` console error**, **`0` page error**, **`0` failed request**, **`0` HTTP ≥ 400**; `GET api.jelajahriau.web.id/api/auth/get-session` `HTTP 200` (`ACAO: https://jelajahriau.web.id`) | **PASS** |
| **API Cuaca & Geospasial Production** | `/api/health` `200`; Bengkalis, Pekanbaru, Kepulauan Meranti, Indragiri Hilir `HTTP 200`; Jambi & Singapura `HTTP 400` | **PASS** |
| **Backend Worker Version Tetap Sama** | `wrangler deployments list --config backend/wrangler.toml`: tetap `(100%) 9e9c3262-d3b1-43b3-afa4-36e1021d1458` (`2026-12-14T04:45:23.273Z`) | **PASS** |
| **Screenshot Live Pasca-Deploy** | `docs/testing/e2e/screenshots/web-postdeploy-{desktop-1440-login,desktop-1440-register,mobile-390-login}.png` (3 berkas terverifikasi visual) | **PASS** |
| **Alur Pasca-Login Akun Produksi Live** | Tidak dijalankan (larangan membuat akun produksi & mengirim email verifikasi) | **BLOCKED (By Policy)** |

### B. Status Android (Siap Uji Debug / Menunggu Keystore untuk Sideload Release)
- **Kualitas Kode & Emulator:** `flutter analyze` bersih (`0 issues`), `128/128` test lulus, APK debug terverifikasi nyata di `emulator-5554` (`0` crash, `0` unhandled exception, 9 screenshot bukti).
- **Release Signing (`BLOCKED By Design`):** `android/key.properties` dan `android/app/upload-keystore.jks` sengaja belum dibuat pemilik. Guard di `android/app/build.gradle.kts` memastikan release build tidak pernah diam-diam memakai debug key.

---

## 5. Status Backend (`jelajah-riau-api`)

- **Deployment Live:** Aktif di `https://api.jelajahriau.web.id` (`Version ID: 9e9c3262-d3b1-43b3-afa4-36e1021d1458`).
- **Sinkronisasi Kode:** Kode di `backend/` sudah identik dengan deployment live terakhir; `npm run typecheck` (`0` error), `npm test` (`19/19` lulus), dan `wrangler deploy --config wrangler.toml --dry-run` (`2492.26 KiB` / `443.59 KiB` gzip) seluruhnya lulus.
- **Validasi Geospasial BIG 1:50.000:** Aset lokal `backend/src/data/riau-boundary.geojson.json` (83 poligon, 12 kab/kota) beserta `isPointInRiau` terverifikasi ikut terbundel dalam `index.js` hasil dry-run dan aktif di production (`4/4` titik Riau `HTTP 200`, `5/5` titik luar Riau `HTTP 400`).
- **Database & Secrets:** D1 `jelajah-riau-db` dan seluruh 5 secrets Cloudflare aktif (diverifikasi melalui `/api/health`: `authSecretConfigured`, `googleOAuthConfigured`, `emailVerificationConfigured`, `weatherProxyConfigured` semuanya `true`).
- **CORS & Auth:** Origin whitelist ketat aktif (`https://jelajahriau.web.id` diizinkan dengan credentials; origin asing tidak mendapat header `Access-Control-Allow-Origin`).

---

## 6. Daftar Known Limitations

1. **Alur Pasca-Login Akun Produksi Live Belum Diuji dari Browser (`BLOCKED By Policy`):** Registrasi nyata, email verifikasi Resend, Google OAuth live, dan sinkronisasi D1 lintas perangkat belum dijalankan secara live pada origin `https://jelajahriau.web.id` karena larangan membuat akun produksi selama audit. Seluruh kontrak klien/server sudah teruji melalui `15/15` unit/widget test (`test/auth_sync_client_test.dart`) dan `10/10` backend test (`backend/test/api.test.ts`).
2. **Android APK Release Signed Belum Dibangun (`BLOCKED By Design`):** Menunggu pemilik membuat `android/app/upload-keystore.jks` & `android/key.properties` sesuai `docs/ANDROID_RELEASE_SIGNING.md` (tidak memengaruhi rilis Flutter Web maupun pengujian Android debug).
3. **Rate Limiter Worker Bersifat Per-Isolate:** `backend/src/middleware/rate-limit.ts` membatasi lonjakan trafik pada tiap isolate Cloudflare Workers. Untuk skala di atas uji coba 10–20 pengguna, disarankan menambah Cloudflare WAF Rate Limiting Rule di tingkat zona.
4. **Working Tree Git Belum Di-commit:** Seluruh perubahan pasca-`f61d72b` masih berada di working tree `main` (belum di-commit/push sesuai batasan). Disarankan membuat commit checkpoint terstruktur setelah verifikasi akhir.

---

## 7. Daftar File yang Berubah di Working Tree

### A. Berkas Termodifikasi (`24` Berkas)
- **Konfigurasi & Dependensi:** `.gitignore`, `pubspec.yaml`, `pubspec.lock`, `web/index.html`, `web/manifest.json`, `linux/flutter/generated_plugins.cmake`, `windows/flutter/generated_plugins.cmake`
- **Android:** `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/id/ac/jelajahriau/jelajah_riau/MainActivity.kt`
- **Flutter Source (`lib/`):** `lib/main.dart`, `lib/data/db_helper.dart`, `lib/providers/favorit_provider.dart`, `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart`, `lib/screens/favorit_screen.dart`, `lib/screens/home_screen.dart`, `lib/screens/login_screen.dart`, `lib/screens/profil_screen.dart`, `lib/screens/register_screen.dart`, `lib/services/cuaca_service.dart`, `lib/widgets/cuaca_card.dart`
- **Pengujian & Desain:** `test/p12_cuaca_test.dart`, `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft`

### B. Berkas Baru Belum Terlacak (`109` Berkas + Dokumen Ini)
- **Backend (`18` berkas):** `backend/.dev.vars.example`, `backend/.gitignore`, `backend/migrations/0001_init.sql`, `backend/package.json`, `backend/package-lock.json`, `backend/tsconfig.json`, `backend/wrangler.toml`, `backend/src/{auth,env,index}.ts`, `backend/src/data/riau-boundary.geojson.json`, `backend/src/geo/{point-in-polygon,riau-boundary}.ts`, `backend/src/middleware/rate-limit.ts`, `backend/src/routes/{sync,weather}.ts`, `backend/test/{api,geo}.test.ts`
- **Flutter Source & Web Hosting (`22` berkas):** `wrangler.jsonc`, `web/_headers`, `assets/images/google_g_logo.png`, `lib/config/app_config.dart`, `lib/data/{platform_storage_factory,platform_storage_io,platform_storage_web,storage_contracts,web_kv_store,web_kv_store_browser,web_kv_store_stub,web_storage}.dart`, `lib/services/{android_auth_callback,auth_service,http_client_factory,http_client_factory_io,http_client_factory_web,session_storage,sync_service}.dart`, `lib/utils/{network_error_helper,network_error_io,network_error_web,responsive_layout}.dart`, `lib/widgets/{google_sign_in_button,lokasi_peta_card}.dart`
- **Pengujian Baru (`3` berkas):** `test/auth_sync_client_test.dart`, `test/peta_lokasi_test.dart`, `test/web_responsive_v4_test.dart`
- **Dokumentasi, Desain & Bukti E2E (`66` berkas + `docs/release/RELEASE_READINESS.md`):** `ROADMAP.md`, `docs/{ANDROID_RELEASE_SIGNING,DEPLOYMENT,FINAL_TEST_REPORT,PRE_DEPLOYMENT_AUDIT,SPRINT_72_HOURS,VIDEO_DEMO_SCRIPT}.md`, `docs/design/v4-hybrid-melayu/WEB_UI_UX_SPECIFICATION.md`, `docs/technical/RIAU_BOUNDARY_DATA.md`, `docs/testing/E2E_PRODUCTION_AUDIT.md`, `docs/testing/e2e/screenshots/` (`34` PNG), `design/v4-hybrid-melayu/{assets,exports/auth,exports/web}/`, dan `docs/release/RELEASE_READINESS.md`.

> **Verifikasi Preservasi:** Seluruh dokumentasi dan bukti praktikum `docs/testing/P08/` sampai `docs/testing/P12/` serta `BRIEF.md` terverifikasi tetap utuh dan tidak dihapus maupun diubah.

---

## 8. Tindak Lanjut Pasca-Deployment Web

**Status Publikasi:** Flutter Web (`40f45a10-3ce1-4690-8982-a87fdcb0fb5c`) dan Backend Worker (`9e9c3262-d3b1-43b3-afa4-36e1021d1458`) telah live dan terverifikasi pada `https://jelajahriau.web.id` dan `https://api.jelajahriau.web.id`.

Langkah opsional berikutnya sesuai keputusan pemilik:
1. **Jalankan 1 Smoke Test Manual Pasca-Login** pada `https://jelajahriau.web.id` menggunakan 1 akun uji produksi yang disetujui pemilik (mengikuti prosedur §9 di `docs/testing/E2E_PRODUCTION_AUDIT.md`) untuk menutup status `BLOCKED (By Policy)` sebelum uji coba 10–20 pengguna.
2. **Buat Commit Checkpoint Git** pada branch `main` (memastikan `env.json`, `backend/.dev.vars`, dan `android/key.properties` tetap terabaikan `.gitignore`).
3. **Opsional (Distribusi Sideload Android):** Konfigurasikan `android/app/upload-keystore.jks` dan `android/key.properties` sesuai `docs/ANDROID_RELEASE_SIGNING.md` untuk menghasilkan APK release bertanda tangan.
