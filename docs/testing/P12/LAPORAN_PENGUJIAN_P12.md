# Laporan Pengujian — Pertemuan 12 (P12): REST API + Review & Penilaian

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **Lingkungan Pengujian:** macOS Apple Silicon · Flutter `3.47.2` (stable) · Dart `3.13.2` · `flutter_test` (Dart VM)
- **Status Perangkat/Emulator Android & OpenWeather Live:** Belum tersedia Android SDK/AVD (`flutter doctor`: `[✗] Android toolchain`) dan belum dijalankan menggunakan `env.json` API key live
- **Tanggal Pengujian:** 2026-12-09
- **Acuan:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P12 REST API dan Penilaian.docx`, `P12 REST API dan Penilaian.pptx`, [`RENCANA_IMPLEMENTASI_P12.md`](./RENCANA_IMPLEMENTASI_P12.md)

---

## 1. Ringkasan Hasil Pengujian Otomatis (`flutter test` — Dart VM)

- `flutter analyze`: **No issues found!** (`0` error, `0` warning, `0` deprecated)
- `dart fix --dry-run`: **Nothing to fix!**
- `flutter test -r compact -j 1`: **75 / 75 pengujian otomatis lulus** lintas **10 berkas test** (60 pengujian P8–P11 tetap lulus utuh + 15 pengujian baru P12):

| Berkas Test | Cakupan | Jumlah Test | Hasil |
| :--- | :--- | :---: | :---: |
| `test/widget_test.dart` | Pengujian widget P8 (daftar, pencarian, detail, tema M3 teal) | 8 | Lulus (8/8) |
| `test/p8_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P8 | 1 | Lulus (1/1) |
| `test/p9_auth_test.dart` | Unit validator & widget test autentikasi P9 | 19 | Lulus (19/19) |
| `test/p9_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P9 | 1 | Lulus (1/1) |
| `test/p10_navigation_test.dart` | Pengujian navigasi, state tab, profil, edit nama, & logout P10 | 11 | Lulus (11/11) |
| `test/p10_screenshots_test.dart` | Verifikasi tampilan & perekaman screenshot P10 | 1 | Lulus (1/1) |
| `test/p11_favorit_native_test.dart` | Unit test `FavoritProvider` (9) & widget test P11 (9) pada Dart VM | 18 | Lulus (18/18) |
| `test/p11_screenshots_test.dart` | Verifikasi tampilan & perekaman 4 screenshot P11 | 1 | Lulus (1/1) |
| `test/p12_cuaca_test.dart` | Unit test `Cuaca` (2), `CuacaService` (6), & widget test `CuacaCard`/`DetailScreen` (6) via `MockClient` | 14 | Lulus (14/14) |
| `test/p12_screenshots_test.dart` | Verifikasi tampilan & perekaman 4 screenshot P12 (`MockClient`) | 1 | Lulus (1/1) |
| **Total** | **Seluruh suite otomatis P8–P12 (Dart VM)** | **75** | **Lulus (75/75)** |

> **Penegasan Batasan Pengujian (Pelaporan Jujur):**
> 1. Pengujian otomatis P12 di Dart VM menggunakan `MockClient` bawaan `package:http/testing.dart` dan `FakeFavoritStorage`, **bukan** pemanggilan OpenWeather API live maupun perangkat/emulator Android nyata.
> 2. Lulusnya 75/75 pengujian otomatis di Dart VM **tidak dilaporkan sebagai bukti bahwa OpenWeather API live atau pengujian manual Android telah berhasil dilakukan**.
> 3. **Kasus 1–6 P12** pada perangkat Android dengan OpenWeather API live berstatus **`PENDING`**, dan **3 kasus manual native P11 (Kasus 3, 6, 7)** tetap berstatus **`PENDING`** sesuai [`LAPORAN_PENGUJIAN_P11.md`](../P11/LAPORAN_PENGUJIAN_P11.md).

---

## 2. Tabel Verifikasi Package `http` (Jobsheet P12 Langkah 1)

Diverifikasi langsung dari `https://pub.dev/api/packages/http` pada tanggal **2026-12-09** dan dipasang melalui `flutter pub add http` tanpa menuliskan versi manual:

