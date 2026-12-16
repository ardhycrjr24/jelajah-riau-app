# Panduan & Status Deployment Produksi — Jelajah Riau (`jelajahriau.web.id`)

**Pembaruan Terakhir:** 15 Desember 2026
**Arsitektur:** Cloudflare Free Plan (Zero VPS)
**Toolchain Terverifikasi:** Flutter `3.47.2` stable, Dart `3.13.2`, Node.js `v26.4.0`, Wrangler `4.173.1`, Better Auth `1.7.30`, Hono `4.13.26`

---

## 1. Status Resource Produksi Cloudflare (Aktual Live)

| Resource | Nama / Identifier | Domain / Endpoint | Status |
|---|---|---|---|
| **Cloudflare D1 Database** | `jelajah-riau-db` | Binding `DB` (remote) | **LIVE · PASS** (6 tabel `0001_init.sql` terverifikasi remote; audit account linking PASS) |
| **Cloudflare Worker API** | `jelajah-riau-api` (Version `65c84d04-bd75-4e8b-a883-5981989de5ef`) | `https://api.jelajahriau.web.id` | **LIVE · PASS** (`HTTP/2 200` `/api/health`, `/api/auth/mobile/start/google` `302`, `/api/weather` BIG GeoJSON `7/7` PASS, `445.92 KiB` gzip) |
| **Cloudflare Web (Workers Static Assets)** | `jelajah-riau-web` (Version `e83d110a-1566-4f32-bd63-b3fbb1b6ce8f`, config [`wrangler.jsonc`](../wrangler.jsonc)) | `https://jelajahriau.web.id` | **LIVE · PASS** (SHA-256 `main.dart.js` live identik lokal `695db50efc09ee6f...`, `_headers` aktif, 0 secret/localhost/dummy, live `/#/kecamatan` & Login/Register PASS) |
| **Cloudflare Secrets (`jelajah-riau-api`)** | `BETTER_AUTH_SECRET`, `OWM_API_KEY`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `RESEND_API_KEY` | Terverifikasi lewat `/api/health` (`true` semua) | **LIVE · PASS** (Resend Forge DNS `jelajahriau.web.id` VERIFIED & inbox nyata PASS) |
| **Proyek Cloudflare Lain** | Proyek lain pada akun Cloudflare yang sama | Tidak diubah | **AMAN · TIDAK TERSENTUH** |

> **Catatan Platform Cloudflare (Wrangler 4.173.1):** `jelajah-riau-web` dideploy pada generasi terbaru Cloudflare Pages berbasis **Cloudflare Workers Static Assets** melalui [`wrangler.jsonc`](../wrangler.jsonc) (`assets.directory = "build/web"`, `assets.not_found_handling = "single-page-application"`, custom domain `jelajahriau.web.id`).

---

## 2. Langkah Terakhir Pemilik — Memasang 5 Cloudflare Secrets Secara Interaktif

Seluruh infrastruktur (D1, Worker API, dan Flutter Web) sudah **LIVE**. Agar autentikasi produksi, proxy cuaca, verifikasi email, dan Google OAuth aktif secara live, jalankan perintah berikut **langsung di terminal lokal macOS Anda** (nilai secret tidak pernah muncul di log, file, maupun chat):

```bash
cd backend

# 1. Wajib untuk Email/Password Auth, Better Auth Bearer/Cookie & Sync D1
#    Buat nilai acak 32 byte terlebih dahulu (jangan dibagikan): openssl rand -base64 32
npx wrangler secret put BETTER_AUTH_SECRET --config wrangler.toml

# 2. Wajib untuk Proxy Cuaca OpenWeather (/api/weather)
npx wrangler secret put OWM_API_KEY --config wrangler.toml

# 3. Wajib untuk Google Sign-In (dari Google Cloud Console OAuth 2.0 Web Client)
#    - Authorized JS origins: https://jelajahriau.web.id, https://api.jelajahriau.web.id
#    - Authorized redirect URI: https://api.jelajahriau.web.id/api/auth/callback/google
npx wrangler secret put GOOGLE_CLIENT_ID --config wrangler.toml
npx wrangler secret put GOOGLE_CLIENT_SECRET --config wrangler.toml

# 4. Wajib untuk Verifikasi Email Nyata (dari Resend dengan domain jelajahriau.web.id terverifikasi)
npx wrangler secret put RESEND_API_KEY --config wrangler.toml

# 5. Verifikasi nama secret terdaftar (hanya menampilkan nama key, bukan nilai)
npx wrangler secret list --config wrangler.toml
```

---

## 3. Perintah Redeploy Rutin (Setelah Perubahan Kode)

### A. Redeploy Backend Worker (`api.jelajahriau.web.id`)
```bash
cd backend
npm run typecheck
npm test
npx wrangler deploy --dry-run
npm run deploy
```

### B. Rebuild & Redeploy Flutter Web (`jelajahriau.web.id`)
```bash
# Jalankan dari root proyek jelajah-riau-app

flutter build web --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=https://jelajahriau.web.id

# Pastikan 0 secret & 0 kredensial dummy di bundle JS
grep -E "BETTER_AUTH_SECRET|GOOGLE_CLIENT_SECRET|RESEND_API_KEY|OWM_API_KEY|riau123" build/web/main.dart.js || echo "BUNDLE_BERSIH"

# Deploy ke Cloudflare jelajah-riau-web (https://jelajahriau.web.id)
npx --prefix backend wrangler deploy --config wrangler.jsonc
```

---

## 4. Verifikasi Pasca-Pemasangan Secret

Setelah memasang 5 secret pada Bagian 2, jalankan verifikasi berikut:

```bash
# 1. Healthcheck publik (semua flag auth & weather harus bernilai true, tanpa membocorkan secret)
curl -sS https://api.jelajahriau.web.id/api/health

# 2. Proxy cuaca Siak (harus 200 OK + Cache-Control: public, max-age=600)
curl -sS -i "https://api.jelajahriau.web.id/api/weather?lat=0.8000&lon=102.0500"

# 3. Verifikasi CORS & Auth Guard
curl -sS -i -H "Origin: https://jelajahriau.web.id" https://api.jelajahriau.web.id/api/health
curl -sS -i https://api.jelajahriau.web.id/api/favorites

# 4. Verifikasi Halaman Utama & SPA Subpath Refresh
curl -sS -I https://jelajahriau.web.id/
curl -sS -I https://jelajahriau.web.id/jelajah/siak
```

### Checklist E2E Browser Live (Pasca Secret)
- [ ] Buka `https://jelajahriau.web.id` pada Desktop (`1440 px`), Tablet (`768 px`), dan Mobile (`390 px`).
- [ ] Refresh browser pada `https://jelajahriau.web.id/jelajah/siak` → tetap memuat aplikasi tanpa 404.
- [ ] Registrasi akun email/password → verifikasi email via Resend → login → refresh halaman (pemulihan sesi cookie HttpOnly) → tambah favorit & ubah nama profil → logout → sesi tercabut (`401`).
- [ ] Login dengan akun kedua pada browser yang sama → pastikan favorit akun pertama tidak tergabung ke akun kedua.
- [ ] Uji **Lanjutkan dengan Google** pada Web (`https://jelajahriau.web.id`) dan Android (`jelajahriau://auth/callback`).
