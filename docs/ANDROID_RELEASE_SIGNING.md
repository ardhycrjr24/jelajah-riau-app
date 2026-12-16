# Panduan Android Release Signing — Jelajah Riau (Distribusi APK Sideload)

Dokumen ini menjelaskan tata cara pembuatan, konfigurasi, backup, penggunaan, rotasi, dan pemulihan **Android Release Keystore** untuk distribusi APK langsung (*sideload*, tanpa Google Play Store) pada aplikasi **Jelajah Riau** (`id.ac.jelajahriau.jelajah_riau`).

> **Peringatan Keamanan:** Jangan pernah menyimpan password, private key, berkas `.jks`/`.keystore`, atau `android/key.properties` di dalam Git, GitHub, Cloudflare, dokumentasi, maupun chat log.

---

## 1. Spesifikasi Standar Keystore Proyek

| Parameter | Nilai Standar |
|---|---|
| Lokasi Keystore | `android/app/upload-keystore.jks` *(diabaikan Git)* |
| Format Keystore | PKCS12 (`.jks` modern standar JDK 17/21) |
| Alias Kunci | `jelajah-riau` |
| Algoritma & Ukuran Kunci | `RSA` minimal `2048` bit (disarankan **`4096` bit** untuk masa berlaku jangka panjang) |
| Masa Berlaku | Minimal **25 tahun** (`-validity 10000` hari ≈ 27,4 tahun) |
| Berkas Konfigurasi Lokal | `android/key.properties` *(diabaikan Git, permission `600`)* |
| Fallback ke Debug Keystore | **DILARANG** — `android/app/build.gradle.kts` otomatis membatalkan release build bila konfigurasi tidak tersedia atau tidak lengkap |

---

## 2. Pembuatan Keystore & `android/key.properties` Secara Interaktif

Jalankan perintah berikut **langsung di terminal lokal** (dari root proyek `jelajah-riau-app`). Password dimasukkan secara interaktif (tidak terlihat di layar, tidak tersimpan di riwayat perintah, dan tidak dicetak ke log).

### Langkah A — Buat Keystore Baru (hanya jika belum ada)

Periksa terlebih dahulu agar tidak menimpa keystore lama:

```bash
test ! -f android/app/upload-keystore.jks && keytool -genkeypair -v \
  -storetype PKCS12 \
  -keystore android/app/upload-keystore.jks \
  -alias jelajah-riau \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000
```

Saat `keytool` meminta informasi:
1. Masukkan **keystore password** yang kuat (minimal 16 karakter acak dari password manager) dan konfirmasi ulang.
2. Isi identitas sertifikat (Distinguished Name / DN), misalnya:
   - First and last name (`CN`): `Jelajah Riau Release`
   - Organizational unit (`OU`): `Mobile Engineering`
   - Organization (`O`): `Anak Terubuk Dev`
   - City/Locality (`L`): `Pekanbaru`
   - State/Province (`ST`): `Riau`
   - Country code (`C`): `ID`
3. Pada format PKCS12, `keyPassword` otomatis sama dengan `storePassword`.
4. Kunci hak akses berkas keystore agar hanya dapat dibaca pemilik akun OS:
   ```bash
   chmod 600 android/app/upload-keystore.jks
   ```

### Langkah B — Buat `android/key.properties` Tanpa Mencetak Password

Jalankan blok interaktif berikut di `zsh` (input password disembunyikan menggunakan `read -rs`):

```zsh
(
  umask 077
  printf "Masukkan storePassword keystore jelajah-riau: "
  read -rs STORE_PASS
  printf "\n"
  printf "Masukkan keyPassword (kosongkan jika sama dengan storePassword): "
  read -rs KEY_PASS
  printf "\n"
  [ -z "$KEY_PASS" ] && KEY_PASS="$STORE_PASS"
  cat > android/key.properties <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=jelajah-riau
storeFile=upload-keystore.jks
EOF
  unset STORE_PASS KEY_PASS
)
chmod 600 android/key.properties
```

### Langkah C — Verifikasi Pengabaian Git

Pastikan kedua berkas sensitif **tidak** akan pernah masuk commit Git:

```bash
git check-ignore -v android/key.properties android/app/upload-keystore.jks
git status --short
```

---

## 3. Penggunaan untuk Build APK Release & Verifikasi Sertifikat

### A. Build APK Release (Sideload)

Mode standar / lokal:
```bash
flutter build apk --release
```

Mode produksi penuh (terhubung ke Cloudflare Workers API):
```bash
flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://api.jelajahriau.web.id \
  --dart-define=WEB_APP_ORIGIN=https://jelajahriau.web.id
```

Hasil build berada di:
`build/app/outputs/flutter-apk/app-release.apk`

### B. Verifikasi Tanda Tangan APK (`apksigner`)

Selalu verifikasi APK sebelum dibagikan ke pengguna:

```bash
"${ANDROID_HOME:-$HOME/Library/Android/sdk}"/build-tools/36.0.0/apksigner \
  verify --verbose --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
```

Pastikan pada output verifikasi:
1. Status: `Verifies` (APK Signature Scheme v2/v3 `true`).
2. `Signer #1 certificate DN` **BUKAN** `CN=Android Debug, O=Android, C=US`.
3. Fingerprint SHA-256 cocok dengan catatan sertifikat rilis resmi proyek.