| Package | Sumber `pub.dev` | Versi Terpasang (`pubspec.yaml`) | Update Terakhir (UTC) | Publisher Terverifikasi & Skor | Dukungan Android | Perbandingan API README vs Kode Aktual |
| :--- | :--- | :---: | :---: | :--- | :---: | :--- |
| **`http`** | `https://pub.dev/packages/http` | `^1.6.0` | `2025-11-10` | `dart.dev` (resmi tim Dart) · `160/160` · `8,483` likes | Ya (`is:null-safe`, `is:dart3-compatible`, semua platform Flutter) | Sesuai — `lib/services/cuaca_service.dart` memakai `import 'package:http/http.dart' as http;`, `Uri.https(...)`, `client.get(uri).timeout(...)`, penanganan `http.ClientException`, serta penutupan `client.close()` hanya untuk client internal |

---

## 3. Tabel Pengujian 7 Kasus Resmi (Jobsheet P12 Langkah 5)

| No | Yang Dicoba (Jobsheet P12) | Hasil yang Diharapkan | Status Otomatis Dart VM (`flutter test` — `MockClient`) | Status Manual Android & OpenWeather Live |
| :-: | :--- | :--- | :---: | :---: |
| 1 | Buka Detail Pekanbaru | Loading sebentar, lalu cuaca tampil | ✓ Lulus (`P12-U03`, `P12-W01` — `lat=0.5071&lon=101.4478`, loading → sukses) | **`PENDING`** *(menunggu Android + `env.json` live)* |
| 2 | Buka Detail Kepulauan Meranti | Cuaca tampil (diambil dari koordinat) | ✓ Lulus (`P12-U03`, `P12-W02` — `lat=1.01&lon=102.71`) | **`PENDING`** *(menunggu Android + `env.json` live)* |
| 3 | Nyalakan mode pesawat, buka Detail | Pesan error dan tombol `Coba lagi` | ✓ Lulus (`P12-U08`, `P12-W03` — simulasi `SocketException`/`ClientException`) | **`PENDING`** *(wajib uji mode pesawat nyata di Android)* |
| 4 | Matikan mode pesawat, tap `Coba lagi` | Cuaca tampil | ✓ Lulus (`P12-W03` — `setState` mengganti `Future`, cuaca tampil, `MockClient` tidak tertutup) | **`PENDING`** *(wajib uji pulih jaringan nyata di Android)* |
| 5 | Jalankan tanpa `--dart-define-from-file` | Pesan `"API key belum diatur"`, tidak crash | ✓ Lulus (`P12-U04`, `P12-W04` — 0 request jaringan, pesan ramah, tidak crash) | **`PENDING`** *(wajib uji `flutter run` tanpa flag di Android)* |
| 6 | Di Detail, tap ikon hati beberapa kali | Cuaca tidak dimuat ulang | ✓ Lulus (`P12-W05` — tap hati 3×, jumlah request HTTP tetap `1`) | **`PENDING`** *(verifikasi visual langsung di Android)* |
| 7 | Jalankan `git status` | `env.json` tidak muncul | ✓ Terverifikasi lokal via `.gitignore` baris 33 & `git check-ignore -v env.json` (`env.json` diabaikan Git dan tidak dibuat palsu) | Terverifikasi lokal (ulang `git status` setelah membuat `env.json` lokal) |

---

## 4. Ringkasan Unit & Widget Test P12 (`test/p12_cuaca_test.dart`)

| ID Test | Skenario yang Diuji | Hasil |
| :---: | :--- | :---: |
| `P12-U01` | `Cuaca.fromJson` memetakan angka `double` maupun `int` (`temp`, `wind.speed`) dan menghasilkan `iconUrl` | ✓ Lulus |
| `P12-U02` | `Cuaca.fromJson` melempar `FormatException` untuk JSON kosong/cacat | ✓ Lulus |
| `P12-U03` | HTTP `200` Pekanbaru & Kepulauan Meranti memakai `units=metric`, `lang=id`, `appid` dan **tidak menutup** client injeksi | ✓ Lulus |
| `P12-U04` | API key kosong melempar `"API key belum diatur"` tanpa request HTTP | ✓ Lulus |
| `P12-U05` | HTTP `401` melempar `"API key salah atau belum aktif"` tanpa membocorkan API key/URL | ✓ Lulus |
| `P12-U06` | HTTP `500` melempar pesan error jelas (`kode 500`) tanpa membocorkan API key/URL | ✓ Lulus |
| `P12-U07` | Timeout default `10 detik` & `TimeoutException` tertangani jelas tanpa membocorkan key/URL | ✓ Lulus |
| `P12-U08` | `SocketException` & `http.ClientException` (dengan URI ber-key) tertangani tanpa membocorkan key/URL dan tidak menutup client eksternal | ✓ Lulus |
| `P12-W01` | `DetailScreen` Pekanbaru: loading → sukses tepat di bawah Card info + `Image.network` fallback aman | ✓ Lulus |
| `P12-W02` | `DetailScreen` Kepulauan Meranti mengirim `lat=1.01`, `lon=102.71` | ✓ Lulus |
| `P12-W03` | Transisi offline → error + `Coba lagi` → online sukses via `setState` | ✓ Lulus |
| `P12-W04` | Tanpa API key tampil `"API key belum diatur"` tanpa crash | ✓ Lulus |
| `P12-W05` | Tap ikon hati favorit 3× di `DetailScreen` mempertahankan jumlah request HTTP = `1` | ✓ Lulus |
| `P12-W06` | `CuacaCard` hanya memuat ulang di `didUpdateWidget` ketika `lat`/`lon` berubah | ✓ Lulus |

