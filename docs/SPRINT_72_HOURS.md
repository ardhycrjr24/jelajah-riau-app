# SPRINT 72 JAM — Jelajah Riau (Android + Flutter Web + Cloudflare)

**Mulai Sprint:** 13 Desember 2026
**Target:** Kesiapan produksi awal (10–20 pengguna uji coba) untuk Android, Flutter Web (`jelajahriau.web.id`), dan Backend Cloudflare Workers + D1 + Better Auth pada Cloudflare Free Plan.

---

## 1. Pembagian Jadwal 72 Jam

| Jendela Waktu | Milestone | Fokus Pekerjaan | Kriteria Selesai |
|---|---|---|---|
| **Jam 00–06** | **Audit & M1** | Audit repo aktual, `ROADMAP.md`, `SPRINT_72_HOURS.md`, perbaikan HTTP caching tile OpenStreetMap (`BuiltInMapCachingProvider`). | `flutter analyze` 0 issue, seluruh test lulus, caching OSM mematuhi OSM Tile Usage Policy. |
| **Jam 06–24** | **M2 — Flutter Web & Responsive V4** | Storage Web (`FavoritStorage` + `ProfilStorage`), hapus `dart:io` blocker di `CuacaService`, logo Google 4 warna, layout responsif Desktop `1440` / Tablet `768` / Mobile `390` sesuai FigCraft Page 06 & 07. | `flutter build web --release` sukses, semua test P8–P12 + test responsif Web lulus. |
| **Jam 24–44** | **M3 — Backend Cloudflare Workers + D1 + Better Auth** | Inisialisasi `backend/`, migrasi D1 SQL, Better Auth (email/password + verifikasi email + Google OAuth + safe account linking), endpoint sync favorit & profil, proxy cuaca OpenWeather, test Vitest. | Typecheck & test otomatis backend lulus, 0 hardcoded secret. |
| **Jam 44–60** | **M4 — Integrasi Klien Flutter (Auth & Sync)** | Layanan `AuthService`, `SyncService`, `AuthProvider`, offline-first SQLite + D1 sync, proteksi build produksi (tanpa dummy auth), integrasi tombol Google Sign-In. | Seluruh test Flutter + backend lulus, build Web & Android debug bersih. |
| **Jam 60–72** | **M5 — Deployment & Finalisasi Dokumentasi** | `docs/DEPLOYMENT.md`, `docs/FINAL_TEST_REPORT.md`, `docs/VIDEO_DEMO_SCRIPT.md`, eksekusi deployment (bila kredensial Cloudflare tersedia) atau checklist eksekusi siap pakai. | Seluruh 5 dokumen wajib lengkap, jujur, dan terverifikasi. |

---

## 2. Log Progres Aktual Sprint

- **[DONE] Tahap 1 — Audit Repository:**
  - Verified baseline: `main` @ `f61d72b`, `flutter analyze` **0 issues**, `flutter test -r compact -j 1` **102/102 PASS**.
  - Verified toolchain: Flutter `3.47.2` stable, Dart `3.13.2`, Node.js `v26.4.0`, npm `11.17.0`; `wrangler` belum terpasang global (akan dipasang lokal di `backend/`).
  - Temuan terverifikasi langsung di kode:
    1. `lib/widgets/lokasi_peta_card.dart:104` memakai `DisabledMapCachingProvider()` pada runtime produksi.
    2. `lib/services/cuaca_service.dart:6` mengimpor `dart:io` (`SocketException`) sehingga perlu abstraksi aman untuk Flutter Web.
    3. `lib/data/db_helper.dart` bergantung langsung pada `sqflite` tanpa implementasi Web fallback.
    4. `lib/screens/profil_screen.dart` hanya menyimpan nama di memori (`setState`) tanpa persistensi lokal/cloud.
    5. `lib/screens/login_screen.dart` & `register_screen.dart` masih autentikasi dummy P9 tanpa backend Better Auth maupun tombol Google Sign-In.
