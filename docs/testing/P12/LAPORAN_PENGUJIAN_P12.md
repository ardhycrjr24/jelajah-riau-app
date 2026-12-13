# Laporan Pengujian — Pertemuan 12 (P12): REST API + Review & Penilaian

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **Lingkungan Pengujian Otomatis:** macOS Apple Silicon · Flutter `3.47.2` (stable) · Dart `3.13.2` · `flutter_test` (Dart VM)
- **Lingkungan Pengujian Live:** Emulator Android `jelajah_riau_pixel` (`emulator-5554`) · Android 16 / API 36 · 1080×2400 px @ 420 dpi · APK debug dengan `--dart-define-from-file=env.json`
- **Status Perangkat/Emulator Android & OpenWeather Live:** **Tersedia dan diuji live** sejak 13 Desember 2026 (respons HTTP 200). Emulator sudah tersedia sejak 12 Desember 2026; keterangan lama pada laporan ini ("Android SDK/AVD belum tersedia") tidak lagi berlaku.
- **Tanggal Pengujian:** 2026-12-09 (otomatis Dart VM) · pembaruan live **2026-12-13**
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

> **Pembaruan 13 Desember 2026:** seluruh suite proyek kini **97 pengujian lulus**
> (`flutter test`, mencakup tambahan `test/splash_v21_test.dart`,
> `test/login_v21_test.dart`, dan `test/concept_b_atlas_test.dart`). Rincian P12
> tetap 14 pengujian pada tabel di atas.

> **Penegasan Batasan Pengujian (Pelaporan Jujur):**
> 1. Pengujian otomatis P12 di Dart VM menggunakan `MockClient` bawaan `package:http/testing.dart` dan `FakeFavoritStorage`, **bukan** pemanggilan OpenWeather API live maupun perangkat/emulator Android nyata.
> 2. Lulusnya pengujian otomatis Dart VM **bukan** bukti API live. Bukti live dicatat terpisah pada §3 dan §6 berdasarkan pengujian 13 Desember 2026 di emulator.
> 3. **Kasus 1–5 P12** kini **`PASS`** pada pengujian live Android (lihat §3). **Kasus 6 tetap `BLOCKED`** untuk pembuktian jumlah request HTTP live (tidak ada instrumentasi penghitung request), dan **3 kasus manual native P11 (Kasus 3, 6, 7)** tetap **`PENDING`** sesuai [`LAPORAN_PENGUJIAN_P11.md`](../P11/LAPORAN_PENGUJIAN_P11.md).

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
| 1 | Buka Detail Pekanbaru | Loading sebentar, lalu cuaca tampil | ✓ Lulus (`P12-U03`, `P12-W01` — `lat=0.5071&lon=101.4478`, loading → sukses) | **`PASS`** (13 Des 2026, emulator) — `24°C`, `100%`, `2.6 m/s`; identik dengan respons OpenWeather live `lat=0.5071&lon=101.4478` (`demo-output/live-weather/11-detail-pekanbaru-live.png`) |
| 2 | Buka Detail Kepulauan Meranti | Cuaca tampil (diambil dari koordinat) | ✓ Lulus (`P12-U03`, `P12-W02` — `lat=1.01&lon=102.71`) | **`PASS`** (13 Des 2026, emulator) — `25°C`, `94%`, `0.7 m/s`; identik dengan API untuk `lat=1.01&lon=102.71` (`demo-output/live-weather/12-detail-meranti-live.png`) |
| 3 | Nyalakan mode pesawat, buka Detail | Pesan error dan tombol `Coba lagi` | ✓ Lulus (`P12-U08`, `P12-W03` — simulasi `SocketException`/`ClientException`) | **`PASS`** (13 Des 2026, emulator) — airplane mode aktif, muncul `Tidak dapat terhubung ke server cuaca. Periksa koneksi internet Anda.` + tombol `Coba lagi` (`demo-output/live-weather/08-offline-error.png`) |
| 4 | Matikan mode pesawat, tap `Coba lagi` | Cuaca tampil | ✓ Lulus (`P12-W03` — `setState` mengganti `Future`, cuaca tampil, `MockClient` tidak tertutup) | **`PASS`** (13 Des 2026, emulator) — jaringan pulih, tap `Coba lagi` → `25°C`, `95%`, `0.6 m/s` (Siak), identik dengan API (`demo-output/live-weather/09-retry-success.png`) |
| 5 | Jalankan tanpa `--dart-define-from-file` | Pesan `"API key belum diatur"`, tidak crash | ✓ Lulus (`P12-U04`, `P12-W04` — 0 request jaringan, pesan ramah, tidak crash) | **`PASS`** (13 Des 2026, emulator) — APK debug tanpa dart-define: `API key belum diatur` + `Coba lagi`, proses tetap hidup, tanpa `FATAL EXCEPTION` (`demo-output/live-weather/10-no-key.png`) |
| 6 | Di Detail, tap ikon hati beberapa kali | Cuaca tidak dimuat ulang | ✓ Lulus (`P12-W05` — tap hati 3×, jumlah request HTTP tetap `1`) | **`BLOCKED`** — 3× tap hati tidak memunculkan state loading/error dan nilai cuaca tetap (`demo-output/live-weather/13-heart-3x.png`), tetapi jumlah request HTTP live tidak dapat dihitung tanpa instrumentasi/log jaringan |
| 7 | Jalankan `git status` | `env.json` tidak muncul | ✓ Terverifikasi lokal via `.gitignore` baris 33 & `git check-ignore -v env.json` (`env.json` diabaikan Git dan tidak dibuat palsu) | **`PASS`** — `git status --short` bersih; `env.json` tetap ter-*ignore* dan tidak ikut staged/commit |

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

