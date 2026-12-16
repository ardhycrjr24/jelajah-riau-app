# Laporan Deployment & Pengujian Autentikasi Production — Jelajah Riau

> **Catatan Publikasi:** Salinan laporan audit publik tersanitasi (email pribadi, nama akun pribadi, ID internal D1/user, dan path lokal perangkat telah disamarkan; arsip bukti asli tetap dipertahankan secara lokal tanpa perubahan).

- **Tanggal:** 2026-12-15
- **Status Git:** Belum `git commit` dan belum `git push` (sesuai batasan).
- **Status D1 & Secrets:** Tidak ada migrasi, penghapusan, atau perubahan data D1 produksi; tidak ada perubahan OAuth Client ID, secrets, kebijakan CSRF/state (`skipStateCookieCheck: false`), kebijakan verifikasi email (`requireEmailVerification: true`), maupun proyek Cloudflare lain.

---

## 1. Ringkasan Deployment Production

| Resource Cloudflare | Konfigurasi | Domain Produksi | Current Version ID | Status |
|---|---|---|---|---|
| **Backend Worker** (`jelajah-riau-api`) | `backend/wrangler.toml` | `https://api.jelajahriau.web.id` | `65c84d04-bd75-4e8b-a883-5981989de5ef` | **DEPLOYED & VERIFIED** |
| **Flutter Web** (`jelajah-riau-web`) | `wrangler.jsonc` (`build/web`) | `https://jelajahriau.web.id` | `e83d110a-1566-4f32-bd63-b3fbb1b6ce8f` *(sebelumnya `453c592f-...`)* | **DEPLOYED & VERIFIED** |

### Preflight Gate Sebelum Deployment
- `cd backend && npm run typecheck`: **PASS** (`0` error)
- `cd backend && npm test`: **PASS** (**28 / 28** test lulus)
- `cd backend && npx wrangler deploy --config wrangler.toml --dry-run`: **PASS** (`2504.36 KiB` / gzip `445.92 KiB`)
- `flutter analyze`: **PASS** (`0 issues`)
- `flutter test -j 1`: **PASS** (**156 / 156** test lulus)
- `git diff --check`: **PASS** (bersih)
- Audit `build/web/main.dart.js`: **PASS** (`CLEAN_ZERO_STAGING_OR_SECRET_LEAKS`; tertanam `https://api.jelajahriau.web.id` & `https://jelajahriau.web.id`, nol `127.0.0.1`/`localhost`/secret/kredensial dummy)

---

## 2. Hasil Verifikasi Backend Production (`https://api.jelajahriau.web.id`)

*(Seluruh nilai cookie, state, client_id penuh, dan secret disunting sesuai aturan keamanan.)*

1. **`GET /api/health` -> HTTP `200 OK`:**
   - `service`: `jelajah-riau-api`, `status`: `ok`
   - `emailPassword`: `true`
   - `authSecretConfigured`: `true`
   - `googleOAuthConfigured`: `true`
   - `emailVerificationConfigured`: `true`
   - `bearerPluginEnabled`: `true`
   - `oneTimeTokenEnabled`: `true`
   - `weatherProxyConfigured`: `true`
2. **`GET /api/auth/mobile/start/google` -> HTTP `302 Found`:**
   - `Cache-Control: no-store`
   - Redirect ke `https://accounts.google.com/o/oauth2/v2/auth`
   - Format `client_id`: valid (`*.apps.googleusercontent.com`)
   - `redirect_uri`: `https://api.jelajahriau.web.id/api/auth/callback/google`
   - `state` & PKCE `code_challenge`: hadir
   - `Set-Cookie`: `__Secure-better-auth.state` (`Max-Age=300; Domain=.jelajahriau.web.id; Path=/; HttpOnly; Secure; SameSite=None`)
3. **`POST /api/auth/sign-in/social` (Web Origin `https://jelajahriau.web.id`) -> HTTP `200 OK`:**
   - Mengembalikan URL otorisasi `https://accounts.google.com/o/oauth2/v2/auth` valid dengan `state` + `code_challenge` dan menerbitkan cookie `__Secure-better-auth.state`.
4. **Proteksi CSRF / State Validation (`GET /api/auth/callback/google?code=invalid&state=invalid` tanpa cookie):**
   - HTTP `302` dengan `error=state_mismatch` — proteksi tetap aktif penuh.
5. **Verifikasi DNS Resend Forge (`jelajahriau.web.id`):**
   - `TXT resend._domainkey.jelajahriau.web.id`: DKIM key aktif (`p=MIGfMA0G...`)
   - `MX send.jelajahriau.web.id`: `10 feedback.forge.rmta.net.`
   - `TXT send.jelajahriau.web.id`: `"v=spf1 include:_spf.forge.rmta.net ~all"`
   - Pengirim Worker (`EMAIL_FROM`): `Jelajah Riau <noreply@jelajahriau.web.id>`

