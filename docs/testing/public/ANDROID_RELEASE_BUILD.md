# Laporan Build & Verifikasi Signed Release APK — Jelajah Riau

> **Catatan Publikasi:** Salinan laporan audit publik tersanitasi (email pribadi, nama akun pribadi, ID internal D1/user, dan path lokal perangkat telah disamarkan; arsip bukti asli tetap dipertahankan secara lokal tanpa perubahan).

- **Tanggal Build:** 15 Desember 2026 (`21:23 WIB` — diperbarui dengan Android Launcher & Adaptive Icon resmi)
- **Repository:** `<root-proyek>`
- **Status Build & Verifikasi:** **PASS — SIAP DIPASANG & DIUJI DI HP ANDROID FISIK**
- **Status Git & Deployment:** Tidak ada perubahan fitur, backend, D1, OAuth, Cloudflare, deployment, `git commit`, maupun `git push`.

---

## 1. Metadata APK Release Production

| Properti | Nilai Terverifikasi |
|---|---|
| **Lokasi APK** | `build/app/outputs/flutter-apk/app-release.apk` |
| **Ukuran APK** | `62.1 MB` (`62,142,888` byte / `59.26 MiB`) |
| **SHA-256 Berkas APK** | `0ed17b2b4b840852e3519fa079794bec1be1e5c7a84e61631bf9d236da7c594e` |
| **Application ID (`package`)** | `id.ac.jelajahriau.jelajah_riau` |
| **Version Name** | `1.0.0` |
| **Version Code (Build Number)** | `1` |
| **Compile / Target SDK** | `compileSdkVersion 36` / `targetSdkVersion 36` (Android 16) |
| **Arsitektur Native (ABI)** | `arm64-v8a`, `armeabi-v7a`, `x86_64` (universal fat APK) |
| **Ikon Aplikasi Android** | Logo resmi `assets/images/splash-crest.png` (*Lancang Kuning*) pada Adaptive Icon (`mipmap-anydpi-v26/ic_launcher.xml`, latar `#174C3C`, `drawable-mdpi..xxxhdpi/ic_launcher_foreground.png`) & Legacy Icon (`mipmap-mdpi..xxxhdpi/ic_launcher.png`), terverifikasi di `aapt2 dump resources` |
| **Konfigurasi `--dart-define`** | `APP_ENV=production`, `API_BASE_URL=https://api.jelajahriau.web.id`, `WEB_APP_ORIGIN=https://jelajahriau.web.id` |

### Perintah Build yang Dijalankan
```bash
flutter pub get
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=https://jelajahriau.web.id
```

---

## 2. Verifikasi Keystore & Konfigurasi Signing Gradle

*(Seluruh password dan isi `android/key.properties` tidak pernah dicetak ke log, terminal, maupun laporan.)*

| Pemeriksaan | Status | Detail Terverifikasi |
|---|---|---|
| **Lokasi Keystore** | **PASS** | `android/app/upload-keystore.jks` (`4,498` byte) |
| **Alias Keystore** | **PASS** | `jelajah-riau-upload` (`PrivateKeyEntry`) |
| **Berkas Konfigurasi Lokal** | **PASS** | `android/key.properties` (permission `600`, seluruh 4 properti wajib terisi, `storeFile=upload-keystore.jks`) |
| **Guardrail `android/app/build.gradle.kts`** | **PASS** | Task `assembleRelease` menggunakan `signingConfigs.getByName("release")` tanpa fallback debug key; build otomatis dibatalkan jika konfigurasi tidak lengkap |
| **Algoritma & Masa Berlaku Sertifikat** | **PASS** | `4096-bit RSA` (`SHA384withRSA`), berlaku `Tue Dec 15 17:46:07 WIB 2026` s.d. `Sat May 02 17:46:07 WIB 2054` |
| **Identitas Sertifikat (`Owner`/`Issuer`)** | **PASS** | `CN=Jelajah Riau Release, OU=Development, O=Anak Terubuk Dev, L=Bengkalis, ST=Riau, C=ID` |

---

## 3. Verifikasi Tanda Tangan APK (`apksigner verify --verbose --print-certs`)

| Pemeriksaan | Hasil Aktual | Status |
|---|---|---|
| **Status `apksigner verify`** | `Verifies` | **PASS** |
| **APK Signature Scheme v2** | `true` (`Number of signers: 1`) | **PASS** |
| **Signer #1 Certificate DN** | `CN=Jelajah Riau Release, OU=Development, O=Anak Terubuk Dev, L=Bengkalis, ST=Riau, C=ID` *(bukan `CN=Android Debug`)* | **PASS** |
| **Signer #1 Key Algorithm / Size** | `RSA` / `4096` bit | **PASS** |
| **APK Signer #1 SHA-256 Digest** | `8f3a7c22014c8720ce36591a9927cffca4b8847e6622f201e54d678e3bd5e9ec` | **PASS** |
| **Keystore `keytool -list -v` SHA-256** | `8F:3A:7C:22:01:4C:87:20:CE:36:59:1A:99:27:CF:FC:A4:B8:84:7E:66:22:F2:01:E5:4D:67:8E:3B:D5:E9:EC` | **PASS** |
| **Pencocokan Sertifikat APK vs Keystore** | **`EXACT_MATCH`** (identik bit-for-bit) | **PASS** |
| **APK Signer #1 SHA-1 Digest** | `611b2efacaa6361ac87a71cc0bcce270d985454d` | **PASS** |

---

## 4. Verifikasi Kebersihan Git (Keamanan Rahasia)

Diverifikasi melalui `git check-ignore -v` dan `git status --short`:
- `android/key.properties` → diabaikan oleh `android/.gitignore:12` (**tidak terlacak Git**)
- `android/app/upload-keystore.jks` → diabaikan oleh `android/.gitignore:14` (**tidak terlacak Git**)
- `build/app/outputs/flutter-apk/app-release.apk` → diabaikan oleh `.gitignore:63` (**tidak terlacak Git**)
- Hasil inspeksi `git status --short`: `GIT_CLEAN_NO_KEYSTORE_OR_APK` (**0** file keystore/password/APK masuk Git).

---

## 5. Kesiapan Pemasangan & Catatan Uji di HP Android Fisik

- **Status Kesiapan:** **SIAP DIPASANG** di HP Android fisik (mendukung `arm64-v8a` & `armeabi-v7a`, terhubung ke API production `https://api.jelajahriau.web.id`, autentikasi dummy dinonaktifkan saat compile-time karena `APP_ENV=production`).
- **Catatan Instalasi Sideload:**
  1. Jika versi **debug** `id.ac.jelajahriau.jelajah_riau` pernah terpasang di HP fisik sebelumnya, **uninstall versi debug terlebih dahulu** sebelum memasang `app-release.apk` (Android menolak menimpa APK yang berbeda sertifikat).
  2. Aktifkan izin *Install unknown apps* pada file manager/browser saat memasang langsung di HP, atau pasang melalui USB debugging (`adb install build/app/outputs/flutter-apk/app-release.apk`).
  3. **Saran hardening lokal (opsional):** Jalankan `chmod 600 android/app/upload-keystore.jks` (saat ini `644`) dan simpan cadangan terenkripsi keystore sesuai strategi backup 3-2-1 di `docs/ANDROID_RELEASE_SIGNING.md`.
