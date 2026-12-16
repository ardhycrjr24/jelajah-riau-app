# Audit & Validasi Dataset Kecamatan Provinsi Riau (Fase A)

Dokumen ini merupakan laporan resmi **Fase A — Audit dan Validasi Dataset** untuk fitur **Kecamatan Explorer** pada aplikasi **Jelajah Riau**, disusun sebelum tahap implementasi UI dan peta (Fase B).

---

## 1. Audit Struktur Data Kabupaten/Kota Eksisting

Audit terhadap [`lib/models/kab_kota.dart`](../../lib/models/kab_kota.dart) dan [`lib/data/kab_kota_data.dart`](../../lib/data/kab_kota_data.dart):

- Model `KabKota` saat ini memiliki field: `id` (`1..12`), `nama`, `jenis` (`Kabupaten`/`Kota`), `ibukota`, `deskripsi`, `lat`, `lon`.
- **Tidak menyimpan kode wilayah Kemendagri (`14.01`–`14.72`)** secara langsung; oleh karena itu dataset kecamatan akan menyimpan relasi ganda yang aman tanpa mengubah model akademik `KabKota`:
  - `kabKotaId` (`int`, referensi langsung ke `KabKota.id` `1..12`)
  - `kodeKabKota` (`String`, kode resmi Kemendagri `14.01`–`14.72`)
  - `namaKabKota` (`String`, nama lengkap induk, mis. `Kota Pekanbaru`, `Kabupaten Bengkalis`)

| `KabKota.id` | Nama di Aplikasi | Kode Kemendagri (`KDPKAB`) | Jumlah Kecamatan (BIG 2026) |
| :---: | :--- | :---: | :---: |
| 1 | Kota Pekanbaru | `14.71` | 15 |
| 2 | Kota Dumai | `14.72` | 7 |
| 3 | Kabupaten Bengkalis | `14.03` | 11 |
| 4 | Kabupaten Siak | `14.08` | 14 |
| 5 | Kabupaten Kampar | `14.01` | 21 |
| 6 | Kabupaten Pelalawan | `14.05` | 12 |
| 7 | Kabupaten Rokan Hilir | `14.07` | 18 |
| 8 | Kabupaten Rokan Hulu | `14.06` | 16 |
| 9 | Kabupaten Kuantan Singingi | `14.09` | 15 |
| 10 | Kabupaten Indragiri Hulu | `14.02` | 14 |
| 11 | Kabupaten Indragiri Hilir | `14.04` | 20 |
| 12 | Kabupaten Kepulauan Meranti | `14.10` | 9 |
| **Total** | **12 Kabupaten / Kota** | **Provinsi `14`** | **172 Kecamatan** |

---

## 2. Sumber Data Resmi & Tanggal Pengambilan

Pengambilan dan audit dilakukan pada **14 Desember 2026** dari layanan geospasial resmi Pemerintah Republik Indonesia:

### Sumber 1 — Daftar, Kode Kemendagri, & Poligon Administrasi Kecamatan (Primer)
- **Instansi:** **Badan Informasi Geospasial (BIG)** — selaras dengan Kode Wilayah Kemendagri.
- **Layanan Resmi:** BIG Geoservices RBI — `BATASWILAYAH/BATAS_KECAMATAN_AR/MapServer/0` (*Area Batas Wilayah Administrasi Kecamatan*).
- **Endpoint:** `https://geoservices.big.go.id/rbi/rest/services/BATASWILAYAH/BATAS_KECAMATAN_AR/MapServer/0`
- **Versi / Metadata BIG:** `TASWIL1000020260612KECAMATAN_AR` (skala `1:10.000`, edisi 12 Juni 2026, `EPSG:4326`).
- **Cakupan:** **172 kecamatan** pada **12 kabupaten/kota** di Provinsi Riau (`KDPPUM = '14'`), sudah mencakup pemekaran terbaru (Kota Pekanbaru 15 kecamatan, Kabupaten Bengkalis 11 kecamatan).
- **Lisensi & Atribusi:** Informasi Geospasial Dasar Pemerintah RI (PP No. 45 Tahun 2021 & PerBIG No. 18 Tahun 2021). Atribusi wajib: **Badan Informasi Geospasial (BIG)**.

