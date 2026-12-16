# ROADMAP — Jelajah Riau (Android + Flutter Web + Cloudflare Backend)

**Pembaruan Terakhir:** 15 Desember 2026
**Baseline Git:** Branch `main`, commit `f61d72b` (+ seluruh perubahan terverifikasi di working tree, menunggu persetujuan commit)
**Domain Live:** `https://jelajahriau.web.id` (`jelajah-riau-web`, Version `e83d110a-1566-4f32-bd63-b3fbb1b6ce8f`) & `https://api.jelajahriau.web.id` (`jelajah-riau-api`, Version `65c84d04-bd75-4e8b-a883-5981989de5ef`)
**Database Live:** Cloudflare D1 `jelajah-riau-db` (binding `DB`)
**Target Uji Coba Awal:** 10–20 pengguna nyata pada Cloudflare Free Plan (tanpa VPS)

---

## 1. Status Audit Aktual (Terverifikasi dari Kode & Pengujian)

| Area / Fitur | Status Aktual | Bukti Verifikasi |
|---|---|---|
| **P8 — Daftar 12 Kab/Kota & Pencarian** | **SELESAI** | `lib/screens/daftar_screen.dart`, `lib/data/kab_kota_data.dart`, lulus `flutter test` (`102/102`). |
| **P9 — Autentikasi Form & Validasi Lokal** | **SELESAI (Lokal/Akademik)** | `lib/screens/login_screen.dart`, `register_screen.dart`, `validators.dart`. Masih dummy (`admin@jelajahriau.id` / `riau123`) — **wajib diganti backend Better Auth untuk produksi**. |
| **P10 — Navigasi 3 Tab, Profil, Edit Nama, Logout** | **SELESAI (State Memori)** | `home_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`. **Belum persisten** setelah tutup aplikasi (`setState` lokal). |
| **P11 — Favorit SQLite + Wikipedia + Telepon** | **SELESAI (Android)** | `lib/data/db_helper.dart` (`FavoritStorage`), `lib/providers/favorit_provider.dart`, 8/8 kasus Android PASS. **Belum ada implementasi penyimpanan Web** (`sqflite` tidak jalan di browser). |
| **P12 — Cuaca OpenWeather** | **SELESAI (Android)** | `lib/services/cuaca_service.dart`, `lib/widgets/cuaca_card.dart`. **2 masalah Web:** mengimpor `dart:io` (`SocketException`) dan belum ada proxy backend agar API key tidak masuk bundle JS Web. |
| **Desain V4 Concept B + Web + Google Sign-In** | **SELESAI** | Master `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft` (Page 06: 13 artboard Web; Page 07: 2 artboard Android Auth), 0 high audit issues, logo resmi Google 4 warna (`assets/google-g-official.png`). |
| **Peta Interaktif OpenStreetMap (`flutter_map`)** | **SELESAI (M1 PASS)** | `lib/widgets/lokasi_peta_card.dart` kini memakai `BuiltInMapCachingProvider` (100 MB, menghormati header HTTP OSM) pada runtime produksi + header `User-Agent` aman untuk Web/Android (`MAP-06` PASS). |
| **Flutter Web Responsive & Build Web** | **SELESAI (M2 PASS)** | `ResponsiveLayout` (Desktop `1440` Canopy Bar + 2-col Detail + Split Auth + 3-col Favorit + 2-col Profil; Tablet `768` `NavigationRail`; Mobile `<600` Concept B), `WebFavoritStorage` + `WebProfilStorage`, `CuacaService` Web-safe proxy, `flutter build web --release` PASS, `7/7` test Web PASS. |
| **Backend Cloudflare Workers + D1 + Better Auth** | **LIVE (`api.jelajahriau.web.id`)** | Worker `jelajah-riau-api` Version `1d5658f1-7dd4-45b3-af00-ab7ef80f7a21` aktif (`HTTP/2 200` `/api/health`, CORS & guard `401` terverifikasi live, D1 remote 6 tabel terverifikasi); `tsc --noEmit` 0 error, `9/9` Vitest PASS. |
| **Integrasi Auth, Session & Sinkronisasi Klien Flutter** | **SELESAI (Lokal/Mock PASS · Live menunggu Secrets)** | `AppConfig` (compile-time `const bool` men-tree-shake dummy auth), AndroidKeyStore AES-256-GCM + deep link `jelajahriau://auth/callback`, Web `BrowserClient(withCredentials: true)`, isolasi lintas-akun, logout revocation (`13/13` test klien PASS, total `124/124` Flutter test PASS). |
| **Deployment Produksi (`jelajahriau.web.id` & `api.jelajahriau.web.id`)** | **INFRASTRUKTUR LIVE · SECRETS BLOCKED (M5)** | D1, Worker `jelajah-riau-api` (`https://api.jelajahriau.web.id`), dan Web `jelajah-riau-web` (`https://jelajahriau.web.id`, SPA `200 OK`) sudah LIVE. Aktivasi live Auth, Weather Proxy, Google OAuth, dan Email Verification menunggu pemasangan 5 Cloudflare Secrets oleh pemilik (`wrangler secret put`). |