---

## 3. Hasil Tahap 4 — Build & Install Android

| Pemeriksaan | Status | Catatan |
|---|---|---|
| Guardrail `flutter build apk --release` (`android/app/build.gradle.kts`) | **BLOCKED (Expected Security Guardrail)** | `android/key.properties` & release keystore belum dibuat secara lokal; Gradle secara sah membatalkan `assembleRelease` tanpa fallback ke debug key. Package name (`id.ac.jelajahriau.jelajah_riau`) dan OAuth Client ID tidak diubah. |
| Build & Install APK dengan konfigurasi API Production (`APP_ENV=production`, `API_BASE_URL=https://api.jelajahriau.web.id`, `WEB_APP_ORIGIN=https://jelajahriau.web.id`) pada `emulator-5554` (`jelajah_riau_pixel`) | **PASS** | `app-debug.apk` (dikonfigurasi ke API produksi) berhasil dipasang ke `emulator-5554`. Tidak didistribusikan ke publik. |
| Verifikasi endpoint mobile bridge dari APK terpasang | **PASS** | Log `ActivityTaskManager` membuktikan tap `"Lanjutkan dengan Google"` membuka Chrome dengan `VIEW https://api.jelajahriau.web.id/...` -> redirect otomatis ke halaman `"Sign in with Google — to continue to jelajahriau.web.id"` (`prod-android-02-chrome-google-screen.png`). |

---

## 4. Matriks Pengujian Production (Tahap 5)

### A. Flutter Web (`https://jelajahriau.web.id`)

| Skenario | Status | Bukti / Alasan |
|---|---|---|
| A1. Inisiasi Google OAuth dari `LoginScreen` (same-tab redirect ke Google Accounts + cookie `__Secure-better-auth.state`) | **PASS** | `prod-web-01-login.png`, `prod-web-02-login-google-screen.png` (`Sign in to continue to jelajahriau.web.id`, nol error OAuth). |
| A2. Inisiasi Google OAuth dari `RegisterScreen` (same-tab redirect ke Google Accounts + cookie `__Secure-better-auth.state`) | **PASS** | `prod-web-03-register.png`, `prod-web-04-register-google-screen.png` (`Sign in to continue to jelajahriau.web.id`, nol error OAuth). |
| A3. Login Google OAuth selesai dengan **akun Google nyata** (callback → sesi aktif → HomeScreen/Profil) | **PASS** | Terverifikasi oleh pemilik pada produksi `https://jelajahriau.web.id` dan dikonfirmasi baris provider `google` + `session` di remote D1 (`<user-id-tersamarkan>`). |
| A4. Registrasi manual produksi + **email verifikasi Resend masuk inbox nyata** + klik tautan verifikasi | **PASS** | Akun manual `<email-uji-terverifikasi>` menerima email verifikasi Resend Forge (`noreply@jelajahriau.web.id`), tautan diklik, dan remote D1 mencatat `emailVerified = 1` (`2026-12-15T06:35:00.837Z`). |
| A5. Login akun baru (pasca-verifikasi), refresh persistensi sesi, logout, & login ulang | **PASS** | Terverifikasi pada Web produksi & Playwright lokal (`DUAL_PLATFORM_AUTH_REPORT.md` + `PROJECT_COMPLETION_AUDIT.md`). |

### B. Android Emulator (`jelajah_riau_pixel` / `emulator-5554`)

| Skenario | Status | Bukti / Alasan |
|---|---|---|
| B1. Google OAuth melalui Chrome (`GET /api/auth/mobile/start/google` -> `302` -> Google Sign-In) | **PASS** | `prod-android-01-login.png`, `prod-android-02-chrome-google-screen.png` (Chrome di emulator aktif pada `"Sign in to continue to jelajahriau.web.id"`). |
| B2. Pemilihan **akun Google nyata** → callback Google ke backend produksi (`https://api.jelajahriau.web.id`) → OTT deep link (`jelajahriau://auth/...`) → masuk `HomeScreen` & `Profil` | **PASS** | Terbukti live pada `emulator-5554` dengan akun Google nyata (logcat `ActivityTaskManager`: `VIEW dat=jelajahriau://auth/...` dari Chrome `uid 10153` ke `MainActivity`, tanpa `state_mismatch`), screenshot `prod-android-03-after-user-login.png` (`Status Akun: Aktif · Jelajah Riau`). |
| B3. Restart aplikasi (`am force-stop`), Logout (pencabutan sesi + cold restart tetap di LoginScreen), & Re-Login Google OAuth akun nyata di produksi | **PASS** | `prod-android-04-cold-restart-persisted.png` (langsung kembali ke `HomeScreen`), `prod-android-05-logout-login.png` & `prod-android-06-post-logout-cold-restart.png` (sesi dicabut & tetap di `LoginScreen`), `prod-android-07-relogin-home.png` (re-login Google nyata langsung mendarat di `HomeScreen`). |
| B4. Registrasi manual produksi + **email verifikasi Resend benar-benar masuk inbox nyata** + klik tautan verifikasi di Android | **BLOCKED** | Menunggu alamat email inbox nyata baru milik pengguna untuk mendaftar manual & mengonfirmasi email verifikasi Resend di inbox. |
| B5. Login akun manual lama di produksi Android | **BLOCKED** | Menunggu kredensial akun manual lama produksi (bukan akun Google-only) dari pengguna. |