### Sumber 2 — Titik Koordinat Kantor Camat (Resmi BIG RBI 1:25.000)
- **Instansi:** **Badan Informasi Geospasial (BIG)**.
- **Layanan Resmi:** BIG Geoservices RBI — `BANGUNANDANFASUM/RBI_2018_25K_RIAU_JAMBI_BANGUNANFASUM/MapServer/1` (`BANGUNANFASUMPT`), filter ketat `FCODE = 'GD002024'` (*Kantor Camat*).
- **Endpoint:** `https://geoservices.big.go.id/rbi/rest/services/BANGUNANDANFASUM/RBI_2018_25K_RIAU_JAMBI_BANGUNANFASUM/MapServer/1`
- **Versi / Tanggal Pembaruan BIG:** `UPDATED = 20181231` (RBI Skala 1:25.000 edisi 2018).
- **Cakupan di Provinsi Riau:** 362 titik `GD002024` (gabungan Riau & Jambi), di mana titik-titik wilayah Riau telah di-*spatial join* (Point-in-Polygon) terhadap 172 poligon BIG `1:10.000`.

### Sumber 3 — Pemeriksaan Sumber Tambahan
- **BIG Gazetir RI 2023 (`TOPONIMI/Gasetir_RI_2023_Penetapan_1` & `Penetapan_2`):** Diperiksa via kueri spasial wilayah Riau → **0 titik** kantor kecamatan ditemukan.
- **API Publik `sig.bps.go.id` (`rest-bridging` / `rest-drop-down`):** Mengembalikan HTTP 404 pada saat audit (14 Desember 2026). Selain itu, kolom `KDCBPS` (kode BPS) pada layer BIG `BATAS_KECAMATAN_AR` bernilai `null`; kode wilayah resmi yang lengkap `172/172` adalah **Kode Kemendagri (`KDCPUM`)**.

---

## 3. Hasil Validasi Integritas & Spasial

| Aspek Validasi | Hasil | Status |
| :--- | :--- | :---: |
| Total kecamatan terkumpul | **172** kecamatan pada **12** kabupaten/kota | **PASS** |
| Keunikan kode wilayah (`KDCPUM` Kemendagri) | **172 / 172** unik, **0** kosong, **0** duplikat | **PASS** |
| Keunikan pasangan `(kodeKabKota, nama)` | **172 / 172** unik, **0** duplikat | **PASS** |
| Relasi ke 12 `KabKota` aplikasi | **172 / 172** terpetakan (`0` unmapped) | **PASS** |
| Rentang koordinat wilayah Riau | Lat `-0.92050 .. 2.21244`, Lon `100.18629 .. 103.65176` | **PASS** |
| Validasi Point-in-Polygon terhadap poligon BIG `1:10.000` sendiri | **172 / 172** (termasuk 2 poligon cekung via *pole-of-inaccessibility*) | **PASS** |
| Validasi Point-in-Polygon terhadap batas Provinsi Riau BIG `1:50.000` (`riau-boundary.geojson.json`) | **172 / 172** di dalam Provinsi Riau | **PASS** |
| Kelengkapan kolom kode BPS (`KDCBPS`) di BIG | **0 / 172** (`null` di layanan BIG; menggunakan `KDCPUM` Kemendagri) | **CATATAN** |
| Kelengkapan koordinat **Kantor Camat** resmi pada BIG RBI 2018 | **163 / 172** terverifikasi langsung (lihat Bagian 4) | **TEMUAN KRITIS** |

---

## 4. Temuan Kritis Kelengkapan & Akurasi Koordinat (Wajib Dilaporkan Sebelum Fase B)

Sesuai aturan kejujuran data (*"Jangan menganggap centroid administratif sebagai koordinat kantor kecamatan ... Jika koordinat tidak tersedia atau belum dapat diverifikasi, tandai dengan jelas dan jangan tampilkan marker palsu"*), ditemukan tiga kategori status koordinat yang harus dibedakan secara tegas:

