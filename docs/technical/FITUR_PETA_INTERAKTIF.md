# Dokumentasi Teknis — Fitur Peta Interaktif (OpenStreetMap)

> **Catatan Akademik:** Fitur peta interaktif ini merupakan pengembangan fitur tambahan pasca-P12 pada layar `DetailScreen`. Fitur ini **bukan** bagian dari kriteria awal Jobsheet P8–P12; seluruh laporan dan bukti pengujian P8–P12 dipertahankan utuh tanpa diubah.

---

## 1. Dependency yang Ditambahkan

| Package | Versi Terpasang | Peran |
|---|---|---|
| `flutter_map` | `^8.4.0` | Widget peta interaktif Flutter berbasis OpenStreetMap tanpa Google Maps SDK maupun API key |
| `latlong2` | `^0.10.1` | Tipe koordinat geografis `LatLng(lat, lon)` untuk pusat peta dan marker |

Kompatibel dengan Flutter `3.47.2` (Dart `3.13.2`) serta dependency eksisting (`http ^1.6.0`, `provider ^6.1.5+1`, `sqflite ^2.4.6`, `url_launcher ^6.3.3`). Tidak ada izin lokasi GPS (`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`) yang ditambahkan karena peta membaca koordinat langsung dari dataset lokal `KabKota`.

---

## 2. Sumber Tile, Kebijakan Penggunaan & Atribusi

- **Tile Server:** `https://tile.openstreetmap.org/{z}/{x}/{y}.png` (OpenStreetMap Standard Tile Layer).
- **User-Agent:** `JelajahRiau/1.0 (id.ac.jelajahriau.jelajah_riau)` melalui parameter `userAgentPackageName` dan header `NetworkTileProvider` sesuai [OpenStreetMap Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/).
- **Atribusi Wajib:** Badge `© OpenStreetMap contributors` selalu tampil di sudut kiri bawah kanvas peta dan dapat diketuk untuk membuka `https://www.openstreetmap.org/copyright` melalui `url_launcher`.
- **Cache & Pengujian:** `NetworkTileProvider` dikonfigurasi dengan `http.Client()` terkelola (ditutup pada `dispose()`) dan `DisabledMapCachingProvider()` sehingga memanfaatkan cache memori gambar bawaan Flutter tanpa spawning background isolate/path_provider saat widget test Dart VM berjalan.

---

## 3. Arsitektur Komponen

### A. `lib/widgets/lokasi_peta_card.dart` (`LokasiPetaCard`)
Widget stateful mandiri yang menerima:
- `KabKota kabKota` — sumber tunggal koordinat (`kabKota.lat`, `kabKota.lon`) dan nama (`kabKota.namaLengkap`). Tidak ada model koordinat duplikat maupun koordinat hardcode.
- `VoidCallback onOpenGoogleMaps` — memanggil `DetailScreen._luncurkanEksternal` menuju `https://www.google.com/maps/search/?api=1&query=<lat>,<lon>` (format 4 desimal) melalui `url_launcher` (`LaunchMode.externalApplication`).
- `VoidCallback? onOpenOsmAttribution` — membuka halaman lisensi OpenStreetMap.
- `TileProvider? tileProvider` & `MapController? mapController` — parameter injeksi opsional agar pengujian widget dapat memverifikasi kamera, zoom, loading, dan error secara deterministik offline tanpa bergantung pada jaringan/server live.

### B. Fungsionalitas Utama
1. **Marker & Kamera Dinamis:** `FlutterMap` memusatkan kamera pada `LatLng(kabKota.lat, kabKota.lon)` (zoom awal `11.0`, rentang `4.0`–`18.0`) dengan pin marker khas Concept B (Marun Melayu `#8B2028` + titik tengah Emas Songket `#D6A84B`).
2. **Interaksi:** Mendukung gesture *pan* dan *pinch-zoom* (`InteractiveFlag.all & ~InteractiveFlag.rotate`), tombol **Perbesar (`+`)**, **Perkecil (`-`)**, **Pusatkan ulang**, serta tombol **Buka di Google Maps**.
3. **Informasi Lokasi:** Menampilkan `Lokasi <namaLengkap>`, lencana `Lat <4 desimal>`, dan `Lon <4 desimal>`.
4. **Loading & Error Handling:**
   - Menampilkan badge `Memuat peta...` (`Key('peta_loading_indicator')`) selama tile awal dimuat.
   - Menangkap kegagalan tile via `errorTileCallback` tanpa crash, menampilkan overlay `Peta gagal dimuat` (`Key('peta_error_banner')`) dengan tombol **Muat ulang peta** (`Key('peta_retry_btn')`).
5. **Pergantian Halaman Detail:** `didUpdateWidget` mendeteksi perubahan `kabKota.id`/`lat`/`lon`, mengatur ulang status muat, serta memindahkan kamera dan marker ke koordinat wilayah baru sehingga marker lama tidak pernah tertinggal.

### C. Integrasi pada `lib/screens/detail_screen.dart`
Urutan vertikal `DetailScreen` (tetap menjaga kontrak tata letak P8–P12):
1. Bingkai foto *Jendela Istana* + atribusi 2 baris
2. Identitas koridor, judul wilayah, serta stempel `Ibu Kota` dan `Koordinat`
3. Pita `CuacaCard` (OpenWeather P12)
4. **`LokasiPetaCard` (Peta Interaktif OpenStreetMap + Google Maps)**
5. Lembar Monograf `Tentang Wilayah`
6. Rujukan kontak contoh latihan + tombol `Baca di Wikipedia` & `Telepon`

---

## 4. Strategi Pengujian & Validasi

- **Unit/Widget Test Offline (`test/peta_lokasi_test.dart`):** Menggunakan `_FakeMapTileProvider` berbasis `createTestImage` + `OneFrameImageStreamCompleter` sehingga seluruh 5 suite (`PM-01`–`PM-07`) berjalan deterministik dalam ~1 detik tanpa jaringan.
- **Regresi Penuh:** Seluruh **102/102** test (97 test eksisting P8–P12/Concept B/Login/Splash + 5 suite peta baru), `flutter analyze` (0 isu), dan `dart fix --dry-run` (*Nothing to fix!*) lulus.
- **Validasi Emulator Android (`jelajah_riau_pixel`, API 36):** Teruji langsung untuk Detail Siak, Zoom & Pan, peluncuran Google Maps (`1.0100,102.7100`), Detail Bengkalis, Detail Kepulauan Meranti, serta pemeriksaan `adb logcat` tanpa fatal exception. Bukti screenshot lokal tersimpan di `demo-output/map-feature/` (diabaikan oleh `.gitignore`).
