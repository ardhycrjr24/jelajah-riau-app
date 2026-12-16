# Naskah Video Demo — Jelajah Riau (Android & Flutter Web V4 Concept B)

**Durasi Target:** 2 menit 45 detik – 3 menit
**Format:** Screen recording Android Emulator (`Pixel / API 36`) + Browser Desktop (`1440×900` & responsive resize `768 px` / `390 px`)
**Identitas Visual:** Hybrid Melayu-Modern · Concept B (*Modern Cultural Atlas*)

---

## Adegan 1 — Pembukaan & Identitas Melayu-Modern (0:00 – 0:25)
- **Visual (Android):** Cold start aplikasi → Native Launch Screen Hijau Tua `#174C3C` dengan crest Lancang Kuning → mendarat mulus di layar **Login Concept B**.
- **Narasi:** *"Selamat datang di Jelajah Riau — aplikasi atlas budaya digital untuk 12 kabupaten dan kota di Provinsi Riau, dibangun dengan Flutter untuk Android dan Web dalam balutan desain Hybrid Melayu-Modern."*
- **Sorotan UI:** Tunjukkan tombol putih **Lanjutkan dengan Google** dengan logo resmi Google empat warna, lalu ketuk **Daftar** sebentar untuk memperlihatkan form validasi.

## Adegan 2 — Eksplorasi 12 Wilayah & Pencarian Instan (0:25 – 0:55)
- **Visual (Android):** Login masuk ke **HomeScreen** (`Jelajah`, `Favorit`, `Profil`).
  - Tunjukkan Kanopi Hijau Tua, frieze *Pucuk Rebung* emas, Hero *Lengkung Serambi* Istana Siak, Sorotan Budaya Pacu Jalur, dan 3 koridor geografis.
  - Ketik `"siak"` pada kolom pencarian → daftar tersaring instan secara *case-insensitive*.
  - Ketuk **Kabupaten Siak** menuju **DetailScreen**.
- **Narasi:** *"Pengguna dapat menjelajahi seluruh 12 wilayah Riau yang dikelompokkan dalam tiga koridor geografis, atau mencari destinasi secara instan."*

## Adegan 3 — Lembar Detail: Foto Autentik, Cuaca Aktual & Peta OpenStreetMap (0:55 – 1:40)
- **Visual (Android):** Pada halaman Detail Kabupaten Siak:
  - Perlihatkan bingkai lengkung *Jendela Istana* dengan atribusi 2 baris Wikimedia Commons.
  - Tunjukkan **CuacaCard** real-time (OpenWeather) dengan suhu, kelembapan, dan kecepatan angin aktual.
  - Gulir ke **Peta Lokasi Interaktif OpenStreetMap** (`flutter_map`): lakukan zoom in (`+`), zoom out (`-`), pan, dan recenter. Tunjukkan atribusi `© OpenStreetMap contributors` dan HTTP tile caching yang patuh pada kebijakan OSM.
  - Ketuk ikon **Favorit** (hati berubah menjadi Marun terpilih) → kembali ke tab **Favorit** untuk memperlihatkan penyimpanan lokal SQLite yang tetap bertahan.
  - Tunjukkan tombol **Buka di Google Maps** dan **Baca di Wikipedia**.
- **Narasi:** *"Setiap lembar wilayah menyajikan fotografi dokumentasi asli, cuaca aktual, peta interaktif OpenStreetMap dengan HTTP caching lokal, serta penyimpanan favorit offline-first berbasis SQLite."*

## Adegan 4 — Adaptasi Flutter Web Responsif (`jelajahriau.web.id`) (1:40 – 2:25)
- **Visual (Browser Desktop `1440 px` → `768 px` → `390 px`):**
  - Buka layar Login Desktop (split editorial Hijau Tua + Ivory + tombol Google resmi 4 warna).
  - Masuk ke Homepage Desktop (`Top Editorial Canopy Bar` dengan container `1200 px`), klik Detail Kabupaten Siak (layout **2 kolom editorial** dengan Peta OSM & Monograf berdampingan).
  - Perkecil jendela ke **Tablet `768 px`** → navigasi otomatis beralih ke `NavigationRail` kiri.
  - Perkecil ke **Mobile Web `390 px`** → navigasi beralih ke `NavigationBar` bawah yang konsisten dengan Android.
- **Narasi:** *"Dari satu basis kode Flutter, Jelajah Riau beradaptasi mulus ke Desktop 1440 piksel, Tablet dengan NavigationRail, hingga Mobile Web — dengan arsitektur backend Cloudflare Workers, D1, dan Better Auth untuk sinkronisasi profil dan favorit lintas perangkat."*

## Adegan 5 — Profil, Edit Nama & Penutup (2:25 – 2:50)
- **Visual (Android / Web):**
  - Buka tab **Profil**, ubah nama tampilan → simpan → tampilkan branded toast `"Nama berhasil diperbarui"`.
  - Tampilkan dialog konfirmasi **Keluar** (menegaskan data favorit tetap tersimpan).
  - Akhiri pada layar Jelajah dengan kredit `@ardhycrjr24 · Anak Terubuk Dev`.
- **Narasi:** *"Jelajah Riau — merawat cerita 12 kabupaten dan kota Bumi Lancang Kuning dalam satu pengalaman lintas platform yang cepat, jujur, dan berkarakter."*