### A. Terverifikasi Titik Kantor Camat Resmi BIG RBI 1:25.000 (`163` kecamatan)
- `140` kecamatan memiliki tepat 1 titik `GD002024` di dalam poligon BIG `1:10.000` dan cocok secara nama (termasuk 5 variasi ejaan resmi BIG: `XIII Koto Kampar` → `Tigabelaskotokampar`, `Tapung Hulu` → `Senamanenek`, `Batang Gansal` → `Batanggangsal`, `Bandar Laksamana` → `Bandarlaksmana`, `Rokan Iv Koto` → `Rokan Empat Koto`).
- `23` kecamatan memiliki >1 titik `GD002024` di dalam poligonnya (umumnya gedung lama vs baru seperti `Kantor Camat Dumai Selatan (Baru)` vs `Kantor Camat Dumai Selatan`, atau duplikat jarak ~15 m), yang dapat dipilih secara deterministik ke titik bernama resmi kecamatan / edisi `(Baru)` dengan catatan audit.

### B. Titik BIG RBI 2018 Pra-Pemekaran Kota Pekanbaru 2020 (`3` kecamatan — perlu verifikasi penamaan)
Karena BIG RBI `20181231` disusun sebelum Perda Kota Pekanbaru No. 2 Tahun 2020 (pemekaran 12 → 15 kecamatan):
1. `14.71.06` **Rumbai Barat** — titik RBI 2018 di dalam poligonnya bernama `Kantor Camat Rumbai` (`0.610117, 101.400441`).
2. `14.71.08` **Binawidya** — titik RBI 2018 di dalam poligonnya bernama `Kantor Camat Tampan` (`0.465184, 101.387362`).
3. `14.71.12` **Rumbai** — titik RBI 2018 di dalam poligonnya bernama `Kantor Camat Rumbaipesisir` (`0.560349, 101.441090`).

### C. Tidak Memiliki Titik Kantor Camat Resmi pada BIG RBI 2018 (`6` kecamatan)
Keenam kecamatan berikut **tidak memiliki titik `GD002024` terverifikasi di dalam poligon kecamatannya** pada BIG RBI 2018:
1. `14.03.15` **Talang Muandau** (Kabupaten Bengkalis — pemekaran 2017)
2. `14.03.16` **Bathin Solapan** (Kabupaten Bengkalis — pemekaran 2017)
3. `14.04.19` **Kempas** (Kabupaten Indragiri Hilir — anomali spasial: titik `Kantor Camat Kempas` pada BIG RBI 2018 jatuh di poligon tetangga `Keritang`, bukan di dalam poligon `Kempas`)
4. `14.71.13` **Tuahmadani** (Kota Pekanbaru — pemekaran Perda 2020)
5. `14.71.14` **Kulim** (Kota Pekanbaru — pemekaran Perda 2020)
6. `14.71.15` **Rumbai Timur** (Kota Pekanbaru — pemekaran Perda 2020; titik `Rumbaipesisir` di dekat perbatasan merupakan kantor lama pra-pemekaran)

### D. Ketersediaan Titik Representatif Poligon Administratif BIG 1:10.000 (`172 / 172` kecamatan)
- Untuk seluruh **172 / 172 kecamatan** (termasuk 6 kecamatan pada Bagian C), tersedia **poligon administratif resmi BIG `1:10.000` (`TASWIL1000020260612KECAMATAN_AR`)** yang darinya telah dihitung **Titik Representatif Interior Poligon Administratif BIG** (`170` centroid interior + `2` *pole-of-inaccessibility* untuk `XIII Koto Kampar` dan `Kuala Indragiri`).
- Seluruh 172 titik tersebut **100% lolos validasi Point-in-Polygon** terhadap batas kecamatannya sendiri maupun batas Provinsi Riau, **tetapi secara jujur merupakan titik representatif wilayah poligon administratif BIG, BUKAN koordinat gedung Kantor Camat**.

### E. Catatan Ejaan Resmi Sumber BIG/Kemendagri
Beberapa nama kecamatan pada geodatabase BIG/Kemendagri memiliki penulisan khas yang dipertahankan apa adanya agar konsisten dengan sumber resmi: `Limapuluh`, `Tuahmadani`, `Pulaumerbau`, `Bagansinembah`, `Gunungtoar`, `Rokan Iv Koto`, `Pendalian Iv Koto`.

---

## 5. Opsi Kebijakan Koordinat untuk Fase B (Menunggu Persetujuan Pengguna)

