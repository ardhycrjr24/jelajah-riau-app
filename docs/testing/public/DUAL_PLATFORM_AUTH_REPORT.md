# Laporan Integrasi & Audit Autentikasi Dual-Platform (Android & Web) — Jelajah Riau

> **Catatan Publikasi:** Salinan laporan audit publik tersanitasi (email pribadi, nama akun pribadi, ID internal D1/user, dan path lokal perangkat telah disamarkan; arsip bukti asli tetap dipertahankan secara lokal tanpa perubahan).

- **Tanggal:** 2026-12-15
- **Cakupan:** Google OAuth & Registrasi Manual (Email/Password) pada Android Mobile dan Flutter Web, Account Linking akun lama, Persistensi Sesi, Logout, dan Audit Verifikasi Email Resend.
- **Status Deployment & Git:** **BELUM DEPLOY / BELUM COMMIT** (menunggu persetujuan pemilik proyek). Tidak ada perubahan pada secrets produksi, OAuth Client ID, D1 produksi, maupun proyek Cloudflare lain.

---

## 1. Perbaikan Kode yang Diterapkan

1. **Perbaikan Navigation Stack Android OAuth dari `RegisterScreen`** (`lib/screens/login_screen.dart`)
   - `_masukKeHomeDenganSesi()` diubah dari `Navigator.pushReplacement` menjadi `Navigator.pushAndRemoveUntil(..., (_) => false)` agar ketika deep link OTT (`jelajahriau://auth/callback?ott=...`) kembali saat pengguna memicu `"Daftar dengan Google"` dari `RegisterScreen` (yang berada di atas `LoginScreen`), seluruh stack auth dibersihkan dan pengguna langsung mendarat di `HomeScreen`.
   - Penanganan parameter URL error pada Web/redirect ditambahkan untuk `ACCOUNT_NOT_LINKED` dan `STATE_MISMATCH` selain `INVALID_TOKEN` dan `TOKEN_EXPIRED`.
2. **Perbaikan Same-Tab Redirect Google OAuth pada Flutter Web** (`lib/screens/login_screen.dart` & `lib/screens/register_screen.dart`)
   - Menambahkan `webOnlyWindowName: kIsWeb ? '_self' : null` pada `launchUrl(...)` agar setelah `await authService.initiateGoogleSignIn()`, browser tidak terblokir popup blocker (`_blank`) dan langsung mengarahkan tab aktif ke `https://accounts.google.com/o/oauth2/v2/auth`.
   - Tidak mengubah perilaku Android (`LaunchMode.externalApplication`, `webOnlyWindowName: null`).
3. **Penambahan Regression Tests Backend & Flutter**
   - `backend/test/auth-hardening.test.ts`:
     - Test 7: Android Mobile OAuth Bridge (`GET /api/auth/mobile/start/google` -> `Set-Cookie` state -> callback -> OTT deep link -> Bearer session -> logout; penolakan `state_mismatch` tanpa cookie tetap aktif).
     - Test 8: Web Google OAuth full flow (`POST /api/auth/sign-in/social` -> cookie state -> callback -> `302 https://jelajahriau.web.id/` -> `get-session` -> `sign-out` `Max-Age=0` & penghapusan sesi D1).
     - Test 9: Akun lama & account linking (`verified` manual -> link ke Google tanpa duplikat & password lama tetap aktif; `unverified` manual -> ditolak `account_not_linked` anti-pre-hijacking tanpa duplikat; returning Google user reuse 1 baris `user`; duplikat `sign-up/email` pada akun Google tidak membuat baris duplikat).
   - `test/auth_sync_client_test.dart`:
     - Widget test Android `RegisterScreen` `"Daftar dengan Google"` membuka `/api/auth/mobile/start/google` dan deep link OTT menutup `RegisterScreen` + `LoginScreen` lalu masuk ke `HomeScreen`.

---

## 2. Matriks Status Pengujian — ANDROID MOBILE

