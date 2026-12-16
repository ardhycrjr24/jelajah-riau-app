# Pre-Deployment Security & Integration Audit — Jelajah Riau

**Tanggal Audit:** 13 Desember 2026
**Lingkup:** Aplikasi Flutter Android + Flutter Web + Backend Cloudflare Workers (`Hono` + `Better Auth v1.7.30` + `Cloudflare D1`)
**Baseline Git:** Branch `main` di atas commit `f61d72b` (perubahan Sprint 72 Jam & audit belum di-commit sesuai instruksi)
**Target Domain:** `https://jelajahriau.web.id` (Web) & `https://api.jelajahriau.web.id` (API)
**Keputusan Akhir:** **`NOT READY`** untuk live production deployment (*kode dan arsitektur sudah diperkeras & lulus seluruh quality gate otomatis, namun masih terblokir oleh Android Release Signing Keystore, kredensial Cloudflare/Google/Resend/OpenWeather milik pemilik, serta verifikasi E2E live*).

---

## 1. Ringkasan Temuan

Audit mendalam terhadap implementasi Sprint 72 Jam (termasuk inspeksi langsung kode sumber `backend/node_modules/better-auth` versi `1.7.30`, `android/`, `lib/`, dan `backend/`) menemukan **12 temuan nyata**:

| Tingkat Keparahan | Jumlah | Status Perbaikan |
|---|---:|---|
| **CRITICAL** | 3 | **3 / 3 Diperbaiki & Diuji Otomatis** (live OAuth & D1 remote tetap `BLOCKED`) |
| **HIGH** | 4 | **3 / 4 Diperbaiki & Diuji Otomatis** · **1 / 4 `BLOCKED`** (Android release signing keystore pemilik) |
| **MEDIUM** | 3 | **3 / 3 Diperbaiki & Diuji Otomatis** |
| **LOW** | 2 | **1 / 2 Diperbaiki** · **1 / 2 Rekomendasi Pasca-Deploy** (Cloudflare Pages `_headers` / WAF) |

**Kompatibilitas Akademik P8–P12:** Seluruh persyaratan dan pengujian akademik P8–P12 tetap **100% utuh** tanpa penghapusan fitur atau pelemahan assertion.

---

## 2. Daftar Temuan (Critical, High, Medium, Low)

### A. Temuan CRITICAL

#### `CRIT-01` — Plugin `bearer()` Better Auth Belum Diaktifkan (Autentikasi Android Selalu Gagal `401`)
- **Akar Masalah:** Klien Android (`SyncService` / `AuthService`) mengirim header `Authorization: Bearer <token>`, tetapi `backend/src/auth.ts` tidak mengaktifkan plugin `bearer()` dari `better-auth/plugins/bearer`. Setelah inspeksi langsung `backend/node_modules/better-auth/dist/plugins/bearer/index.mjs` (`v1.7.30`), `auth.api.getSession({ headers })` hanya membaca cookie sesi kecuali plugin `bearer()` aktif. Selain itu, plugin `bearer()` dengan `requireSignature: true` mewajibkan signed token dari header respons `set-auth-token`, bukan token mentah dari JSON body.
- **Dampak:** Seluruh panggilan API terautentikasi dari aplikasi Android (`/api/profile`, `/api/favorites`, `/api/auth/get-session`, `/api/auth/sign-out`) akan gagal `401 Unauthorized` di produksi nyata.
- **Status:** **FIXED** (plugin `bearer({ requireSignature: true })` diaktifkan + `AuthService` memprioritaskan header `set-auth-token`).