Sebelum melanjutkan ke **Fase B (Implementasi UI, Peta, Clustering, & Pengujian)**, mohon tentukan kebijakan penanganan untuk **6 kecamatan tanpa titik Kantor Camat di BIG RBI 2018** (dan 3 kecamatan Pekanbaru pra-pemekaran 2020):

- **Opsi 1 (Direkomendasikan — Transparan & Lengkap 172 Marker Berlabel Jujur):**
  - Gunakan **163 koordinat Kantor Camat resmi BIG RBI 1:25.000** berstatus `terverifikasiKantorCamat` (*"Koordinat Kantor Camat · BIG RBI 1:25.000 (2018)"*).
  - Untuk **3 kecamatan Pekanbaru pra-pemekaran** (`Rumbai Barat`, `Binawidya`, `Rumbai`) + **6 kecamatan tanpa titik kantor camat di RBI 2018** (`Talang Muandau`, `Bathin Solapan`, `Kempas`, `Tuahmadani`, `Kulim`, `Rumbai Timur`), gunakan **Titik Representatif Poligon Administratif BIG 1:10.000 (2026)** dengan status berbeda yang eksplisit: `titikWilayahPoligonBig` (*"Titik Wilayah Poligon Administratif BIG 1:10.000 — bukan koordinat kantor camat"*), dibedakan secara visual (warna/ikon marker & lencana status yang jelas di daftar dan info card peta) agar tidak pernah menyamar sebagai kantor camat.
- **Opsi 2 (Ketat Kantor Camat Saja — Tanpa Marker untuk 6 Kecamatan):**
  - Tampilkan marker **hanya** untuk kecamatan yang memiliki titik Kantor Camat resmi BIG RBI 1:25.000 (`163` kecamatan, atau `166` bila 3 kantor pra-2020 Pekanbaru ikut disertakan dengan catatan).
  - Untuk **6 kecamatan** tanpa titik Kantor Camat di RBI 2018 (`Talang Muandau`, `Bathin Solapan`, `Kempas`, `Tuahmadani`, `Kulim`, `Rumbai Timur`), simpan `lat = null`, `lon = null`, status `belumTerverifikasi`, tetap tampil di daftar kecamatan dengan lencana *"Koordinat kantor camat belum terverifikasi"*, dan **tidak menampilkan marker** di peta (klik item di daftar mengarahkan kamera ke wilayah kabupaten/kota induk dengan pemberitahuan jujur).
- **Opsi 3 (Seragam Poligon BIG 1:10.000 untuk Semua 172 Kecamatan):**
  - Gunakan titik representatif interior poligon BIG 1:10.000 (edisi Juni 2026) secara seragam untuk seluruh `172/172` kecamatan dengan label eksplisit *"Titik Representatif Poligon Administratif BIG 1:10.000 (2026) — bukan koordinat kantor camat"*.

---

## 6. Keputusan yang Disetujui untuk Fase B

1. **Kebijakan Koordinat:** Disetujui **Opsi 1** — menggunakan **163 koordinat Kantor Camat resmi BIG RBI 1:25.000** (`StatusVerifikasiKoordinat.terverifikasiKantorCamat`) dan **9 Titik Representatif Interior Poligon Administratif BIG 1:10.000** (`StatusVerifikasiKoordinat.titikWilayahPoligonBig`: `Talang Muandau`, `Bathin Solapan`, `Kempas`, `Rumbai Barat`, `Binawidya`, `Rumbai`, `Tuahmadani`, `Kulim`, `Rumbai Timur`), dibedakan secara visual melalui warna/bentuk/ikon marker dan keterangan eksplisit *"bukan koordinat gedung kantor camat"*. Mekanisme defensif `StatusVerifikasiKoordinat.belumTerverifikasi` (`lat/lon == null`) tetap disertakan agar tidak pernah merender marker palsu.
2. **Akses Navigasi:** Disetujui peluncuran `KecamatanExplorerScreen` melalui tombol/kartu kontekstual pada **Homepage** (termasuk pill aksi cepat di Hero Desktop dan banner editorial) serta halaman **Detail Kabupaten/Kota** (otomatis terprafilter ke kabupaten/kota yang sedang dibuka), tanpa mengubah struktur 3 tab utama (`Jelajah`, `Favorit`, `Profil`).