| Pengujian | Status | Bukti & Catatan Jujur |
|---|---|---|
| Endpoint bridge `/api/auth/mobile/start/google` meneruskan `Set-Cookie` state + PKCE (`skipStateCookieCheck: false`) | **PASS** | Vitest Test 7 (`28/28`) & uji emulator Chrome (`docs/testing/android-google-oauth/screenshots/`). |
| Proteksi `state_mismatch` tetap aktif jika cookie state tidak ada | **PASS** | Vitest Test 7 & uji langsung tanpa cookie ditolak `state_mismatch`. |
| Google OAuth dari `LoginScreen` & `RegisterScreen` -> OTT deep link -> `AndroidKeyStore` Bearer session -> `HomeScreen` (stack bersih) | **PASS (Lokal & Widget/Vitest)** | `test/auth_sync_client_test.dart` (18/18), Vitest Test 7, dan uji OTT emulator (`docs/testing/android-google-oauth/screenshots/01..11`). |
| Google OAuth Android dengan **akun Google nyata di produksi** (`https://api.jelajahriau.web.id`) | **BLOCKED** | Membutuhkan (1) persetujuan deploy Worker `jelajah-riau-api` agar `GET /api/auth/mobile/start/google` aktif di produksi, dan (2) login akun Google nyata oleh pengguna pada `emulator-5554` (`dumpsys account` saat ini kosong). |
| Registrasi Manual (form, validasi, simpan ke D1 lokal) | **PASS** | `emulator-5554` -> `POST /api/auth/sign-up/email 200 OK` -> verifikasi baris `user` di D1 lokal (`android-01-manual-register-success.png`). |
| Penolakan Duplikasi Email Registrasi Manual | **PASS** | `POST /api/auth/sign-up/email 422` -> SnackBar `"Email sudah terdaftar. Silakan masuk atau gunakan email lain."` (`android-02-duplicate-email.png`). |
| Login Manual, Persistensi Cold Restart (`am force-stop`), Logout, & Re-Login Akun Lama | **PASS** | `android-03-manual-login-home.png`, `android-04-cold-restart-persisted.png`, `android-05-logout-login.png`, `android-06-relogin-home.png`. |
| Verifikasi Email Inbox Nyata (Resend Produksi) | **BLOCKED** | `RESEND_API_KEY` aktif di produksi (`requireEmailVerification: true`), namun DNS Resend (`resend._domainkey`, `send.jelajahriau.web.id`, SPF/DMARC) untuk `jelajahriau.web.id` belum terkonfigurasi. |

---

## 3. Matriks Status Pengujian — FLUTTER WEB

| Pengujian | Status | Bukti & Catatan Jujur |
|---|---|---|
| Google OAuth Web dari `LoginScreen` (`Lanjutkan dengan Google`) | **PASS (Lokal Playwright + Vitest)** | `POST /api/auth/sign-in/social 200`, `callbackURL: http://127.0.0.1:8080/`, `Set-Cookie: better-auth.state`, **same-tab redirect** ke `https://accounts.google.com/o/oauth2/v2/auth` dengan `state` + `code_challenge`. |
| Google OAuth Web dari `RegisterScreen` (`Daftar dengan Google`) | **PASS (Lokal Playwright + Vitest)** | `POST /api/auth/sign-in/social 200`, `Set-Cookie: better-auth.state`, **same-tab redirect** ke `https://accounts.google.com/o/oauth2/v2/auth` dengan `state` + `code_challenge`. |
| Google OAuth Web callback -> cookie sesi -> `get-session` -> `sign-out` | **PASS (Backend Integration)** | Vitest Test 8 (`28/28`) memverifikasi penuh siklus Better Auth Web cookie + pencabutan sesi D1 & `Max-Age=0`. |
| Google OAuth Web login akun Google nyata pada domain produksi setelah perbaikan `_self` | **BLOCKED (Menunggu Deploy Web)** | Perbaikan `webOnlyWindowName: '_self'` belum dideploy ke `jelajah-riau-web` (`https://jelajahriau.web.id`) sesuai aturan larangan deploy sebelum persetujuan. |
| Registrasi Manual Web (form, validasi, simpan ke D1 lokal) | **PASS** | Playwright Chromium -> `POST /api/auth/sign-up/email 200` -> verifikasi baris `user` di D1 lokal (`web-03-manual-register-success.png`). |
| Penolakan Duplikasi Email Registrasi Manual Web | **PASS** | `POST /api/auth/sign-up/email 422` -> `"Email sudah terdaftar. Silakan masuk atau gunakan email lain."` (`web-04-duplicate-email.png`). |
| Login Manual Web, Refresh Persistence (`page.reload()`), Logout, Post-Logout Reload, & Re-Login Akun Lama | **PASS** | `web-05-manual-login-home.png`, `web-06-refresh-persisted.png`, `web-07-logout-login.png`, `web-08-relogin-home.png`. |
| Verifikasi Email Inbox Nyata (Resend Produksi) | **BLOCKED** | Sama seperti Android — menunggu verifikasi DNS Resend pada domain `jelajahriau.web.id`. |