- **[DONE] Milestone 1 — Perbaikan HTTP Caching Peta OpenStreetMap:**
  - `lib/widgets/lokasi_peta_card.dart` kini memakai `BuiltInMapCachingProvider` (`100 MB`, HTTP cache header OSM dihormati) pada runtime produksi serta header `User-Agent` khusus non-Web (menghindari CORS preflight di Web).
  - Verifikasi: `test/peta_lokasi_test.dart` (`6/6` PASS).
- **[DONE] Milestone 2 — Cross-Platform Storage & Flutter Web Responsive V4:**
  - Storage lintas platform (`DbHelper` SQLite v2 di Android/IO + `WebFavoritStorage`/`WebProfilStorage` `localStorage` di Web) tanpa menambah dependency Flutter baru.
  - `CuacaService` bebas `dart:io` + mendukung proxy `API_BASE_URL` untuk Web.
  - Adaptasi responsif V4 Concept B (`HomeScreen`, `DetailScreen`, `DaftarScreen`, `FavoritScreen`, `ProfilScreen`, `LoginScreen`, `RegisterScreen`) + aset resmi Google 4 warna (`assets/images/google_g_logo.png`).
  - Verifikasi: `test/web_responsive_v4_test.dart` (`7/7` PASS) + `flutter build web --release` (`✓ Built build/web`).
- **[DONE] Milestone 3 — Backend Cloudflare Workers + D1 + Better Auth:**
  - Proyek `backend/` lengkap (`wrangler.toml`, `migrations/0001_init.sql`, `src/auth.ts`, `src/routes/sync.ts`, `src/routes/weather.ts`, `src/index.ts`, `test/api.test.ts`).
  - Verifikasi: `npm run typecheck` (0 error) + `npm test` (`7/7` Vitest PASS).
- **[DONE] Milestone 4 — Integrasi Auth & Sinkronisasi Klien Flutter:**
  - `lib/config/app_config.dart` (menonaktifkan dummy auth pada produksi), `lib/services/auth_service.dart`, `lib/services/sync_service.dart`, integrasi offline-first SQLite/Web + cloud sync di `HomeScreen`/`LoginScreen`/`RegisterScreen`/`ProfilScreen`.
  - Verifikasi: `test/auth_sync_client_test.dart` (`6/6` PASS), seluruh suite Flutter **`116/116` PASS**, `flutter analyze` **0 issues**.
- **[READY / BLOCKED BY CREDENTIALS] Milestone 5 — Deployment & Dokumentasi Final:**
  - `docs/DEPLOYMENT.md`, `docs/FINAL_TEST_REPORT.md`, `docs/VIDEO_DEMO_SCRIPT.md` selesai.
  - Deployment live ke Cloudflare Workers + D1 + Pages (`jelajahriau.web.id`) dan pengujian live Google OAuth / Email Verification menunggu login Cloudflare & secret pemilik akun.

---

## 3. Aturan Keamanan & Kejujuran Sprint

1. **Zero Secret di Kode/Bundle:** `OWM_API_KEY`, `BETTER_AUTH_SECRET`, `GOOGLE_CLIENT_SECRET`, dan `RESEND_API_KEY` tidak boleh pernah masuk ke source code, Git, maupun JS bundle Flutter Web.
2. **Tanpa Dummy Auth di Produksi:** Saat `APP_ENV=production` atau `API_BASE_URL` dikonfigurasi, jalur login dummy `admin@jelajahriau.id / riau123` dinonaktifkan sepenuhnya.
3. **Verifikasi Kepemilikan Email:** Account linking antara email/password dan Google OAuth hanya diizinkan setelah email terverifikasi (`trustedProviders` + `emailVerified`).
4. **Status Jujur:** Email verification live, Google OAuth live, sinkronisasi live D1, dan deployment `jelajahriau.web.id` hanya boleh ditandai `VERIFIED` setelah benar-benar diuji dengan kredensial & server live.
