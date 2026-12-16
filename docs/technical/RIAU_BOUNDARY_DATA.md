# Dokumentasi Data Batas Geografis Provinsi Riau

Dokumen ini mencatat sumber, versi, lisensi, metode verifikasi, dan keterbatasan aset geometri lokal yang digunakan untuk validasi geografis endpoint `GET /api/weather` pada backend Jelajah Riau.

---

## 1. Sumber & Provenance Data

| Atribut | Nilai |
|---|---|
| **Instansi Sumber Resmi** | **Badan Informasi Geospasial (BIG)** — Republik Indonesia |
| **Layanan Resmi** | BIG Geoservices RBI — `BATASWILAYAH/BATAS_WILAYAH/MapServer/12` (*Area Batas Wilayah Administrasi Provinsi*) |
| **Endpoint Sumber** | `https://geoservices.big.go.id/rbi/rest/services/BATASWILAYAH/BATAS_WILAYAH/MapServer/12` |
| **Versi Metadata BIG** | `TASWIL5000020230907KABKOTA` (7 September 2023) & `TASWIL5000020240905KABKOTA` (5 September 2024) |
| **Kode Wilayah Provinsi** | `kdppum = "14"` (`wadmpr = "Riau"`) |
| **Skala & Sistem Koordinat** | Skala `1:50.000`, `EPSG:4326` (WGS 84), urutan koordinat GeoJSON RFC 7946 `[longitude, latitude]` |
| **Format & Lokasi Lokal** | GeoJSON `FeatureCollection` di [`backend/src/data/riau-boundary.geojson.json`](../../backend/src/data/riau-boundary.geojson.json) (~88 KB, dibundle langsung ke Worker — tidak pernah memanggil API BIG saat runtime) |
| **Cakupan Geometri** | **12 fitur** kabupaten/kota Provinsi Riau terdiri dari **83 poligon** daratan utama dan pulau-pulau (termasuk Pulau Bengkalis, Pulau Rupat, Kepulauan Meranti, serta pulau pesisir Indragiri Hilir, Pelalawan, dan Rokan Hilir) |
| **Tanggal Pengambilan** | 14 Desember 2026 |
| **Parameter Ekspor BIG** | `where=UPPER(wadmpr)='RIAU'`, `outSR=4326`, `maxAllowableOffset=0.002` (~222 m), `geometryPrecision=5`, `f=geojson` |
| **Lisensi & Atribusi** | Informasi Geospasial Dasar Pemerintah RI yang disediakan terbuka oleh Badan Informasi Geospasial (PP No. 45 Tahun 2021 & PerBIG No. 18 Tahun 2021). Kewajiban atribusi: **Badan Informasi Geospasial (BIG)**. |

---

## 2. Verifikasi Cakupan 12 Wilayah & Pulau

Seluruh 12 kabupaten/kota di Provinsi Riau hadir sebagai fitur terpisah dalam aset lokal:
1. `Kota Pekanbaru` (`Polygon`, 1 poligon)
2. `Kota Dumai` (`Polygon`, 1 poligon)
3. `Bengkalis` (`MultiPolygon`, 20 poligon — mencakup Pulau Bengkalis, Pulau Rupat, dan daratan Bengkalis)
4. `Siak` (`Polygon`, 1 poligon)
5. `Kampar` (`Polygon`, 1 poligon)
6. `Pelalawan` (`MultiPolygon`, 11 poligon)
7. `Rokan Hilir` (`MultiPolygon`, 22 poligon)
8. `Rokan Hulu` (`Polygon`, 1 poligon)
9. `Kuantan Singingi` (`Polygon`, 1 poligon)
10. `Indragiri Hulu` (`Polygon`, 1 poligon)
11. `Indragiri Hilir` (`MultiPolygon`, 13 poligon)
12. `Kepulauan Meranti` (`MultiPolygon`, 11 poligon — mencakup Pulau Tebing Tinggi/Selatpanjang, Pulau Rangsang, Pulau Padang, Pulau Merbau, dll.)

---

## 3. Keterbatasan Akurasi Data Batas Geografis

1. **Generalisasi Garis Pantai (`~222 m`):** Agar ukuran bundle Cloudflare Worker tetap ringan (< 100 KB sebelum kompresi), geometri diekspor dari BIG dengan `maxAllowableOffset=0.002°` (±222 m). Pulau sangat kecil (< 200 m) atau lekukan garis pantai mikro dapat tergeneralisasi.
2. **Batas Daratan vs Perairan Selat Internal (Kasus Bengkalis & Meranti):** Poligon BIG `TASWIL50000` merepresentasikan batas daratan administrasi. Koordinat `Kabupaten Bengkalis` pada dataset akademik `lib/data/kab_kota_data.dart` (`1.4700, 102.1000`, dibulatkan 2 desimal) berada ~239–252 meter di selatan garis pantai Pulau Bengkalis (di perairan Selat Bengkalis yang masih berada dalam wilayah Provinsi Riau), sedangkan pusat kota Bengkalis (`1.4748, 102.1043`) berada tepat di dalam poligon daratan. Oleh karena itu, validator `/api/weather` memadukan:
   - **Point-in-Polygon eksak (toleransi `0°`)** pada seluruh 83 poligon — khususnya **seluruh batas darat antar-provinsi** (`Rokan Hilir`, `Rokan Hulu`, `Kampar`, `Kuantan Singingi`, `Indragiri Hulu`, `Indragiri Hilir`) sehingga titik beberapa ratus meter di Sumatera Barat, Sumatera Utara, atau Jambi tetap **ditolak mutlak**.
   - **Toleransi pesisir sempit `0.0035°` (±390 m)** yang **hanya diterapkan pada wilayah pesisir/kepulauan tanpa perbatasan darat antar-provinsi** (`Bengkalis`, `Kepulauan Meranti`, `Kota Dumai`) untuk mengakomodasi generalisasi garis pantai (~222 m) dan titik pesisir/pelabuhan (Bengkalis ~239 m, waterfront Selatpanjang ~305 m), sementara pulau terdekat Kepulauan Riau (Pulau Kundur ~14 km, Tanjung Balai Karimun ~25,5 km) tetap tertolak dengan margin > 35×.
3. **Bukan Rujukan Hukum Batas Wilayah:** Aset ini digunakan khusus untuk validasi geografis proxy cuaca `/api/weather`, bukan untuk penetapan hukum batas tanah atau navigasi maritim.