#### `CRIT-02` — Alur Google OAuth Memakai Endpoint `GET` Tidak Sah, Tidak Ada Deep Link Callback Android, dan Rentan Open Redirect
- **Akar Masalah:**
  1. Inspeksi `backend/node_modules/better-auth/dist/api/routes/sign-in.mjs` membuktikan endpoint Better Auth `v1.7.30` untuk social login adalah **`POST /api/auth/sign-in/social`** (body JSON `{ provider: 'google', callbackURL, disableRedirect: true }`), bukan `GET /api/auth/sign-in/social?provider=google...`.
  2. Aplikasi Android belum memiliki `<intent-filter>` deep link pada `AndroidManifest.xml`, belum memiliki handler native `onCreate`/`onNewIntent` pada `MainActivity.kt`, dan belum memiliki mekanisme pertukaran token aman untuk kembali dari browser ke aplikasi Android.
  3. Tidak ada validasi whitelist `callbackURL` sebelum permintaan diteruskan ke Better Auth, membuka risiko *open redirect*.
- **Dampak:** Google Sign-In gagal pada Web maupun Android; pengguna Android terjebak di browser setelah login Google; parameter `callbackURL` dapat diarahkan ke domain jahat.
- **Status:** **FIXED** (`POST /api/auth/sign-in/social`, whitelist `isAllowedCallbackUrl`, bridge `GET /api/auth/mobile/complete` dengan plugin `oneTimeToken({ storeToken: 'hashed', expiresIn: 2 })`, deep link `jelajahriau://auth/callback?ott=...` di `AndroidManifest.xml` & `MainActivity.kt`, dan `AndroidAuthCallbackBridge` + `exchangeMobileOneTimeToken`). **Catatan:** Pengujian live terhadap Google OAuth tetap `BLOCKED` menunggu kredensial Google Cloud Console.

#### `CRIT-03` — Sesi Tidak Persisten/Terenkripsi & Logout Tidak Mencabut Sesi Backend
- **Akar Masalah:**
  1. Token sesi hanya disimpan sementara di memori widget (`HomeScreen.sessionToken`) — aplikasi kehilangan sesi setiap kali ditutup/restart.
  2. Flutter Web memakai `http.Client()` default tanpa `BrowserClient()..withCredentials = true`, sehingga `HttpOnly Secure Cookie` Better Auth tidak terkirim lintas subdomain (`jelajahriau.web.id` → `api.jelajahriau.web.id`).
  3. `ProfilScreen._konfirmasiKeluar()` hanya menjalankan `Navigator.pushAndRemoveUntil` ke `LoginScreen` tanpa memanggil `POST /api/auth/sign-out` dan tanpa menghapus sesi tersimpan.
- **Dampak:** Sesi lama tetap aktif di D1 setelah pengguna logout (risiko *session fixation / stolen token reuse*); Web gagal membawa cookie sesi; Android tidak punya penyimpanan sesi terenkripsi.
- **Status:** **FIXED** (Android memakai **AndroidKeyStore AES-256-GCM** di `MainActivity.kt` + `PlatformSessionStorage`; Web memakai `BrowserClient()..withCredentials = true` tanpa menyimpan token di `localStorage`; `LoginScreen` memverifikasi & memulihkan sesi via `GET /api/auth/get-session`; `ProfilScreen`/`HomeScreen` memanggil `POST /api/auth/sign-out` + `clearSession()` saat logout).

---

### B. Temuan HIGH

#### `HIGH-01` — Kebocoran Cache Favorit Lintas-Akun (*Cross-User Local Data Leakage*)
- **Akar Masalah:** `DbHelper` (`jelajah_riau.db` tabel `favorit`) dan `WebFavoritStorage` menyimpan ID favorit secara lokal tanpa membedakan akun. Ketika User A logout lalu User B login di perangkat yang sama, `HomeScreen._hubungkanSinkronisasi()` sebelumnya langsung memanggil `sync.syncFavorites(favoritProvider.ids, merge: true)` sehingga favorit lokal milik User A ikut ter-merge ke akun cloud D1 milik User B.
- **Dampak:** Pelanggaran isolasi data antar-pengguna pada perangkat bersama.
- **Status:** **FIXED** (`SessionStorage.readLastSyncedUserId/writeLastSyncedUserId` + `FavoritProvider.siapkanUntukAkun(serverIds:, gantiAkun:)` + `HomeScreen` memanggil `GET /api/favorites` dan mengganti cache lokal ketika `currentUserId != lastUserId`, tanpa pernah mengunggah favorit User A ke User B; untuk akun sama tetap offline-first `merge`).