---

## 5. Catatan Error & Solusi Selama Implementasi P12

| No | Pesan Error (Singkat) | Penyebab | Cara Memperbaiki |
| :-: | :--- | :--- | :--- |
| 1 | `flutter analyze` info: `prefer_initializing_formals` pada `lib/services/cuaca_service.dart:32-33` | Parameter `apiKey` dan `timeout` di constructor `CuacaService` disalin secara manual ke field privat `_apiKey` dan `_timeout`. | Mengubah keduanya menjadi `final` field dengan initializing formal (`this.apiKey`, `this.timeout = defaultTimeout`). |
| 2 | `A Timer is still pending even after the widget tree was disposed` pada `test/p12_screenshots_test.dart` | Pada skenario screenshot loading Siak, `Completer<http.Response>` sengaja dibiarkan menggantung sehingga timer `.timeout(Duration(seconds: 10))` masih aktif saat test selesai. | Menyelesaikan `loadingCompleter.complete(...)` dan `await tester.pumpAndSettle()` setelah screenshot loading tersimpan. |

---

## 6. Bukti Screenshot P12 & Status Pengujian `PENDING`

### Screenshot P12 yang Terekam & Diverifikasi Visual (`412×917 @ 2×`, Data Mock — Tanpa API Key Asli)
1. [`p12-01-detail-pekanbaru-cuaca-sukses.png`](./screenshots/p12-01-detail-pekanbaru-cuaca-sukses.png) — Detail Pekanbaru dengan `CuacaCard` sukses tepat di bawah Card info (`29°C`, `Awan tersebar`, `Kelembapan 78%`, `Angin 2.1 m/s`).
2. [`p12-02-detail-siak-cuaca-loading.png`](./screenshots/p12-02-detail-siak-cuaca-loading.png) — Detail Siak dengan `CuacaCard` loading (`CircularProgressIndicator` + `Memuat data cuaca terkini...`).
3. [`p12-03-detail-meranti-cuaca-error.png`](./screenshots/p12-03-detail-meranti-cuaca-error.png) — Detail Kepulauan Meranti dengan `CuacaCard` error koneksi + tombol `Coba lagi`.
4. [`p12-04-detail-tanpa-apikey.png`](./screenshots/p12-04-detail-tanpa-apikey.png) — Detail Pekanbaru tanpa API key menampilkan `"API key belum diatur"` + tombol `Coba lagi`.

### Status Pengujian Manual Android yang Tetap `PENDING`
- **P12 Kasus 1–6 (Android + OpenWeather Live):** **`PENDING`** (menunggu `env.json` lokal pengguna & emulator/HP Android).
- **P11 Kasus 3, 6, 7 (Manual Native Android):** Tetap **`PENDING`** (persistensi SQLite pasca force-stop, browser Wikipedia nyata + screenshot, dialer nyata).

### Instruksi Membuat `env.json` Lokal & Menjalankan di Android
1. Salin `env.example.json` menjadi `env.json` di root proyek (`cp env.example.json env.json`).
2. Isi nilai `"OWM_API_KEY"` di `env.json` dengan API key OpenWeather milik Anda (key baru bisa memerlukan waktu aktivasi hingga 2 jam).
3. Pastikan `git status` **tidak** menampilkan `env.json`.
4. Jalankan pada perangkat/emulator Android dengan:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
5. Uji Kasus 1–6 P12 (serta Kasus 3, 6, 7 P11) lalu perbarui status **`PENDING`** setelah benar-benar diverifikasi.
