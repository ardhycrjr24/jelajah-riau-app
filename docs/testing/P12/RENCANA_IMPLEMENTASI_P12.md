# Rencana Implementasi — Pertemuan 12 (P12): REST API + Review & Penilaian

- **Proyek:** Jelajah Riau (Tahap 5 dari 5 — REST API Cuaca OpenWeather, Keamanan API Key, & Penilaian Akhir)
- **Basis Checkpoint Git:** Branch `main`, commit P8 `c844c3d` → P9 `c2872e9` → P10 `52e96d9` → P11 `680497f`
- **SDK:** Flutter `3.47.2` (stable) · Dart `3.13.2` · Material 3 (`ColorScheme.fromSeed(seedColor: Colors.teal)`)
- **Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), `Jobsheet P12 REST API dan Penilaian.docx`, `P12 REST API dan Penilaian.pptx`, [`LAPORAN_PENGUJIAN_P11.md`](../P11/LAPORAN_PENGUJIAN_P11.md), [`UI_UX_SPECIFICATION.md`](../../design/UI_UX_SPECIFICATION.md)

---

## 1. Hasil Audit Pra-Implementasi (Pasca Checkpoint P11 `680497f`)

- **Git:** Branch `main`, `HEAD` `680497f`, working tree bersih, 60/60 pengujian otomatis P8–P11 lulus; 3 pengujian manual native P11 (**Kasus 3, 6, 7**) tetap berstatus **`PENDING`**.
- **Model & Dataset Dosen (`lib/models/kab_kota.dart` & `lib/data/kab_kota_data.dart`):** Sudah menyediakan koordinat `lat`/`lon` sejak P8 (Pekanbaru: `0.5071, 101.4478`; Kepulauan Meranti: `1.0100, 102.7100`) — tidak perlu diubah.
- **`DetailScreen` (`lib/screens/detail_screen.dart`):** Posisi Card info (Ibu Kota & Koordinat) berada tepat di atas Card Deskripsi (`Tentang Wilayah`). `CuacaCard` disisipkan tepat di bawah Card info.
- **`AndroidManifest.xml`:** Manifest utama belum memiliki `<uses-permission android:name="android.permission.INTERNET" />` (hanya ada di `debug/` dan `profile/`), sehingga wajib ditambahkan agar build release dapat mengakses internet, tetap tanpa `CALL_PHONE`.
- **Environment & `.gitignore`:** `.gitignore` belum mencantumkan `env.json`, dan belum ada `env.example.json`.
- **Verifikasi `http` di `pub.dev` (2026-12-09):** Versi `1.6.0` (update `2025-11-10`, SDK `^3.4.0`), publisher resmi `dart.dev`, skor `160/160`, `8,483` likes, mendukung Android & seluruh platform Flutter.

---

## 2. Arsitektur & Ketentuan Implementasi P12

1. **Instalasi Package:** Hanya `flutter pub add http` (tanpa package tambahan lain dan tanpa menulis versi manual).
2. **Keamanan API Key:**
   - Tambahkan `env.json` ke `.gitignore`; sediakan `env.example.json` berisi nilai placeholder palsu.
   - Jangan membuat `env.json` palsu di repositori dan jangan menuliskan API key nyata di kode, dokumen, screenshot, maupun Git.
   - Baca API key melalui `const String.fromEnvironment('OWM_API_KEY')` dan jalankan aplikasi dengan `flutter run --dart-define-from-file=env.json`.
   - Pesan error **tidak boleh** menyertakan URL mentah maupun API key.
3. **Model (`lib/models/cuaca.dart`):** `Cuaca` (`suhu`, `deskripsi`, `ikon`, `kelembapan`, `kecepatanAngin`, `iconUrl`) dengan `factory Cuaca.fromJson` memakai konversi aman `num` dan validasi struktur (`FormatException`).
4. **Service (`lib/services/cuaca_service.dart`):** `CuacaService` + `ambilCuaca(double lat, double lon)` ke `https://api.openweathermap.org/data/2.5/weather` (`units=metric`, `lang=id`, timeout `10 detik`), menangani key kosong (`"API key belum diatur"`), HTTP `401` (`"API key salah atau belum aktif"`), status non-200 lain, `TimeoutException`, `SocketException`, `ClientException`, dan `FormatException`, serta membedakan kepemilikan `http.Client` (hanya menutup client yang dibuat internal, tidak menutup `MockClient` injeksi).
5. **Widget (`lib/widgets/cuaca_card.dart`):** `StatefulWidget` menerima `lat`, `lon`, dan opsional `CuacaService?`; menyimpan `Future<Cuaca>` di `initState()`, memuat ulang di `didUpdateWidget` hanya jika koordinat/service berubah, mengganti `Future` via `setState` saat `Coba lagi`, menampilkan 3 keadaan `FutureBuilder` (loading, error + `Coba lagi`, sukses dengan `Image.network` + `errorBuilder` fallback).
6. **Integrasi (`lib/screens/detail_screen.dart`):** Menyisipkan `CuacaCard` tepat di bawah Card info tanpa memicu refetch ketika `FavoritProvider` berubah akibat tap ikon hati, serta mempertahankan seluruh fitur P8–P11.
7. **Kompatibilitas Test Lama (`test/p11_favorit_native_test.dart`):** Memperjelas selektor `P11-W08` baris `687` agar secara spesifik memeriksa `CircularProgressIndicator` di dalam `detail_favorit_btn` tanpa melemahkan assertion.