#### `HIGH-02` — Konfigurasi Cookie Cross-Subdomain & CORS `exposeHeaders` Belum Lengkap
- **Akar Masalah:**
  1. `backend/src/auth.ts` belum mengaktifkan `advanced.crossSubDomainCookies` (`.jelajahriau.web.id`) dan `defaultCookieAttributes: { httpOnly: true, secure: true, sameSite: 'none' }` yang wajib agar cookie sesi dari `api.jelajahriau.web.id` bekerja di `jelajahriau.web.id`.
  2. `backend/src/index.ts` mengembalikan `origin: env.APP_ORIGIN` sebagai fallback untuk origin tidak dikenal dan belum menambahkan `exposeHeaders: ['set-auth-token']` pada CORS.
- **Dampak:** Browser menolak membaca header `set-auth-token` atau gagal mengirim cookie sesi lintas subdomain; origin asing berpotensi menerima header ACAO yang tidak semestinya.
- **Status:** **FIXED** (`crossSubDomainCookies` + `SameSite=None; Secure; HttpOnly`, CORS mengembalikan `null` untuk origin tak dikenal, `exposeHeaders: ['set-auth-token']`, `Vary: Origin`, serta verifikasi preflight `OPTIONS`).

#### `HIGH-03` — Tidak Ada Rate Limiting pada Endpoint Auth, Sync, dan Weather Proxy
- **Akar Masalah:** Endpoint `/api/auth/*`, `/api/weather`, `/api/profile`, dan `/api/favorites` belum memiliki batas laju (*rate limiting*).
- **Dampak:** Rentan brute-force login, spam pengiriman email verifikasi Resend, dan pengurasan kuota OpenWeather Free Tier.
- **Status:** **FIXED (Lapisan Aplikasi)** melalui `backend/src/middleware/rate-limit.ts` (`25 req/menit` untuk `/api/auth/*`, `60 req/menit` untuk `/api/weather`, `/api/profile`, `/api/favorites` dengan HTTP `429` & `Retry-After`). *Catatan: Pada produksi Cloudflare tetap wajib dipadukan dengan Cloudflare WAF Rate Limiting Rules karena memori Worker bersifat per-isolate.*

#### `HIGH-04` — Android Release Signing Masih Menggunakan Debug Keystore (**BLOCKED BY OWNER**)
- **Lokasi:** `android/app/build.gradle.kts` baris 32–38 (`signingConfig = signingConfigs.getByName("debug")`).
- **Dampak:** APK/AAB rilis yang ditandatangani dengan debug keystore **tidak dapat** diunggah ke Google Play Store dan tidak aman untuk distribusi produksi.
- **Status:** **`BLOCKED`** — Membutuhkan release keystore (`.jks`) dan `android/key.properties` milik pemilik proyek (keduanya sudah terlindungi di `.gitignore` baris 77–79).

---

### C. Temuan MEDIUM

#### `MED-01` — Kredensial Dummy P9 Tidak Ter-Tree-Shake Otomatis di Bundle Web Produksi
- **Akar Masalah:** `AppConfig.isProduction`, `isBackendConfigured`, dan `allowDummyAuth` sebelumnya berupa runtime getter (`static bool get`), sehingga string dummy P9 (`riau123`) tetap terkompilasi ke dalam `build/web/main.dart.js` meski tidak dapat dieksekusi di produksi.
- **Status:** **FIXED** — Diubah menjadi compile-time `static const bool` di `lib/config/app_config.dart` dan cabang dummy di `lib/screens/login_screen.dart` dibungkus `if (AppConfig.allowDummyAuth)`. Diverifikasi dengan `grep` pada `build/web/main.dart.js` hasil build `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.jelajahriau.web.id`: **0 kemunculan `riau123` maupun secret lainnya**.

