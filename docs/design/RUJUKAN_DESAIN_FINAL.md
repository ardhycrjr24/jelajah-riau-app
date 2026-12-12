# Rujukan Desain Final — Jelajah Riau

**Status:** Berlaku sejak 12 Desember 2026
**Sifat:** Satu implementasi Flutter dengan **dua rujukan desain** yang berbeda menurut area aplikasi.

Dokumen ini menetapkan rujukan visual resmi agar tidak ada ambiguitas antara arsip
desain V1–V4 dan tampilan aplikasi yang benar-benar berjalan. Seluruh arsip desain
(V1, V2, V2.1, V3, V4, termasuk seluruh revisi `.figcraft` dan ekspor PNG) tetap
dipertahankan di repositori dan tidak dihapus maupun di-*ignore*.

---

## 1. Ringkasan Rujukan

| Area aplikasi | Rujukan desain resmi | Berkas acuan |
| --- | --- | --- |
| Splash Screen (native + Flutter) | **V2.1 — M4 `rev4` + revisi branding M3** | `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft`; ekspor `design/v2.1/exports/milestone-3-branding-rev/02-splash-flutter-animated.png`; native `android/app/src/main/res/drawable-nodpi/splash_crest_v21.png` |
| LoginScreen (header/identitas) | **V2.1 — M3 branding rev** | `design/v2.1/exports/milestone-3/03-login-default.png`; crest bersama `assets/images/splash-crest.png` |
| Home & Direktori 12 wilayah | **V4 Concept B refined** (*Modern Cultural Atlas*) | `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft`; ekspor `design/v4-hybrid-melayu/exports/14-concept-b-home-refined.png`, `05-concept-b-home-viewport.png`, `06-concept-b-home-full-12-regions.png` |
| Detail destinasi | **V4 Concept B refined** | ekspor `design/v4-hybrid-melayu/exports/15-concept-b-detail-siak-refined-selected.png` dan `16-concept-b-detail-siak-refined-unselected.png` |
| Komponen tombol & kontrol | **V4 Concept B refined** | `lib/widgets/atlas_buttons.dart`; acuan `design/v4-hybrid-melayu/exports/13-concept-b-button-interaction-system.png` |

**Integritas berkas acuan:**

| Berkas | SHA-256 |
| --- | --- |
| `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft` | `d2369d16365067019db1ed92bef26a958ff2ab4019d1e548872c8734449a9e7b` |
| `design/v4-hybrid-melayu/jelajah-riau-hybrid-melayu.figcraft` | `17e635703e9526ad6cbebd234d4924c9ddc2c1190fefdeb35f5ceb15506fb1eb` |
| `assets/images/splash-crest.png` | `61fd854aa0b68639cffe3bdf1e8f2186b5ddec74fd5561cbd538576fa9901128` |

---

## 2. Implementasi yang Memakai Rujukan Tersebut

| Area | Berkas implementasi |
| --- | --- |
| Splash | `lib/screens/splash_screen.dart`, `lib/main.dart` (`showSplash: true`), resource `res/values-v31/styles.xml`, `res/values-night-v31/styles.xml`, `res/drawable*/launch_background.xml`, `res/values/colors.xml` |
| Login | `lib/screens/login_screen.dart` |
| Identitas bersama | `lib/widgets/jelajah_crest.dart` (dipakai Splash dan Login, satu aset `assets/images/splash-crest.png`) |
| Home/Direktori | `lib/screens/home_screen.dart`, `lib/screens/daftar_screen.dart`, `lib/widgets/kab_kota_card.dart` (varian `atlasRow`) |
| Detail | `lib/screens/detail_screen.dart` |
| Tombol/aksi | `lib/widgets/atlas_buttons.dart` |
| Pendukung | `lib/theme/app_theme.dart`, `lib/data/kab_kota_koridor.dart`, `lib/widgets/pucuk_rebung_divider.dart` |

Tipografi dan warna mengikuti token bersama di `lib/theme/app_theme.dart`
(Playfair Display untuk judul, Lato untuk teks UI, Hijau Tua Melayu, Marun Melayu,
Gading `#F4EBDD`, Emas Songket).

---

## 3. Artefak yang Tidak Menjadi UI Aktif

Artefak berikut **tetap disimpan sebagai riwayat desain**, tetapi bukan rujukan
tampilan aplikasi saat ini:

- V2.1 M4 `rev4` Home/Direktori/Detail (`design/v2.1/exports/milestone-4/`,
  `milestone-4-rev4/`) — dipakai sebagai dasar struktur konten, bukan tampilan aktif.
- V4 Tahap C final hybrid A+B (`design/v4-hybrid-melayu/exports/08`–`12`) —
  alternatif yang didokumentasikan pada `TAHAP_C_FINAL_SPECIFICATION.md`.
- V1, V2, V3, dan Concept A V4 — eksplorasi arah desain.
- Seluruh revisi `.figcraft` (`rev`, `rev2`, `rev3`) — riwayat revisi.

Tidak ada berkas desain yang dihapus, dipindahkan, atau di-*ignore*.

---

## 4. Aturan Perubahan

1. Perubahan rujukan desain per area hanya boleh dilakukan setelah persetujuan pengguna.
2. Bila rujukan berubah, dokumen ini, `README.md`, `LOG_PROMPT.md`, dan
   `docs/design/v2.1/FINAL_COMPLIANCE_AUDIT.md` harus diperbarui pada perubahan yang sama.
3. Splash dan Login wajib tetap memakai satu aset crest yang sama
   (`assets/images/splash-crest.png` melalui `JelajahCrest`).
4. Arsip desain tidak boleh dihapus atau di-*ignore* (lihat
   `docs/design/v2.1/IMPLEMENTATION_HANDOFF.md` §15).

---

## 5. Bukti Verifikasi

Verifikasi aktual pada emulator `jelajah_riau_pixel` (Android 16/API 36,
1080×2400) tanggal 12 Desember 2026 tersimpan di `demo-output/final-verification/`
(folder lokal, di-*ignore* Git):

- `01-splash-v21.png`, `02-login-v21.png`, `03-home-v21.png`, `04-detail-v21.png`
- `08-crest-consistency.png` (crest Splash = Login)
- `11-reference-vs-actual.png` (splash referensi V2.1 vs hasil aktual)
- `REPORT.md`

Hasil: `flutter analyze` bersih, 97 pengujian otomatis lulus, cold start tanpa
layar putih, dan tidak ada overflow pada log perangkat.