---

## 4. Audit Akun Lama & Account Linking (D1 & Better Auth v1.7.30)

- Kebijakan `buildAccountLinkingPolicy()` di `backend/src/auth.ts`:
  - `enabled: true`
  - `trustedProviders: ['google']`
  - `allowDifferentEmails: false`
  - `requireLocalEmailVerified: true` (diverifikasi langsung di `better-auth/dist/oauth2/link-account.mjs` & Vitest Test 9)
- **Akun manual lama terverifikasi -> Login Google (email sama):** Tertaut ke 1 baris `user` yang sama (`0` duplikat); password lama tetap berfungsi.
- **Akun manual lama belum terverifikasi -> Login Google (email sama):** Ditolak `account_not_linked` (mencegah *account pre-hijacking*, `0` duplikat); UI Web menampilkan pesan terlokalisasi.
- **Akun Google lama -> Login Google ulang / coba daftar manual:** Tetap 1 baris `user` (`0` duplikat `user` maupun `credential`).
- **D1 Produksi:** Tidak ada data akun yang dihapus atau dimodifikasi.

---

## 5. Audit Verifikasi Email & Resend (Status Jujur)

- `https://api.jelajahriau.web.id/api/health` melaporkan `emailVerificationConfigured: true`, artinya `RESEND_API_KEY` terpasang dan kebijakan `requireEmailVerification` bernilai `true` di produksi.
- Pemeriksaan DNS `dig` menunjukkan domain `jelajahriau.web.id` **belum memiliki record DKIM/SPF Resend** (`resend._domainkey`, `send.jelajahriau.web.id`, SPF/DMARC kosong), sementara pengirim adalah `Jelajah Riau <noreply@jelajahriau.web.id>`.
- **Kebijakan verifikasi email TIDAK diubah sepihak.**
  - Dampak jika tetap `requireEmailVerification: true` tanpa DNS Resend terverifikasi: pendaftaran manual baru di produksi akan gagal mengirim email dan mengembalikan `HTTP 503 EMAIL_DELIVERY_FAILED` secara jujur (tidak lagi menipu pengguna dengan `HTTP 200`).
  - Rekomendasi utama (paling aman): tambahkan dan verifikasi DNS Resend untuk `jelajahriau.web.id` di Cloudflare DNS agar verifikasi email produksi benar-benar terkirim ke inbox nyata.

---

## 6. Hasil Regression Gates

- `cd backend && npm run typecheck`: **PASS** (`0` error)
- `cd backend && npm test`: **PASS** (**28 / 28** test lulus — `geo.test.ts` 9, `api.test.ts` 10, `auth-hardening.test.ts` 9)
- `cd backend && npx wrangler deploy --config wrangler.toml --dry-run`: **PASS** (`2504.36 KiB` / `445.92 KiB` gzip)
- `flutter analyze`: **PASS** (`No issues found!`)
- `flutter test -j 1`: **PASS** (**156 / 156** test lulus)
- `git diff --check`: **PASS** (bersih)
- Scratch Production Web Release Build (`APP_ENV=production`, `API_BASE_URL=https://api.jelajahriau.web.id`, `WEB_APP_ORIGIN=https://jelajahriau.web.id`): **PASS** (`CLEAN_ZERO_LEAKS`)
