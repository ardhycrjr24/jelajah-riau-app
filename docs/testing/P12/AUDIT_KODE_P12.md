# Laporan Audit Kode — Pertemuan 12 (P12)

- **Proyek:** Jelajah Riau (`jelajah_riau`)
- **SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2`
- **Tanggal Audit:** 2026-12-09
- **Basis Checkpoint Sebelumnya:** P8 `c844c3d` → P9 `c2872e9` → P10 `52e96d9` → P11 `680497f`

---

## 1. Metode Audit

1. **Pemeriksaan Otomatis:** `flutter analyze`, `dart fix --dry-run`, `flutter test -r compact -j 1`, `git diff --check`, `git check-ignore -v env.json`, serta pemindaian kunci 32-hex (`git grep -nE "[0-9a-f]{32}"`) pada kode, test, dan dokumentasi.
2. **Pemeriksaan Manual Baris-per-Baris:** Inspeksi langsung terhadap `pubspec.yaml`, `.gitignore`, `env.example.json`, `android/app/src/main/AndroidManifest.xml`, `lib/models/cuaca.dart`, `lib/services/cuaca_service.dart`, `lib/widgets/cuaca_card.dart`, `lib/screens/detail_screen.dart`, serta seluruh diff test lama.

---

## 2. Tabel Audit 6 Poin Wajib (Jobsheet P12 Langkah 6)

| No | Yang Diperiksa (Jobsheet P12) | Bukti Aktual pada Kode Sumber | Sudah Benar? |
| :-: | :--- | :--- | :---: |
| 1 | Tidak ada API key yang tertulis di kode | `lib/services/cuaca_service.dart:13` membaca `const String.fromEnvironment('OWM_API_KEY')`. Pemindaian kunci pada `lib/`, `test/`, `env.example.json`, dan `docs/` menghasilkan **0** API key asli; pesan error juga tidak menyertakan URL mentah maupun API key. | ✓ |
| 2 | `env.json` ada di `.gitignore` | `.gitignore:33` mencantumkan `env.json`, diverifikasi via `git check-ignore -v env.json` → `.gitignore:33:env.json`. File `env.example.json` hanya berisi placeholder palsu, dan `env.json` tidak dibuat di repositori. | ✓ |
| 3 | `Future` dibuat di `initState`, bukan di `build` | `lib/widgets/cuaca_card.dart:33-37` menginisialisasi `_futureCuaca = _service.ambilCuaca(widget.lat, widget.lon)` di `initState()`, `didUpdateWidget` (`40-51`) hanya memuat ulang bila koordinat/service berubah, dan `_muatUlang()` (`54-58`) mengganti `_futureCuaca` di dalam `setState()`. Teruji pada `P12-W05` (tap hati 3×, jumlah request tetap `1`). | ✓ |
| 4 | Ada timeout dan pesan error yang jelas | `lib/services/cuaca_service.dart:21, 55-103`: `defaultTimeout = Duration(seconds: 10)`, `client.get(uri).timeout(timeout)`, penanganan key kosong (`"API key belum diatur"`), HTTP `401` (`"API key salah atau belum aktif"`), `404`, `429`, status lain (`kode N`), `TimeoutException`, `SocketException`, `http.ClientException`, dan `FormatException`. | ✓ |
| 5 | `AndroidManifest` utama punya permission `INTERNET` | `android/app/src/main/AndroidManifest.xml:2` menambahkan `<uses-permission android:name="android.permission.INTERNET" />` sebelum `<application>`, sambil mempertahankan blok `<queries>` P11 (`PROCESS_TEXT`, `https`, `tel`) dan tetap **tanpa** `CALL_PHONE`. | ✓ |
| 6 | `flutter analyze` tidak menampilkan `deprecated` | `flutter analyze` → `No issues found!`, `dart fix --dry-run` → `Nothing to fix!`, dan inspeksi manual pada seluruh berkas `lib/` menemukan **0** API deprecated. | ✓ |

**Skor Audit Jobsheet P12 Langkah 6:** **6/6 poin terpenuhi**.

---

## 3. Audit Tambahan — Keamanan, Kepemilikan Client, & Kompatibilitas P8–P11

| Aspek Pemeriksaan | Hasil Verifikasi |
| :--- | :--- |
| Kepemilikan `http.Client` di `CuacaService` | `lib/services/cuaca_service.dart:62-63, 104-106`: `ownsClient = _injectedClient == null`; `client.close()` di `finally` hanya dieksekusi untuk client internal, tidak menutup `MockClient` injeksi (teruji pada `P12-U03`–`P12-U08` & `P12-W03`). |
| Pemasangan package (`pubspec.yaml`) | Hanya `http: ^1.6.0` ditambahkan melalui `flutter pub add http` (0 package tambahan di luar izin dosen). |
| Fallback `Image.network` di `CuacaCard` | `lib/widgets/cuaca_card.dart:278-288` melengkapi `Image.network(cuaca.iconUrl)` dengan `errorBuilder` ikon `Icons.cloud_outlined` agar aman saat offline maupun di Dart VM test. |
| Posisi `CuacaCard` di `DetailScreen` | `lib/screens/detail_screen.dart:212-216` menempatkan `CuacaCard` tepat di bawah Card info (Ibu Kota & Koordinat) dan di atas Card `Tentang Wilayah` (teruji posisi geometris pada `P12-W01`). |
| Penyesuaian selektor `P11-W08` | `test/p11_favorit_native_test.dart:683-693` memperketat selektor menjadi `find.descendant(of: find.byKey(const Key('detail_favorit_btn')), matching: find.byType(CircularProgressIndicator))` — memperjelas target tanpa melemahkan assertion. |
| Keutuhan `BRIEF.md`, `kab_kota.dart`, & `kab_kota_data.dart` | `git diff` **kosong** (utuh 100%). |
| Keutuhan fitur & pengujian P8–P11 | Seluruh **60/60** pengujian lama P8–P11 lulus bersama 15 pengujian baru P12 (total **75/75**). |
| Batasan keamanan `--dart-define` (Slide 8) | Dicatat secara transparan: `--dart-define-from-file=env.json` menjaga key keluar dari Git, namun nilai compile-time tetap terbawa pada biner APK sehingga hanya memadai untuk latihan/key gratis; produksi sungguhan membutuhkan server perantara. |
| Kejujuran status pengujian `PENDING` | Kasus 1–6 P12 pada Android/OpenWeather live serta Kasus 3, 6, 7 P11 tetap dicatat sebagai **`PENDING`** di [`LAPORAN_PENGUJIAN_P12.md`](./LAPORAN_PENGUJIAN_P12.md). |