---

## 2. Daftar Milestone Sprint 72 Jam

### Milestone 1 — Perbaikan HTTP Caching Peta OpenStreetMap
- **Status:** `[x]` **DONE** (`MAP-06` PASS, `flutter analyze` 0 issues)
- **Lingkup:**
  - Mengganti `DisabledMapCachingProvider()` pada runtime produksi `LokasiPetaCard` dengan `BuiltInMapCachingProvider.getOrCreateInstance(maxCacheSize: 100 * 1024 * 1024)` yang menghormati header HTTP `Cache-Control` / `Expires` sesuai OSM Tile Usage Policy (tetap aman di Web & stabil di widget test).
  - Menambahkan unit/widget test verifikasi konfigurasi caching produksi.
- **Exit Gate:** `flutter analyze` bersih + seluruh test lulus.

### Milestone 2 — Cross-Platform Persistence & Flutter Web Responsive V4
- **Status:** `[x]` **DONE** (`7/7` Web responsive tests PASS, `flutter build web --release` PASS)
- **Lingkup:**
  - Menghilangkan ketergantungan keras `dart:io` pada `CuacaService` dan menambahkan dukungan `API_BASE_URL` proxy cuaca untuk Web (tanpa merusak kontrak P12 `OWM_API_KEY`).
  - Implementasi abstraksi storage lintas platform:
    - Android/IO tetap mempertahankan SQLite (`DbHelper` / `jelajah_riau.db`, diperluas aman untuk persistensi profil lokal offline).
    - Web menggunakan penyimpanan lokal browser (`localStorage` via `dart:js_interop`, zero dependency baru) untuk favorit dan profil.
  - Menyalin aset resmi Google 4 warna (`assets/images/google_g_logo.png`).
  - Mengadaptasi layout responsif Concept B V4 sesuai Page 06 & Page 07 FigCraft:
    - Desktop `≥ 1024 px`: Top Editorial Canopy Bar (`1200 px` max-width), 2-kolom Detail, Split Auth, Grid 3-kolom Favorit, 2-kolom Profil.
    - Tablet `600–1023 px`: `NavigationRail` kiri (`88 px`), grid 2-kolom.
    - Mobile `< 600 px`: Struktur Concept B Android utuh + tombol Google resmi 4 warna pada Login & Register.
- **Exit Gate:** `flutter analyze` bersih + semua test lama & test responsif Web lulus + `flutter build web --release` berhasil!

### Milestone 3 — Backend Cloudflare Workers + D1 + Better Auth
- **Status:** `[x]` **DONE** (`tsc --noEmit` 0 errors, `7/7` Vitest tests PASS)
- **Lingkup:**
  - Membangun proyek `backend/` (TypeScript + Hono + Cloudflare Workers + D1 + Better Auth).
  - Skema & migrasi SQL D1 (`backend/migrations/0001_init.sql`): tabel Better Auth (`user`, `session`, `account`, `verification`) + `user_favorites` + `user_profiles`.
  - Autentikasi produksi:
    - Email/Password + verifikasi kepemilikan email sebelum account linking.
    - Google OAuth (konfigurasi via Cloudflare Secrets — tanpa hardcoded secret).
  - Endpoint terautentikasi:
    - `GET /api/health`
    - `GET /api/profile` & `PUT /api/profile`
    - `GET /api/favorites` & `PUT /api/favorites` (merge/sync set ID 1..12)
    - `GET /api/weather?lat=...&lon=...` (proxy OpenWeather server-side dengan cache Cloudflare agar API key tidak pernah masuk bundle Flutter Web).
  - Pengujian otomatis backend (`vitest`).
- **Exit Gate:** Typecheck + unit/integration test backend lulus.