#### `MED-02` — Header Keamanan HTTP (`Cache-Control: no-store`, `X-Content-Type-Options`, `X-Frame-Options`) & Backup Android
- **Akar Masalah:** Respons auth/sync belum menetapkan `Cache-Control: no-store` dan header keamanan dasar; `AndroidManifest.xml` belum menetapkan `android:allowBackup="false"`.
- **Status:** **FIXED** — Header `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, dan `Cache-Control: no-store` ditambahkan di `backend/src/index.ts`; `android:allowBackup="false"` ditambahkan di `android/app/src/main/AndroidManifest.xml`.

#### `MED-03` — Indeks Kadaluwarsa Tabel `verification` D1 untuk Token Verifikasi & OTT
- **Akar Masalah:** `backend/migrations/0001_init.sql` belum mengindeks `verification(expiresAt)` yang digunakan Better Auth untuk membersihkan token verifikasi email & one-time token (OTT).
- **Status:** **FIXED** — Menambahkan `CREATE INDEX IF NOT EXISTS idx_verification_expires_at ON verification(expiresAt);` dan memverifikasi kesesuaian seluruh kolom 4 tabel Better Auth (`user`, `session`, `account`, `verification`) terhadap runtime schema introspector `better-auth@1.7.30` di Vitest.

---

### D. Temuan LOW

#### `LOW-01` — Verifikasi Skema D1 vs Better Auth Runtime Introspector
- **Temuan:** Sebelum audit, mock D1 hanya menguji query `user_favorites` dan `user_profiles`, belum pernah memanggil `auth.handler(...)` secara nyata untuk memvalidasi kompatibilitas skema `0001_init.sql` dengan `better-auth@1.7.30`.
- **Status:** **FIXED** — Ditambahkan pengujian runtime `auth.handler(unsignedReq)` di `backend/test/api.test.ts` yang mengeksekusi introspector tabel `user`, `session`, `account`, `verification` dan membuktikan plugin `bearer()` menolak Bearer token tanpa tanda tangan HMAC.

#### `LOW-02` — Security Headers & CSP pada Cloudflare Pages (`jelajahriau.web.id`)
- **Temuan:** File `web/_headers` untuk Cloudflare Pages (mis. `Content-Security-Policy`, `Strict-Transport-Security`, `Permissions-Policy`) belum dikonfigurasi karena menunggu verifikasi domain live.
- **Status:** **PENDING / REKOMENDASI PASCA-DEPLOY** — Konfigurasikan aturan Transform / `_headers` Cloudflare Pages saat deploy ke `jelajahriau.web.id`.

---

## 3. File & Baris Kode Bermasalah (Sebelum Perbaikan)

| ID | File Sumber | Bagian Bermasalah Sebelum Audit |
|---|---|---|
| `CRIT-01` | `backend/src/auth.ts` | Tidak ada import/registrasi `bearer()` pada array `plugins` di `betterAuth(...)`. |
| `CRIT-02` | `lib/services/auth_service.dart`, `lib/screens/login_screen.dart`, `lib/screens/register_screen.dart`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/.../MainActivity.kt`, `backend/src/index.ts` | Memakai `GET /api/auth/sign-in/social` via `buildGoogleSignInUri()`; belum ada `<intent-filter>` deep link Android, belum ada bridge `/api/auth/mobile/complete` + OTT, dan belum ada validator anti-open-redirect `callbackURL`. |
| `CRIT-03` | `lib/screens/login_screen.dart`, `lib/screens/home_screen.dart`, `lib/screens/profil_screen.dart`, `lib/services/sync_service.dart` | Tidak ada penyimpanan sesi terenkripsi; Web tidak memakai `BrowserClient(withCredentials: true)`; logout hanya `Navigator.pushAndRemoveUntil` tanpa `POST /api/auth/sign-out`. |
| `HIGH-01` | `lib/screens/home_screen.dart`, `lib/providers/favorit_provider.dart` | `_hubungkanSinkronisasi()` selalu memanggil `syncFavorites(ids, merge: true)` tanpa memeriksa pergantian akun (`lastSyncedUserId` vs `currentUserId`). |
| `HIGH-02` | `backend/src/auth.ts`, `backend/src/index.ts` | Belum ada `crossSubDomainCookies`, `defaultCookieAttributes`, `exposeHeaders: ['set-auth-token']`, dan fallback CORS mengembalikan `APP_ORIGIN` untuk origin tidak sah. |
| `HIGH-03` | `backend/src/index.ts` | Tidak ada middleware rate limiting pada `/api/auth/*`, `/api/weather`, `/api/profile`, `/api/favorites`. |
| `HIGH-04` | `android/app/build.gradle.kts` (baris 32–38) | `buildTypes.release.signingConfig = signingConfigs.getByName("debug")` (**masih BLOCKED oleh keystore pemilik**). |
| `MED-01` | `lib/config/app_config.dart`, `lib/screens/login_screen.dart` | Runtime getter `allowDummyAuth` mencegah dead-code elimination string dummy pada build produksi Web. |
| `MED-02` | `backend/src/index.ts`, `android/app/src/main/AndroidManifest.xml` | Ketiadaan `Cache-Control: no-store` / security headers dan `android:allowBackup="false"`. |
| `MED-03` | `backend/migrations/0001_init.sql` | Ketiadaan indeks `idx_verification_expires_at`. |