### Status Pengujian Live Android (13 Desember 2026)

**Lingkungan:** emulator `jelajah_riau_pixel` (`emulator-5554`), Android 16/API 36,
1080×2400 @ 420 dpi; APK debug dibangun dengan `--dart-define-from-file=env.json`
lalu dipasang via `adb install -r`.

| Kasus | Status | Bukti aktual |
| :---: | :---: | :--- |
| 1 | **`PASS`** | Pekanbaru `24°C · 100% · 2.6 m/s` = API |
| 2 | **`PASS`** | Kepulauan Meranti `25°C · 94% · 0.7 m/s` = API |
| 3 | **`PASS`** | Airplane mode → pesan koneksi + `Coba lagi` |
| 4 | **`PASS`** | Online kembali → `Coba lagi` → Siak `25°C · 95% · 0.6 m/s` = API |
| 5 | **`PASS`** | Build tanpa key → `API key belum diatur`, tanpa crash |
| 6 | **`BLOCKED`** | Visual stabil setelah 3× tap hati; jumlah request live tidak terukur |
| 7 | **`PASS`** | `env.json` ter-*ignore*, `git status` bersih |

Perubahan kota (Siak → Bengkalis) ikut diuji: `25°C · 95% · 0.6 m/s` →
`27°C · 87% · 1.7 m/s`, masing-masing identik dengan API untuk koordinat kota
tersebut (`0.8000,102.0500` dan `1.4700,102.1000`).

Keseluruhan pengujian: **tanpa `FATAL EXCEPTION`, tanpa `E/flutter`, tanpa
overflow**; API key tidak muncul di logcat (0 kemunculan) maupun screenshot.

Bukti live (folder lokal `demo-output/live-weather/`, di-*ignore* Git):
1. `06-detail-siak-live.png` — Siak sukses (`25°C`).
2. `07-detail-bengkalis-live.png` — Bengkalis sukses (`27°C`).
3. `08-offline-error.png` — error mode pesawat + `Coba lagi`.
4. `09-retry-success.png` — sukses setelah `Coba lagi`.
5. `10-no-key.png` — tanpa API key.
6. `11-detail-pekanbaru-live.png` — Pekanbaru sukses.
7. `12-detail-meranti-live.png` — Kepulauan Meranti sukses.
8. `13-heart-3x.png` — setelah 3× tap hati, cuaca tetap tampil.

### Status yang Masih Tertunda
- **P12 Kasus 6 (bukti jumlah request live):** **`BLOCKED`** — perlu instrumentasi
  penghitung request/log jaringan; pengujian `MockClient` (`P12-W05`) tetap lulus.
- **P11 Kasus 3, 6, 7 (Manual Native Android):** Tetap **`PENDING`** (persistensi
  SQLite pasca force-stop, browser Wikipedia nyata + screenshot, dialer nyata).

### Instruksi Membuat `env.json` Lokal & Menjalankan di Android
1. Salin `env.example.json` menjadi `env.json` di root proyek (`cp env.example.json env.json`).
2. Isi nilai `"OWM_API_KEY"` di `env.json` dengan API key OpenWeather milik Anda (key baru bisa memerlukan waktu aktivasi hingga 2 jam).
3. Pastikan `git status` **tidak** menampilkan `env.json`.
4. Jalankan pada perangkat/emulator Android dengan:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
   atau bangun APK debug:
   ```bash
   flutter build apk --debug --dart-define-from-file=env.json
   adb install -r build/app/outputs/flutter-apk/app-debug.apk
   ```
5. Untuk menguji Kasus 5, bangun APK **tanpa** flag dart-define
   (`flutter build apk --debug`), pasang, lalu buka Detail.
6. Catatan keamanan: nilai dart-define bersifat *compile-time* dan tertanam pada
   APK; memadai untuk latihan, bukan produksi. `env.json` tetap tidak dilacak Git.
7. Status terbaru: Kasus 1–5 **`PASS`**, Kasus 6 **`BLOCKED`** (lihat §3 dan §6);
   Kasus 3, 6, 7 P11 tetap **`PENDING`**.