### Milestone 4 — Integrasi Autentikasi & Sinkronisasi Klien Flutter
- **Status:** `[x]` **DONE** (`6/6` Auth/Sync tests PASS, total `116/116` Flutter tests PASS)
- **Lingkup:**
  - Implementasi `AuthService` & `SyncService` Flutter untuk berinteraksi dengan `API_BASE_URL` (mode produksi `https://api.jelajahriau.web.id`), tetap mempertahankan kompatibilitas penuh mode lokal/uji P8–P12 ketika `API_BASE_URL` tidak disetel (zero regresi akademik, dan mencegah autentikasi dummy aktif pada build produksi!).
  - Penyimpanan token sesi yang aman (platform-aware session store + tanpa menyimpan password di client).
  - Sinkronisasi favorit & nama profil dua arah (offline-first SQLite di Android + browser storage di Web + sinkronisasi ke D1 saat online).
  - Tombol **Lanjutkan dengan Google** / **Daftar dengan Google** terhubung ke alur OAuth backend (`url_launcher` / web redirect flow aman).
- **Exit Gate:** `flutter analyze` bersih + seluruh test Flutter (P8–P12 + Peta + Web + Auth/Sync) lulus + `flutter build web --release` & `flutter build apk --debug` berhasil.

### Milestone 5 — Deployment & Dokumentasi Final Produksi
- **Status:** `[x]` **LIVE & TERVERIFIKASI DI PRODUKSI (Android + Web + D1 + Better Auth + Resend + Geospasial BIG + 172 Kecamatan)**
- **Yang Sudah Live & Terverifikasi (15 Desember 2026):**
  - D1 `jelajah-riau-db` aktif dengan 6 tabel `0001_init.sql`.
  - Seluruh 5 Cloudflare Secrets (`BETTER_AUTH_SECRET`, `OWM_API_KEY`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `RESEND_API_KEY`) aktif dan terverifikasi lewat `/api/health` (`true` semua) tanpa membocorkan nilai secret.
  - Resend Forge DNS (`jelajahriau.web.id`) terverifikasi aktif (DKIM, MX, SPF) dan pengiriman email verifikasi nyata masuk inbox lulus (`<email-uji-terverifikasi>`, `emailVerified = 1`).
  - Worker `jelajah-riau-api` live di `https://api.jelajahriau.web.id` (`Version ID: 65c84d04-bd75-4e8b-a883-5981989de5ef`): Google OAuth Web & Android Mobile Bridge (`/api/auth/mobile/start/google` + OTT), Account Linking (`credential` + `google` pada 1 `userId` terverifikasi read-only D1), `/api/profile`, `/api/favorites`, dan `/api/weather` dengan Point-in-Polygon BIG 1:50.000 (`83` poligon).
  - Flutter Web `jelajah-riau-web` live di `https://jelajahriau.web.id` (`Version ID: e83d110a-1566-4f32-bd63-b3fbb1b6ce8f`): Hierarki 172 Kecamatan di Detail Wilayah & Kecamatan Explorer dua arah, sinkronisasi `displayName` ke `ProfilScreen` & `DesktopNavigation`, same-tab Google OAuth `_self`, SHA-256 live identik lokal.
  - Pengujian otomatis: **158 / 158** Flutter tests + **28 / 28** Backend Vitest (**186 / 186 PASS**), `flutter analyze` `0 issues`, `tsc --noEmit` `0 errors`.
  - Proyek Cloudflare lain tetap tidak tersentuh.
- **Tersisa (Operasional / Opsional Pemilik):**
  - Konfigurasi keystore lokal `android/key.properties` bila ingin membangun APK `--release` bertanda tangan.
  - Persetujuan pemilik untuk membuat checkpoint `git commit` / `git push` pada branch `main`.

---

## 3. Ketergantungan Eksternal (Membutuhkan Pemilik Proyek)

1. **Akun Cloudflare (`wrangler login` / `CLOUDFLARE_API_TOKEN`)** untuk membuat database D1, deploy Worker `api.jelajahriau.web.id`, dan deploy Cloudflare Pages `jelajahriau.web.id`.
2. **Google Cloud Console OAuth 2.0 Credentials** (`GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, Android SHA-1 / Web Authorized Origins & Redirect URIs `https://api.jelajahriau.web.id/api/auth/callback/google`).
3. **Penyedia Email Transaksional** (misalnya Resend / SMTP API key) untuk verifikasi email nyata pada produksi (tanpa itu, status verifikasi email dicatat `PENDING LIVE VERIFICATION`).
4. **OpenWeather API Key** disimpan sebagai Cloudflare Worker Secret (`OWM_API_KEY`) agar Web tidak membutuhkan key di bundle JS.
5. **Pengaturan DNS `jelajahriau.web.id`** (CNAME/Custom Domain Cloudflare Pages & Worker Route).