---

## 4. Perbaikan yang Telah Dilakukan

### Backend (`backend/`)
1. **`backend/src/auth.ts`**
   - Mengaktifkan `bearer({ requireSignature: true })` dan `oneTimeToken({ storeToken: 'hashed', expiresIn: 2 })`.
   - Mengonfigurasi `accountLinking: { enabled: true, trustedProviders: ['google'], allowDifferentEmails: false, requireLocalEmailVerified: true }`.
   - Mengonfigurasi `session: { expiresIn: 14 hari, updateAge: 24 jam, cookieCache: { enabled: true, maxAge: 300 } }`.
   - Mengonfigurasi `advanced.crossSubDomainCookies` (`.jelajahriau.web.id`) dan `defaultCookieAttributes: { httpOnly: true, secure: true, sameSite: 'none' }`.
   - Menambahkan validator ketat `isAllowedCallbackUrl()` untuk memblokir *open redirect* (`evil.example.com`, `//...`, `javascript:...`, `http://localhost` pada mode HTTPS).
2. **`backend/src/middleware/rate-limit.ts`** *(baru)*
   - Sliding-window rate limiter (`429 Too Many Requests` + `Retry-After`, `X-RateLimit-Limit`, `X-RateLimit-Remaining`).
3. **`backend/src/index.ts`**
   - CORS ketat (`origin: null` untuk origin tidak terdaftar, `exposeHeaders: ['set-auth-token']`, `credentials: true`, `Vary: Origin`).
   - Header keamanan (`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Cache-Control: no-store` pada auth/sync).
   - Rate limiter untuk `/api/auth/*` (25/menit), `/api/weather` (60/menit), `/api/profile` & `/api/favorites` (60/menit).
   - Validasi `callbackURL` pada `POST /api/auth/sign-in/social` sebelum meneruskan ke Better Auth.
   - Bridge `GET /api/auth/mobile/complete` yang menerbitkan hashed single-use OTT (2 menit) dan redirect ketat ke `jelajahriau://auth/callback?ott=<ott>` (tanpa mengekspos session token di URL).
4. **`backend/migrations/0001_init.sql`**
   - Menambahkan `idx_verification_expires_at`.
5. **`backend/test/api.test.ts`**
   - Diperluas dari 7 menjadi **9 pengujian keamanan & integrasi** (termasuk verifikasi plugin `bearer()` & `oneTimeToken()`, anti-open-redirect, Android OTT bridge, CORS GET & preflight `OPTIONS`, penolakan unsigned Bearer via `auth.handler`, isolasi dua akun & token dicabut `401`, rate limiting `429`, dan validasi proxy cuaca).