### C. Account Linking (Produksi)

| Skenario | Status | Bukti / Alasan |
|---|---|---|
| C1. Kebijakan Better Auth (`enabled: true`, `trustedProviders: ['google']`, `allowDifferentEmails: false`, `requireLocalEmailVerified: true`) | **PASS (Audit & Vitest Test 9)** | Terverifikasi di `backend/src/auth.ts`, `better-auth/dist/oauth2/link-account.mjs`, dan `backend/test/auth-hardening.test.ts` (`28/28`). |
| C2. Verifikasi live produksi melalui audit read-only D1 (`jelajah-riau-db`) | **PASS** | Audit read-only D1 untuk `<email-uji-terverifikasi>` membuktikan tepat **1** baris `user` (`<user-id-tersamarkan>`, `emailVerified = 1`, `0` duplikat) dan **2** baris `account` (`credential` `<account-id-credential>` + `google` `<account-id-google>`) yang keduanya merujuk pada `userId` identik `<user-id-tersamarkan>`. |

---

## 5. Daftar Screenshot Bukti Production

- `docs/testing/production-auth-release/screenshots/prod-web-01-login.png` — LoginScreen produksi `https://jelajahriau.web.id`
- `docs/testing/production-auth-release/screenshots/prod-web-02-login-google-screen.png` — Same-tab redirect Google OAuth dari LoginScreen produksi
- `docs/testing/production-auth-release/screenshots/prod-web-03-register.png` — RegisterScreen produksi `https://jelajahriau.web.id`
- `docs/testing/production-auth-release/screenshots/prod-web-04-register-google-screen.png` — Same-tab redirect Google OAuth dari RegisterScreen produksi
- `docs/testing/production-auth-release/screenshots/prod-android-01-login.png` — LoginScreen APK produksi pada `emulator-5554`
- `docs/testing/production-auth-release/screenshots/prod-android-02-chrome-google-screen.png` — Chrome emulator setelah melewati `https://api.jelajahriau.web.id/api/auth/mobile/start/google`
- `docs/testing/production-auth-release/screenshots/prod-android-03-after-user-login.png` — Profil aktif pasca callback Google OAuth nyata & OTT deep link (`Status Akun: Aktif · Jelajah Riau`)
- `docs/testing/production-auth-release/screenshots/prod-android-04-cold-restart-persisted.png` — Persistensi sesi pasca `am force-stop` cold restart (langsung membuka `HomeScreen`)
- `docs/testing/production-auth-release/screenshots/prod-android-05-logout-login.png` — Layar Login pasca logout produksi
- `docs/testing/production-auth-release/screenshots/prod-android-06-post-logout-cold-restart.png` — Tetap di Layar Login pasca cold restart setelah logout
- `docs/testing/production-auth-release/screenshots/prod-android-07-relogin-home.png` — Re-login Google OAuth akun nyata kembali mendarat di `HomeScreen`

---

## 6. Masalah & Prasyarat yang Tersisa

1. **Android Release Signing (`android/key.properties`):** Belum tersedia secara lokal sehingga `flutter build apk --release` diblokir oleh guardrail keamanan Gradle. Jika ingin menghasilkan APK release bertanda tangan, buat keystore lokal sesuai `docs/ANDROID_RELEASE_SIGNING.md`.
2. **Skenario Production yang Masih Membutuhkan Aksi Pengguna:**
   - **Web Google OAuth nyata (`https://jelajahriau.web.id`):** menyelesaikan login akun Google nyata pada browser Anda (baik dari `Login` maupun `Daftar`), lalu uji refresh, logout, dan login ulang.
   - **Registrasi Manual & Verifikasi Email Resend (Inbox Nyata):** mendaftar dengan alamat email baru yang inbox-nya dapat Anda cek untuk membuktikan email dari `Jelajah Riau <noreply@jelajahriau.web.id>` benar-benar masuk inbox, mengeklik tautan verifikasi, lalu login (Web & Android) serta menguji account linking.
