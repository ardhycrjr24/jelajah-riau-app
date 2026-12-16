# Laporan Pengujian Final & Produksi — Jelajah Riau

**Tanggal Verifikasi:** 15 Desember 2026
**Branch:** `main` (di atas checkpoint `f61d72b`, belum `git commit` / `git push` sesuai instruksi persetujuan)
**Toolchain Terverifikasi:** Flutter `3.47.2` stable, Dart `3.13.2`, Node.js `v26.4.0`, npm `11.17.0`, Vitest `3.2.7`, TypeScript `5.8.2`, Wrangler `4.173.1`
**Endpoint Live:**
- **Web:** `https://jelajahriau.web.id` (`jelajah-riau-web`, Version `e83d110a-1566-4f32-bd63-b3fbb1b6ce8f`)
- **API:** `https://api.jelajahriau.web.id` (`jelajah-riau-api`, Version `65c84d04-bd75-4e8b-a883-5981989de5ef`)
- **Database:** Cloudflare D1 `jelajah-riau-db` (binding `DB`)

---

## 1. Ringkasan Gerbang Pengujian Otomatis & Live Production

| Kategori | Lingkup Uji | Jenis Uji | Status | Bukti Aktual |
|---|---|---|---|---|
| **Static Analysis Flutter** | `flutter analyze` | Lokal | **PASS** | `No issues found!` (`0 issues`) |
| **Unit & Widget Tests Flutter** | `flutter test -j 1` (P8–P12, Peta, Web Responsive, Kecamatan Explorer & Hierarchy, Auth/Sync/Profile) | Lokal / Mock | **PASS** | **`158 / 158` lulus** (`0` gagal) |
| **TypeScript Typecheck Backend** | `cd backend && npm run typecheck` | Lokal | **PASS** | `0 errors` (`tsc --noEmit`) |
| **Backend Tests (Geo, API, Auth Hardening)** | `cd backend && npm test` (`geo.test.ts` 9 + `api.test.ts` 10 + `auth-hardening.test.ts` 9) | Lokal / Mock | **PASS** | **`28 / 28` lulus** (`vitest run`) |
| **Wrangler Dry-Run Worker** | `cd backend && npx wrangler deploy --config wrangler.toml --dry-run` | Dry-Run | **PASS** | `2504.36 KiB` / gzip `445.92 KiB` |
| **API Healthcheck, Mobile OAuth Bridge & CSRF** | `GET /api/health`, `GET /api/auth/mobile/start/google`, `POST /api/auth/sign-in/social`, callback tanpa cookie | **LIVE Production** | **PASS** | `/api/health` `200` (semua provider `true`), bridge `302` + `__Secure-better-auth.state`, callback tanpa cookie ditolak `state_mismatch` |
| **API Cuaca Proxy & Point-in-Polygon BIG 1:50.000** | `GET /api/weather` 4 wilayah Riau (Dumai, Pekanbaru, Bengkalis, Meranti) + 3 titik luar Riau (Batam, Singapura, Jambi) | **LIVE Production** | **PASS** | 4/4 wilayah Riau `HTTP 200` (data OpenWeather aktual), 3/3 titik luar Riau `HTTP 400` |
| **Google OAuth Android Production (Akun Nyata)** | `emulator-5554` → Chrome → `/api/auth/mobile/start/google` → Google nyata → callback → OTT deep link → HomeScreen → cold restart → logout → re-login | **LIVE Emulator → Production** | **PASS** | `docs/testing/production-auth-release/screenshots/prod-android-01..07.png` + logcat `jelajahriau://auth/...` |
| **Google OAuth Web Production (Akun Nyata)** | `https://jelajahriau.web.id` Login & Register same-tab `_self` → Google Accounts → callback → Profil | **LIVE Production** | **PASS** | `prod-web-01..04.png` + verifikasi baris `account(google)` di remote D1 |
| **Registrasi Manual & Verifikasi Email Resend** | Pendaftaran `<email-uji-terverifikasi>` → email masuk inbox nyata dari `noreply@jelajahriau.web.id` → klik tautan verifikasi | **LIVE Production** | **PASS** | DNS Resend Forge aktif + `emailVerified = 1` terverifikasi di remote D1 (`2026-12-15T06:35:00.837Z`) |
| **Account Linking Credential + Google (D1 Audit)** | Audit read-only `user` & `account` pada remote D1 `jelajah-riau-db` untuk `<email-uji-terverifikasi>` | **LIVE Remote D1 (Read-Only)** | **PASS** | Tepat **1** `user` (`<user-id-tersamarkan>`, `0` duplikat) dengan **2** `account` (`credential` + `google`) merujuk ke `userId` identik |
| **Hierarki Kecamatan (Detail Wilayah) & Explorer 172 Kec.** | Detail Kota Dumai (`7 KECAMATAN` di Desktop 3-kol, Tablet 2-kol, Mobile 1-kol), Detail Kecamatan + Google Maps, Explorer dua arah (`Lihat Detail`) | **LIVE Web & Emulator + Playwright** | **PASS** | Arsip screenshot lokal `project-completion` + kurasi `docs/screenshots/readme/`, paritas SHA-256 live Web `695db50efc09ee6f` |
| **Sinkronisasi `displayName` D1 (`GET /api/profile`)** | Penarikan nama profil cloud ke `ProfilScreen` & `DesktopNavigation` + simpan ulang via `PUT /api/profile` | **LIVE Emulator + Playwright + Widget Test** | **PASS** | Android menampilkan `<akun-uji-google>` otomatis dari produksi `GET /api/profile`; Desktop menampilkan `[DL] Datuk Lancang Kuning` |
| **Android Signed Release APK (`--release`)** | `flutter build apk --release` | Guardrail Gradle | **BLOCKED (By Design)** | Menunggu keystore lokal `android/key.properties` milik pemilik (`docs/ANDROID_RELEASE_SIGNING.md`) |

---

## 2. Referensi Laporan Terperinci

- Matriks audit lengkap seluruh scope proyek (`PASS / FAIL / BLOCKED / NOT IMPLEMENTED`): [`docs/testing/public/PROJECT_COMPLETION_AUDIT.md`](testing/public/PROJECT_COMPLETION_AUDIT.md)
- Laporan rilis & uji autentikasi production: [`docs/testing/public/PRODUCTION_AUTH_RELEASE.md`](testing/public/PRODUCTION_AUTH_RELEASE.md)
- Laporan audit dual-platform lokal (Android & Web): [`docs/testing/public/DUAL_PLATFORM_AUTH_REPORT.md`](testing/public/DUAL_PLATFORM_AUTH_REPORT.md)
- Laporan build & verifikasi Signed Release APK: [`docs/testing/public/ANDROID_RELEASE_BUILD.md`](testing/public/ANDROID_RELEASE_BUILD.md)
- Laporan audit E2E produksi: [`docs/testing/public/E2E_PRODUCTION_AUDIT.md`](testing/public/E2E_PRODUCTION_AUDIT.md)
- Arsip pengujian akademik P8–P12: `docs/testing/P08/` sampai `docs/testing/P12/`