### Android Native (`android/`)
1. **`android/app/src/main/AndroidManifest.xml`**
   - Menambahkan `<intent-filter>` deep link `jelajahriau://auth/callback` (tetap mempertahankan `PROCESS_TEXT`, `https`, `tel`, dan tanpa `CALL_PHONE`).
   - Menambahkan `android:allowBackup="false"`.
2. **`android/app/src/main/kotlin/id/ac/jelajahriau/jelajah_riau/MainActivity.kt`**
   - Implementasi native **AndroidKeyStore AES-256-GCM** pada MethodChannel `id.ac.jelajahriau.jelajah_riau/secure_storage` (tanpa package tambahan dan tanpa menyimpan password).
   - Implementasi listener deep link OAuth `onCreate` & `onNewIntent` pada MethodChannel `id.ac.jelajahriau.jelajah_riau/auth_callback`.

### Klien Flutter (`lib/` & `test/`)
1. **`lib/services/http_client_factory.dart` (+ `_io.dart`, `_web.dart`)** *(baru)*
   - Web menggunakan `BrowserClient()..withCredentials = true` agar HttpOnly cookie Better Auth terkirim otomatis lintas subdomain.
2. **`lib/services/session_storage.dart`** *(baru)*
   - Abstraksi `SessionStorage` + `PlatformSessionStorage`: Android menyimpan sesi terenkripsi via AndroidKeyStore; Web **tidak pernah** menyimpan bearer token di `localStorage` (hanya `last_synced_user_id` non-sensitif untuk isolasi lintas-akun).
3. **`lib/services/android_auth_callback.dart`** *(baru)*
   - Parser ketat `jelajahriau://auth/callback?ott=...` (menolak skema/host asing) dan bridge listener `MethodChannel`.
4. **`lib/services/auth_service.dart`**
   - Memprioritaskan signed bearer token dari header `set-auth-token`.
   - `initiateGoogleSignIn()` memakai `POST /api/auth/sign-in/social` dengan `callbackURL` berbeda untuk Android (`/api/auth/mobile/complete`) vs Web (`https://jelajahriau.web.id/`).
   - Menambahkan `exchangeMobileOneTimeToken()`, `checkSession()` (membedakan `valid`, `invalidOrRevoked`, dan `unreachable` agar airplane mode tidak menghapus sesi), `getSession()`, dan `signOut()`.
5. **`lib/services/sync_service.dart`**
   - Memakai `createPlatformHttpClient()`, mengirim `Authorization: Bearer` hanya di Android (kosong di Web agar cookie HttpOnly bekerja).
6. **`lib/providers/favorit_provider.dart`**
   - Menambahkan `siapkanUntukAkun({required Set<int> serverIds, required bool gantiAkun})` untuk membersihkan cache akun lama saat pergantian user sambil mempertahankan perilaku offline-first untuk akun yang sama.
7. **`lib/screens/login_screen.dart`, `register_screen.dart`, `home_screen.dart`, `profil_screen.dart`, `lib/config/app_config.dart`**
   - Menghubungkan auto-restore sesi, Android OAuth deep link callback, isolasi lintas-akun, logout revocation (`POST /api/auth/sign-out` + `clearSession()`), serta compile-time `const bool` `allowDummyAuth` agar kredensial dummy ter-tree-shake pada build produksi.
8. **`test/auth_sync_client_test.dart`**
   - Diperluas dari 6 menjadi **13 pengujian keamanan & integrasi** mencakup seluruh skenario wajib audit.

---

## 5. Bukti Pengujian Sebelum & Sesudah