### C. Verifikasi Debug Build Tetap Berjalan

Konfigurasi di `android/app/build.gradle.kts` hanya memvalidasi release signing pada task `*Release*`, sehingga perintah pengembangan berikut tetap bekerja normal:

```bash
flutter build apk --debug
flutter test -r expanded -j 1
```

---

## 4. Strategi Backup Keystore (Sangat Penting untuk Sideload)

Pada distribusi APK sideload (tanpa Google Play App Signing), **tidak ada pihak ketiga yang dapat memulihkan keystore jika hilang**. Terapkan aturan backup **3-2-1**:

1. **Salinan 1 (Aktif — Mesin Kerja):** `android/app/upload-keystore.jks` (`chmod 600`, dilindungi FileVault macOS).
2. **Salinan 2 (Offline Terenkripsi):** Flash drive / SSD eksternal terenkripsi (APFS Encrypted atau VeraCrypt) yang disimpan terpisah secara fisik.
3. **Salinan 3 (Vault Terenkripsi Terpisah):** Lampiran terenkripsi di **Password Manager** tepercaya (mis. 1Password, Bitwarden, KeePassXC ber-database terenkripsi), bersama catatan:
   - `storePassword` & `keyPassword`
   - `keyAlias` (`jelajah-riau`)
   - SHA-256 checksum berkas `upload-keystore.jks` (`shasum -a 256 android/app/upload-keystore.jks`)
   - SHA-256 fingerprint sertifikat publik (`keytool -list -v -keystore android/app/upload-keystore.jks -alias jelajah-riau`)

> **Larangan:** Jangan menyimpan keystore di repositori Git, Google Drive/iCloud tanpa enkripsi sisi klien, email, atau layanan berbagi file publik.

---

## 5. Rotasi Keystore

### Dampak Rotasi pada Distribusi Sideload
- Android menolak pembaruan APK di atas aplikasi terpasang jika sertifikat penandatangan berubah (kecuali memakai *APK Signature Scheme v3 key rotation* dengan keystore lama masih tersedia).
- Karena itu, **jangan merotasi keystore secara rutin tanpa alasan keamanan**. Dengan RSA 4096 dan masa berlaku 25+ tahun, satu keystore dapat dipakai sepanjang siklus hidup aplikasi selama tetap rahasia.

### Kapan Rotasi Wajib Dilakukan
1. Keystore atau password diduga bocor / tidak sengaja terunggah ke repositori publik.
2. Perangkat pengembang hilang/dicuri dalam keadaan tidak terenkripsi.
3. Mendekati masa kedaluwarsa sertifikat (minimal 1 tahun sebelum habis masa berlaku).

### Prosedur Rotasi Terencana (Jika Keystore Lama Masih Aman)
1. Buat keystore baru (`upload-keystore-v2.jks`) dengan alias baru.
2. Gunakan `apksigner rotate` untuk menghasilkan berkas *signing lineage* dari keystore lama ke keystore baru (mendukung APK Signature Scheme v3 pada Android 9+ / API 28+).
3. Uji upgrade di atas versi lama pada perangkat/emulator sebelum rilis ke pengguna.

---

## 6. Pemulihan Keystore & Prosedur Insiden

### A. Pemulihan ke Mesin Baru (Keystore Masih Ada di Backup)
1. Unduh/salin `upload-keystore.jks` dari backup offline terenkripsi ke `android/app/upload-keystore.jks`.
2. Verifikasi integritas checksum SHA-256 berkas terhadap catatan di Password Manager:
   ```bash
   shasum -a 256 android/app/upload-keystore.jks
   ```
3. Setel permission `chmod 600 android/app/upload-keystore.jks`.
4. Buat ulang `android/key.properties` secara interaktif (Langkah 2B) memakai password dari Password Manager.
5. Jalankan `flutter build apk --release` dan pastikan fingerprint SHA-256 dari `apksigner verify --verbose --print-certs` identik dengan rilis sebelumnya.

### B. Jika Keystore Hilang Permanen (Tanpa Backup)
1. Pada distribusi sideload, APK yang ditandatangani dengan keystore baru **tidak dapat** menimpa instalasi lama di perangkat pengguna.
2. Buat keystore baru (Langkah 2A–2B), dokumentasikan fingerprint SHA-256 baru secara publik kepada pengguna uji coba, dan instruksikan pengguna melakukan **uninstall versi lama → install APK versi baru**.
3. Jika aplikasi memakai backend cloud (`api.jelajahriau.web.id`), data profil dan favorit tersinkronkan tetap aman di Cloudflare D1 saat pengguna masuk kembali.

### C. Jika Keystore Bocor / Terkompromi
1. Segera hentikan distribusi APK yang ditandatangani dengan keystore lama.
2. Jika bocor ke Git, hapus dari riwayat (`git filter-repo`), tetapi **tetap anggap kunci lama sudah terkompromi secara permanen**.
3. Terbitkan pengumuman keamanan kepada pengguna, buat keystore baru, dan perbarui seluruh konfigurasi OAuth / SHA-256 yang terikat ke sertifikat Android bila ada.