| Pemeriksaan | Sebelum Audit (Akhir Sprint) | Sesudah Audit & Perbaikan | Status |
|---|---|---|---|
| `flutter analyze` | `0 issues` | `No issues found!` (`0 issues`) | **PASS** |
| `flutter test -r expanded -j 1` | `116 / 116` lulus | **`123 / 123` lulus** (`+7` test keamanan baru, `0` regresi P8–P12) | **PASS** |
| `flutter build web --release` | Lulus (masih memuat string dummy `riau123` di bundle) | `✓ Built build/web` (+ mode produksi `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.jelajahriau.web.id` -> **0 secret & 0 string `riau123`** di `build/web/main.dart.js`) | **PASS** |
| `flutter build apk --release` | Belum diuji pasca Sprint | `✓ Built build/app/outputs/flutter-apk/app-release.apk (60.4MB)` *(catatan: ditandatangani debug key karena `HIGH-04` menunggu keystore pemilik)* | **PASS (Build) / BLOCKED (Signing)** |
| `cd backend && npm run typecheck` | `0 errors` | `0 errors` (`tsc --noEmit`) | **PASS** |
| `cd backend && npm test` | `7 / 7` lulus | **`9 / 9` lulus** (`vitest run`, termasuk validasi runtime Better Auth `bearer()` & skema 4 tabel `0001_init.sql`) | **PASS** |

### Matriks Cakupan Skenario Uji Keamanan Baru (Lulus Otomatis)
1. **Android Google OAuth callback & deep link:** `POST /api/auth/sign-in/social` → `callbackURL: .../api/auth/mobile/complete` → `302 jelajahriau://auth/callback?ott=...` → validasi skema (menolak `https://evil.example.com`) → `POST /api/auth/one-time-token/verify` → signed `set-auth-token` → `SessionStorage` → `HomeScreen`. (**PASS — Mock/Unit/Widget**)
2. **Web Google OAuth flow:** `POST /api/auth/sign-in/social` → `callbackURL: https://jelajahriau.web.id/` → `BrowserClient(withCredentials: true)` tanpa Bearer mentah di `localStorage`. (**PASS — Mock/Unit**)
3. **Bearer authentication:** Header `set-auth-token` diekstrak, dikirim sebagai `Authorization: Bearer <signed>`, dan Better Auth `bearer({ requireSignature: true })` menolak unsigned token. (**PASS — Vitest & Flutter Test**)
4. **Session persistence setelah restart:** `LoginScreen` memverifikasi sesi tersimpan via `GET /api/auth/get-session` lalu langsung membuka `HomeScreen`; token yang sudah dicabut (`401`) dibersihkan dan tetap di `LoginScreen`. (**PASS — Widget Test**)
5. **Logout & session revocation:** Konfirmasi keluar di `ProfilScreen` memanggil `POST /api/auth/sign-out` dengan Bearer token, membersihkan `SessionStorage`, dan kembali ke `LoginScreen`; token lama yang dicabut mengembalikan `401` di backend. (**PASS — Widget & Backend Test**)
6. **Sinkronisasi dua akun & isolasi lintas-user:** User A `{1, 4}` logout → User B login → `HomeScreen` memanggil `GET /api/favorites` (bukan `PUT merge`), membersihkan `{1, 4}`, mengisi `{9, 12}` milik User B; backend D1 menjaga isolasi `WHERE user_id = ?`. (**PASS — Widget & Backend Test**)
7. **Offline → online sync safety:** Kegagalan jaringan saat sync tidak pernah menghapus favorit lokal `{1, 4, 7}`; saat online kembali untuk akun sama, favorit offline digabungkan aman dengan server. (**PASS — Widget & Unit Test**)
8. **CORS Web lintas-origin:** `GET` dan preflight `OPTIONS` dari `https://jelajahriau.web.id` diizinkan dengan `Access-Control-Allow-Credentials: true` dan `Access-Control-Expose-Headers: set-auth-token`; `https://evil.example.com` ditolak (`Access-Control-Allow-Origin: null`). (**PASS — Vitest**)

---

## 6. Daftar Prasyarat Deployment yang Masih Tertunda (`BLOCKED`)

Item berikut **TIDAK BOLEH** diklaim lulus sebelum pemilik proyek menyediakan kredensial dan menjalankan verifikasi live:

| No | Prasyarat / Pengujian | Status | Pemilik / Tindakan yang Diperlukan |
|---|---|---|---|
| 1 | **Android Release Signing Keystore (`HIGH-04`)** | **BLOCKED** | Buat upload keystore `.jks` dan konfigurasi `android/key.properties` + `signingConfigs.release` di `android/app/build.gradle.kts` (jangan commit ke Git). |
| 2 | **Cloudflare Account, D1 Database & Worker Deploy** | **BLOCKED** | Jalankan `npx wrangler login`, `npx wrangler d1 create jelajah-riau-db`, isi `database_id` di `backend/wrangler.toml`, jalankan `npm run db:migrate:remote` & `npm run deploy`, hubungkan domain `api.jelajahriau.web.id`. |
| 3 | **Cloudflare Secrets Produksi** | **BLOCKED** | Pasang 5 secret via `npx wrangler secret put`: `BETTER_AUTH_SECRET` (min. 32 byte acak), `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `OWM_API_KEY`, dan `RESEND_API_KEY`. |
| 4 | **Google Cloud Console OAuth 2.0 Setup** | **BLOCKED** | Daftarkan Authorized JavaScript Origins (`https://jelajahriau.web.id`, `https://api.jelajahriau.web.id`) dan Authorized Redirect URI (`https://api.jelajahriau.web.id/api/auth/callback/google`). |
| 5 | **Cloudflare Pages Deploy + DNS `jelajahriau.web.id` + WAF** | **BLOCKED** | Deploy `build/web` hasil build produksi (`--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.jelajahriau.web.id`), sambungkan custom domain `jelajahriau.web.id`, tambahkan `_headers` & aturan Cloudflare WAF Rate Limiting. |
| 6 | **Verifikasi E2E Live (Google OAuth Web & Android, Email Verification Resend, Multi-Device Sync D1, Weather Proxy Live)** | **BLOCKED** | Uji langsung pada browser produksi `https://jelajahriau.web.id` dan perangkat/emulator Android nyata setelah item 1–5 selesai. |

---

## 7. Keputusan Akhir

### Status: **`NOT READY` (untuk Live Production Deployment)**

- **Kesiapan Kode & Keamanan Aplikasi:** **SIAP / HARDENED.** Seluruh temuan **Critical (3/3)**, **High kode (3/3)**, dan **Medium (3/3)** telah diperbaiki pada sumber kode dan terverifikasi lulus oleh `flutter analyze` (`0 issues`), `flutter test -r expanded -j 1` (`123/123 PASS`), `tsc --noEmit` (`0 errors`), `vitest run` (`9/9 PASS`), `flutter build web --release` (0 secret & 0 string dummy pada bundle produksi), serta `flutter build apk --release`.
- **Alasan Verdict `NOT READY` untuk Deploy Langsung Sekarang:**
  1. `android/app/build.gradle.kts:36` masih menggunakan debug keystore untuk build `release` (`HIGH-04`).
  2. `backend/wrangler.toml:16` masih berisi placeholder `REPLACE_WITH_YOUR_D1_DATABASE_ID` dan 5 Cloudflare Secrets (`BETTER_AUTH_SECRET`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `OWM_API_KEY`, `RESEND_API_KEY`) belum dikonfigurasi pada akun Cloudflare pemilik.
  3. Alur Google OAuth live (Android deep link & Web cookie), email verifikasi nyata via Resend, serta sinkronisasi D1 multi-perangkat live baru teruji menggunakan mock/unit/widget test — belum diverifikasi E2E terhadap lingkungan live `jelajahriau.web.id` / `api.jelajahriau.web.id`.

Setelah pemilik menyelesaikan 6 prasyarat pada Bagian 6 dan menjalankan smoke test live, aplikasi dapat langsung dinaikkan ke status **`READY FOR PRODUCTION`**.
