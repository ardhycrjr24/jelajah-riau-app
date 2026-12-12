# Jelajah Riau V2.1 — Dokumentasi Desain Milestone 4 (Jelajah & Destination Exploration)

**Arah Kreatif:** Premium Tourism Editorial — Melayu Lancang Kuning (kelanjutan langsung Milestone 1–3)
**Master Final M4 (Disetujui):** `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft` (Halaman: `06 Jelajah & Destination Exploration — Milestone 4`; `SHA-256: d2369d16365067019db1ed92bef26a958ff2ab4019d1e548872c8734449a9e7b`)
**Riwayat Revisi yang Dipertahankan Utuh:** `jelajah-riau.figcraft` (baseline M1–M4), `jelajah-riau-branding-rev.figcraft` (revisi branding M3), `jelajah-riau-m4-branding-rev.figcraft` (`rev1`), `jelajah-riau-m4-branding-rev2.figcraft` (`rev2`), `jelajah-riau-m4-branding-rev3.figcraft` (`rev3`)
**Viewport Acuan Android:** `393 × 852 dp` (ekspor PNG 2× tepat `786 × 1704 px`, margin horizontal `18 dp`, lebar konten `357 dp`)
**Direktori Ekspor PNG Final (2×):** `design/v2.1/exports/milestone-4/` (layar `01`, `02`, `04–09`) dan `design/v2.1/exports/milestone-4-rev4/03-jelajah-browse-end-list.png` (ekspor final layar `03`; `SHA-256: ac6423b54cd6b9730202ee0a3d1aadee09aa7679c45e6d0bd5e0b85902cc2c8b`)
**Status Review:** `Approved — Visual Review Passed (M4 rev4)` *(dokumen desain & spesifikasi final; implementasi kode Flutter V2.1 belum dimulai)*

---

## 1. Tujuan Milestone 4

Milestone 4 mematangkan pengalaman pengguna pada bagian **Jelajah & Eksplorasi Destinasi** — mulai dari *framing* tampilan utama pada viewport nyata Android `393 × 852 dp`, penelusuran gulir 12 kabupaten/kota, interaksi pencarian lengkap (*focused*, *multi-match*, *empty + recovery*), umpan balik ketuk kartu (*pressed/ripple*), hingga kesinambungan visual dari kartu wilayah menuju layar Detail Kabupaten/Kota — **tanpa membuat ulang layar Milestone 2** dan **tanpa menambah fitur di luar kontrak P8–P12**.

Perbedaan fokus M4 dibandingkan M2:
- **Milestone 2** memaparkan arsitektur utuh layar Home (`393 × 1856 dp` strip penuh) dan seluruh state Detail Kabupaten Siak (`393 × 960 dp` strip penuh, termasuk Weather Loading/Error dan Favorite Active).
- **Milestone 4** memvalidasi **pengalaman eksplorasi nyata pada bingkai viewport `393 × 852 dp`**, perilaku *sticky search header* saat menggulir 12 wilayah, kasus pencarian fokus dan multi-hasil (`"ro"` → 2 wilayah), umpan balik tekan Material 3 pada kartu wilayah, serta pembuktian kesinambungan visual pada destinasi kedua (**Kabupaten Rokan Hilir**) beserta *sticky collapsed AppBar* saat menggulir menuju tombol Wikipedia & Telepon.

---

## 2. Daftar Layar dan State Milestone 4 (9 Layar / State)

Seluruh 9 layar dirancang tepat pada viewport **`393 × 852 dp`** dan diekspor 2× menjadi **`786 × 1704 px`**. Layar `01`, `02`, dan `04–09` berada di `design/v2.1/exports/milestone-4/`, sedangkan ekspor final layar `03` (hasil `rev4` yang disetujui) berada di `design/v2.1/exports/milestone-4-rev4/03-jelajah-browse-end-list.png`:

| No | Layar / State | Berkas Ekspor Final (2× `786 × 1704 px`) | Peran dalam Alur Eksplorasi |
| --- | --- | --- | --- |
| 1 | Tab Jelajah — Tampilan Utama | `milestone-4/01-jelajah-main-viewport.png` | *Above-the-fold* nyata `393 × 852 dp`: Masthead `PROVINSI RIAU` / `Jelajah Riau` + pil `12 Wilayah`, Search Bar idle, Hero **Istana Siak Sri Indrapura**, 1× pemisah *Pucuk Rebung*, tajuk `Jelajahi Wilayah`, kartu lebar **Pekanbaru**, pasangan 2 kolom **Dumai & Bengkalis**, dan `NavigationBar` M3 3 tab (`Jelajah` aktif). |
| 2 | Penelusuran Daftar — Gulir Tengah | `milestone-4/02-jelajah-browse-mid-scroll.png` | State gulir tengah direktori dengan komponen **`Header / Jelajah Sticky Search`** menempel di atas; menampilkan **Kampar**, **Pelalawan**, kartu lebar **Rokan Hilir**, **Rokan Hulu & Kuantan Singingi**, serta kartu **Indragiri Hulu** yang memberi isyarat gulir lanjutan di atas `NavigationBar`. |
| 3 | Penelusuran Daftar — Akhir Direktori *(rev4 Final)* | `milestone-4-rev4/03-jelajah-browse-end-list.png` | State akhir daftar 12 wilayah: **Rokan Hulu & Kuantan Singingi**, kartu lebar **Indragiri Hulu**, **Indragiri Hilir & Kepulauan Meranti**, serta footer akhir tepat tiga baris tanpa divider dan tanpa *expand/collapse*: `12 Kabupaten & Kota di Riau` (`Lato Bold 11.5 sp`, `#4A5D56`), `Foto Dokumentasi · Wikimedia Commons` (`Lato Regular 10 sp`, `#4A5D56`), dan `© 2026 · @ardhycrjr24 · Anak Terubuk Dev` (`Lato Regular 9 sp`, `#626F67`, kontras `4.63:1` terhadap `#F5F0E5`). |
| 4 | Pencarian — Fokus & Siap Ketik | `milestone-4/04-jelajah-search-focused.png` | State sesaat setelah pengguna mengetuk bilah pencarian: bingkai fokus `#006A60` 2 dp, kursor aktif, strip panduan pencarian *case-insensitive* berdasarkan `nama` (tanpa filter tambahan), dan Hero melesak halus sehingga direktori wilayah langsung berada di atas lipatan. |
| 5 | Pencarian — Multi-Hasil (`"ro"`) | `milestone-4/05-jelajah-search-multi-results.png` | Melengkapi kasus tunggal `"kam"` (M2) dengan kueri multi-hasil `"ro"` → pil dinamis **`2 Wilayah`**, baris meta `"Menampilkan 2 hasil untuk \"ro\""` + tombol **`Reset`** (`48 dp`), menampilkan kartu **Rokan Hilir** dan **Rokan Hulu** lengkap dengan tombol hapus `×` (`48 × 48 dp` area sentuh). |
| 6 | Pencarian — Tidak Ditemukan (`"xyz"`) | `milestone-4/06-jelajah-search-empty.png` | State kosong sesuai kasus uji wajib P8 (`"xyz"`): pil netral **`0 Wilayah`**, medali pencarian tenang, `"Tidak ditemukan"`, saran kata kunci wilayah Riau, dan tombol **`Reset pencarian`** setinggi penuh **`48 dp`**. |
| 7 | Interaksi Kartu → Detail (`Pressed`) | `milestone-4/07-jelajah-card-tap-pressed.png` | Memperlihatkan umpan balik tekan Material 3 saat kartu **Rokan Hilir** diketuk pada hasil pencarian `"ro"` (komponen **`Card / Destination — Wide Pressed`**: latar tonal `#EFE9DC`, tepi `#006A60` 1,5 dp, riak tinta `#006A6014`, pil panah aktif `#D4E8E2`) kontras dengan kartu **Rokan Hulu** yang tenang di bawahnya. |
| 8 | Hubungan Visual → Detail (Atas Lipatan) | `milestone-4/08-detail-rokan-hilir-top.png` | Kesinambungan langsung dari kartu **Rokan Hilir** menuju `DetailScreen` pada viewport `393 × 852 dp`: foto asli **Prosesi Bakar Tongkang** melebar penuh (`393 × 272 dp`), tombol Back & Favorit dalam target sentuh `48 × 48 dp`, `Kabupaten Rokan Hilir`, Kartu Informasi (`Bagansiapiapi` & `2.1500, 100.8100`), `CuacaCard` (`DATA CONTOH DESAIN`), `Tentang Wilayah`, *Pucuk Rebung*, dan tombol `Baca di Wikipedia`. |
| 9 | Detail Rokan Hilir — Gulir & Aksi Native | `milestone-4/09-detail-rokan-hilir-scrolled.png` | State gulir bawah `DetailScreen` dengan komponen **`Header / Detail Sticky AppBar`** (`56 dp`, tombol Back & Favorit `48 × 48 dp`, judul `Rokan Hilir`): menampilkan utuh `Info Wilayah`, `CuacaCard`, `Tentang Wilayah`, 1× *Pucuk Rebung*, tombol filled **`Baca di Wikipedia · Kabupaten Rokan Hilir`** (`48 dp`), tombol outlined **`Telepon · 081234567890 (Dialer Contoh)`** (`48 dp`), serta catatan sumber foto CC BY-SA 4.0. |

---

## 3. Penjelasan Alur Pengguna (End-to-End Exploration Flow)

1. **Masuk ke Tab Jelajah (`01`):** Setelah berhasil login (P9 → `Navigator.pushReplacement` ke `HomeScreen`), tab aktif adalah **Jelajah** (`index = 0`). Pengguna langsung melihat identitas *Jelajah Riau*, indikator `12 Wilayah`, bilah pencarian, destinasi unggulan **Istana Siak Sri Indrapura**, serta awal direktori 12 kabupaten/kota.
2. **Menelusuri 12 Wilayah (`01 → 02 → 03`):** Saat pengguna menggulir ke bawah melewati Masthead dan Hero, bilah header ringkas dan kotak pencarian menempel (*sticky*) di puncak layar agar pencarian tetap satu ketukan jauhnya. Seluruh 12 wilayah tampil mengikuti urutan resmi `daftarKabKota` dengan ritme bergantian kartu lebar & 2-kolom hingga indikator penutup di akhir daftar.
3. **Mencari Kabupaten/Kota (`01/02 → 04 → 05` atau `06`):**
   - Mengetuk bilah pencarian memfokuskan input (`04`) dan menyembunyikan Hero secara bersih agar area hasil lebih lega.
   - Mengetik `"ro"` langsung menyaring `daftarKabKota` via `setState` secara *case-insensitive* pada field `nama` (`05`), memperbarui pil jumlah menjadi `2 Wilayah` dan menampilkan **Rokan Hilir** serta **Rokan Hulu**.
   - Mengetik `"xyz"` menampilkan *empty state* aman tanpa crash (`06`) dengan dua jalur pemulihan cepat: ikon `×` di dalam bilah pencarian atau tombol `"Reset pencarian"`.
4. **Membuka Detail & Kesinambungan Visual (`05 → 07 → 08 → 09 → Back ke 05`):**
   - Mengetuk kartu **Rokan Hilir** memicu umpan balik tekan Material 3 (`07`) lalu menavigasi via `Navigator.push(MaterialPageRoute(builder: (_) => DetailScreen(kabKota: item)))`.
   - Foto *Prosesi Bakar Tongkang* yang sama berpindah menjadi foto hero atas `DetailScreen` (`08`), diikuti hierarki informasi resmi (Ibu Kota, Koordinat, Cuaca Terkini OpenWeather tepat di bawah kartu info, Deskripsi Wilayah, Wikipedia, dan Telepon Dialer Contoh saat digulir pada `09`).
   - Menekan tombol **Back** (AppBar atau tombol sistem Android) mengembalikan pengguna ke layar `05` dengan kata kunci `"ro"` dan posisi daftar **tetap utuh** (sesuai kontrak P10 Test Case 3 & `IndexedStack`).

### 3.1. Perilaku Hero Search Recovery (Keputusan Review M4)

Untuk menjamin transisi yang konsisten antara eksplorasi direktori dan mode pencarian pada tab **Jelajah**, berlaku empat aturan baku berikut:

1. **Ketika search mendapatkan fokus, Hero disembunyikan:** Sesaat bilah pencarian menerima fokus (`FocusNode.hasFocus == true`), kartu Hero **Istana Siak Sri Indrapura** dan pemisah *Pucuk Rebung* di atas direktori disembunyikan agar daftar wilayah segera naik di atas lipatan dan tetap terlihat saat papan ketik virtual Android muncul (layar `04`).
2. **Ketika pengguna mengetik, daftar hasil pencarian ditampilkan:** Setiap perubahan karakter pada input langsung menyaring `daftarKabKota` berdasarkan `nama` (*case-insensitive*) lewat `setState`, memperbarui pil jumlah wilayah dan menampilkan daftar hasil cocok (`05`) atau empty state `"Tidak ditemukan"` (`06`) sementara Hero tetap tersembunyi.
3. **Ketika query dihapus dan fokus dilepas, Hero kembali jika query kosong:** Menekan ikon `×` atau tombol `"Reset pencarian"` menghapus kata kunci (`_kataKunci = ''`). Begitu query kosong **dan** fokus bilah pencarian dilepas (`!focusNode.hasFocus && query.isEmpty`, misalnya pengguna menekan Back/Done untuk menutup papan ketik atau mengetuk di luar input), Hero **Istana Siak Sri Indrapura** dan pemisah *Pucuk Rebung* tampil kembali secara mulus seperti pada layar `01`.
4. **Ketika pengguna membuka Detail dan kembali, query pencarian dan posisi daftar tetap terjaga:** Karena `DaftarScreen` dipertahankan hidup oleh `IndexedStack` milik `HomeScreen` dan navigasi Detail memakai `Navigator.push` / `Navigator.pop`, kembali dari layar Detail (`08`/`09`) selalu mempertahankan kata kunci pencarian aktif (`"ro"`), daftar hasil terfilter (`05`), serta posisi gulir daftar (*scroll offset*) sebelumnya tanpa me-reset layar atau memunculkan Hero secara tak terduga.

| Kondisi State | Status Fokus Search | Isi Query | Visibilitas Hero Istana Siak | Representasi Layar M4 |
| --- | --- | --- | --- | --- |
| Idle / Pulih (*Default*) | Tidak fokus | Kosong (`""`) | **Tampil** | `01` (`02–03` saat digulir) |
| Fokus Siap Ketik | Fokus aktif | Kosong (`""`) | **Disembunyikan** | `04` |
| Mengetik / Hasil Cocok | Fokus / Aktif | Non-kosong (`"ro"`) | **Disembunyikan** | `05`, `07` |
| Mengetik / Kosong | Fokus / Aktif | Non-kosong (`"xyz"`) | **Disembunyikan** | `06` |
| Kembali dari Detail (`pop`) | Mengikuti state sebelum `push` | Tetap (`"ro"`) | **Disembunyikan** (query non-kosong & posisi gulir terjaga) | `08`/`09` → `Back` → `05` |

*Catatan audit visual:* Seluruh 9 layar Milestone 4 telah diperiksa dan dinyatakan 100% konsisten dengan keempat aturan *Hero Search Recovery* di atas tanpa memerlukan layar tambahan.

---

## 4. Pemetaan ke Implementasi Flutter Aktual & Audit 5 Fitur Wajib

Hasil pemeriksaan langsung terhadap `BRIEF.md`, Jobsheet P8–P12, serta berkas sumber di `lib/`:

| Berkas Flutter Aktual | Kontrak Kode yang Diverifikasi | Pemetaan pada Desain Milestone 4 |
| --- | --- | --- |
| `lib/models/kab_kota.dart` & `lib/data/kab_kota_data.dart` | Model `KabKota` (`id`, `nama`, `jenis`, `ibukota`, `deskripsi`, `lat`, `lon`, `namaLengkap`) dan 12 entri statis resmi dosen. | Seluruh teks judul, jenis (`Kota`/`Kabupaten`), ibu kota, deskripsi, dan koordinat (termasuk Rokan Hilir: `Bagansiapiapi`, `2.1500, 100.8100`) disalin tepat dari `kab_kota_data.dart` tanpa rekayasa data. |
| `lib/screens/daftar_screen.dart` | Pencarian real-time `setState` pada `item.nama.toLowerCase().contains(query)`, pil jumlah dinamis `${hasil.length} Wilayah`, teks `Menampilkan X hasil untuk "..."`, empty state `Tidak ditemukan` + `Reset pencarian`, `Navigator.push` ke `DetailScreen`. | Dipertahankan penuh pada layar `01–07`. Karena `daftarKabKota` bersifat statis lokal, tidak dibuat *loading* atau *error* jaringan fiktif pada tab Jelajah. |
| `lib/widgets/kab_kota_card.dart` | Kartu destinasi reusable yang memicu `onTap` menuju `DetailScreen`. | Ditingkatkan menjadi ritme editorial (`Card / Destination — Wide`, `Card / Destination — Compact`, dan state tekan `Card / Destination — Wide Pressed`) sambil menjaga kontrak `KabKota` + `onTap`. |
| `lib/screens/home_screen.dart` | `IndexedStack` + Material 3 `NavigationBar` tepat 3 tab (**Jelajah**, **Favorit**, **Profil**). | Dipertahankan tepat 3 tab pada seluruh layar `01–07` memakai `Nav / Bottom M3 V2.1` tanpa tab tambahan. |
| `lib/screens/detail_screen.dart` | AppBar judul `kabKota.nama` + tombol Favorit (`FavoritProvider`), Kartu Info (Ibu Kota & Koordinat), `CuacaCard` tepat di bawah Kartu Info, `Tentang Wilayah`, tombol `Baca di Wikipedia` (`id.wikipedia.org/wiki/<namaLengkap>`) & `Telepon` (`tel:081234567890`). | Seluruh urutan dan fungsi dipertahankan utuh pada layar `08` & `09` untuk **Kabupaten Rokan Hilir** (`id.wikipedia.org/wiki/Kabupaten_Rokan_Hilir`, `tel:081234567890`). |
| `lib/widgets/cuaca_card.dart` | `StatefulWidget` (`initState` future cache), state Loading / Error+`Coba lagi` / Success (suhu `°C`, deskripsi, kelembapan `%`, kecepatan angin `m/s`). | Dipetakan memakai `Weather / Card — Success` berlabel jujur **`DATA CONTOH DESAIN`** (state Loading & Error tetap utuh pada M2). |
| `lib/providers/favorit_provider.dart` & `lib/data/kontak.dart` | `ChangeNotifier` + `Set<int>` sinkron SQLite; konstanta `nomorContoh = '081234567890'` tanpa `CALL_PHONE`. | Tombol hati Detail terhubung ke `FavoritProvider`; tombol Telepon secara eksplisit diberi keterangan `(Dialer Contoh)` & catatan `Telepon membuka dialer contoh`. |

### Ringkasan Audit 5 Fitur Wajib Dosen (P8–P12)
1. **P8 (Daftar 12 Kab/Kota, Pencarian `nama` Case-Insensitive, Detail, M3 Seed Teal):** **Terpenuhi 100%** pada layar `01–09`.
2. **P9 (Login Dummy & Registrasi Simulasi):** **Tidak diubah / tetap terlindungi** pada arsitektur alur (desain lengkap di M3).
3. **P10 (3-Tab `NavigationBar` M3, `IndexedStack`, Persistensi Pencarian, Profil/Edit/Logout):** **Terpenuhi 100%** — 3 tab tetap, alur `05 → 07 → 08 → Back` menjaga query `"ro"`.
4. **P11 (Favorit SQLite `FavoritProvider` + Native `url_launcher` Wikipedia & Dialer tanpa `CALL_PHONE`):** **Terpenuhi 100%** pada layar `08` & `09`.
5. **P12 (REST API OpenWeather `CuacaCard` di bawah Kartu Info):** **Terpenuhi 100%** pada layar `08` & `09` dengan label jujur `DATA CONTOH DESAIN`.

---

## 5. Komponen Reusable & Komponen Baru (`02 Components V2.1`)

Seluruh 21 komponen M1–M3 tetap dipertahankan utuh pada posisi aslinya di halaman `02 Components V2.1`. Milestone 4 memakai ulang **12 komponen eksisting** dan hanya menambahkan **3 komponen baru** yang benar-benar diperlukan tanpa duplikasi:

### A. Komponen M1–M3 yang Digunakan Ulang (12 Komponen)
- **M1:** `Motif / Pucuk Rebung Divider` (`23`), `Search / Editorial Bar V2.1` (`32`), `Nav / Bottom M3 V2.1` (`37`).
- **M2:** `Label / Region — Kabupaten` (`340`), `Action / Back Circle` (`342`), `Action / Favorite — Default` (`345`), `Header / Section Editorial` (`349`), `Weather / Card — Success` (`352`), `Hero / Destination Editorial — Siak` (`402`), `Card / Destination — Wide` (`414`), `Card / Destination — Compact` (`423`).
- *(Catatan: `Search / Editorial Bar Active` `330` juga dipertahankan di M2; pada layar M4 `05–07`, slot tombol hapus `×` diperluas area sentuhnya menjadi `48 × 48 dp` untuk memenuhi aturan aksesibilitas M4 tanpa mengubah master M2).*

### B. Komponen Baru Milestone 4 (3 Komponen)

| Nama Komponen (`02 Components V2.1`) | Ukuran | Warna & Radius | Tipografi | Interaksi & Penggunaan |
| --- | --- | --- | --- | --- |
| `Header / Jelajah Sticky Search` (`id: 2245`) | `393 × 106 dp` | Latar `#F5F0E5`, batas bawah `1 dp` `#DDD5C6`, bayangan gulir `#17272214` (`y:3, r:10`), pil `#D4E8E2` / `#005048` (`r:999`), menyematkan instance `Search / Editorial Bar V2.1` | Judul `Playfair Display Bold 19 sp` (`#172722`), pil `Lato Bold 11.5 sp` | Menempel di puncak `CustomScrollView` saat direktori digulir (`02`, `03`); mengetuk search bar memindahkan fokus ke state `04`. |
| `Card / Destination — Wide Pressed` (`id: 2256`) | `357 × 114 dp` | Latar tonal `#EFE9DC`, tepi `1.5 dp` `#006A60`, radius `16 dp`, riak M3 `#006A6014`, pil panah `#D4E8E2` (`28 × 28 dp`, ikon `#005048`), bayangan `#006A6024`, foto `110 × 114 dp` | Overline `Lato Bold 11 sp` (tracking `0.9 px`), judul `Playfair Display Bold 17 sp`, sub `Lato Bold 11.5 sp`, deskripsi `Lato Regular 11 sp` | Merepresentasikan umpan balik *pressed/ink-ripple* `InkWell` Material 3 sebelum `Navigator.push` menuju `DetailScreen` (`07`). |
| `Header / Detail Sticky AppBar` (`id: 2266`) | `393 × 56 dp` | Latar `#F5F0E5`, batas bawah `1 dp` `#DDD5C6`, bayangan gulir `#17272214` (`y:3, r:10`), slot tombol `48 × 48 dp` radius `999` | Judul `Playfair Display Bold 20 sp` (`#172722`) | Merepresentasikan `SliverAppBar(pinned: true)` saat layar Detail digulir melewati foto hero (`09`); tombol Back (`#172722`) & Favorit (`#4A5D56` / `#7A263A`) masing-masing memiliki target sentuh `48 × 48 dp`. |

---

## 6. Audit Aksesibilitas & Kualitas Visual

1. **Target Sentuh (`>= 48 × 48 dp`):**
   - Bilah pencarian: `357 × 50 dp` (`>= 48 dp`).
   - Tombol hapus pencarian (`×`): lingkaran visual `28 dp` terpusat dalam kotak sentuh **`48 × 48 dp`** (`05`, `06`, `07`).
   - Tombol teks `Reset` pada baris meta hasil pencarian: tinggi kotak sentuh **`48 dp`** (`05`, `07`).
   - Tombol `Reset pencarian` pada empty state: tinggi penuh **`48 dp`** (ditingkatkan dari `44 dp` pada M2) (`06`).
   - Kartu destinasi: lebar `357 × 106–114 dp` dan kompak `172 × 186 dp` (`>> 48 × 48 dp`).
   - Tombol Back & Favorit pada Detail (`08`, `09`): terbungkus area sentuh **`48 × 48 dp`**.
   - Tombol aksi native `Baca di Wikipedia` & `Telepon`: `357 × 48 dp` (`>= 48 dp`).
   - Setiap tab `NavigationBar`: `131 × 78 dp` (`>> 48 × 48 dp`).
2. **Kontras Warna WCAG 2.1 (Terukur via `inspect.contrast` & Audit Token):**
   - Teks utama `#172722` di atas Gading `#F5F0E5` = **13.5:1 (AAA)**; di atas Kartu `#FCFBF7` = **14.7:1 (AAA)**; di atas kartu ditekan `#EFE9DC` = **12.5:1 (AAA)**.
   - Tautan `Reset` `#006A60` di atas `#F5F0E5` = **5.71:1 (AA Pass)**.
   - Teks panduan `#4A5D56` di atas `#EFE9DC` = **5.80:1 (AA Pass)**.
   - Pil `0 Wilayah` `#4A5D56` di atas `#E6E0D3` = **5.33:1 (AA Pass)**.
   - Tombol utama Wikipedia `#F5F0E5` di atas `#006A60` = **5.71:1 (AA Pass)**.
   - Kredit foto di atas scrim gelap `#172722E6` (`08`) serta catatan kaki `#4A5D56` solid (`09`) keduanya melampaui ambang WCAG AA (`>= 4.5:1`).
3. **Font & Audit Otomatis FigCraft (`file.fontReport` & `design.audit`):**
   - `file.fontReport`: **`0 missing fonts`**, hanya 2 keluarga font (`Playfair Display` & `Lato`, bobot `Regular` & `Bold`).
   - **Revisi 1 — Tipografi Overline Minimal `11 sp`:** Seluruh label overline kapital pada halaman M4 (`PROVINSI RIAU`, `KOTA`, `KABUPATEN`, `KABUPATEN · TRADISI PESISIR`, `KABUPATEN · HUTAN TROPIS`, `KABUPATEN · KESULTANAN SIAK`, `KOTA · IBU KOTA PROVINSI`, `WARISAN SIAK`, `CUACA SAAT INI`, `DATA CONTOH DESAIN`, dan `· PROVINSI RIAU`) telah dinaikkan dari `9.5–10 sp` menjadi **`11 sp`** dengan mempertahankan `Lato Bold`, warna, serta tracking editorial (menggunakan *instance-local override* pada instansi M2 di halaman M4 sehingga master M1–M3 tetap 100% utuh). Lebar pil `KABUPATEN` (`08`, menjadi `106 dp`) dan padding vertikal kartu kompak (`[8, 11, 9, 11]`) disesuaikan agar bebas *clipping* dan *overflow*.
   - `design.audit (preset: accessibility)` pada halaman M4 pasca-revisi: **skor `100.0`**, **`0 high`**, **`0 medium`**, **`0 low`** (`0 findings` pada seluruh 407 node).
4. **Kepatuhan Anti-AI-Slop & Fotografi Autentik (Berdasarkan `PHOTO_ASSET_CREDITS.md`):**
   - Seluruh **12 kabupaten/kota** pada layar `01–09` memakai fotografi dokumentasi asli yang telah diverifikasi satu per satu pada `docs/design/v2.1/PHOTO_ASSET_CREDITS.md` (seluruh 13 aset terpilih termasuk foto Splash Rupat terverifikasi berasal dari halaman sumber Wikimedia Commons dengan rincian lisensi terpisah: 9× `CC BY-SA 4.0`, 2× `CC BY-SA 3.0`, 1× `CC BY 4.0`, dan 1× `CC0 1.0`) — nol gambar AI.
   - Nol glassmorphism dekoratif, nol glow, nol gradien generik; motif *Pucuk Rebung* dibatasi maksimal 1 per layar.

---

## 7. Catatan Teknis Implementasi Flutter (Tanpa Package Tambahan)

Seluruh layar Milestone 4 dapat diimplementasikan 100% menggunakan widget standar **Flutter Material 3** tanpa menambah satu pun package eksternal di luar `pubspec.yaml` yang sudah disetujui (P8–P12):

1. **Sticky Search Header & Hero Search Recovery pada `DaftarScreen` (`01–06`):**
   - Gunakan `CustomScrollView` dengan `SliverAppBar(pinned: true, floating: false)` atau `SliverPersistentHeader(pinned: true)` yang merender `Header / Jelajah Sticky Search` ketika pengguna menggulir melewati Masthead & Hero.
   - Kelola visibilitas Hero memakai `FocusNode _searchFocusNode` (wajib di-`dispose`) dan `_kataKunci`: kondisi tampil adalah `!_searchFocusNode.hasFocus && _kataKunci.trim().isEmpty` (transisi mulus dengan `AnimatedSize` / `AnimatedCrossFade` yang mematuhi `MediaQuery.disableAnimations`).
   - Simpan `TextEditingController`, `FocusNode`, `ScrollController`, dan `_kataKunci` tetap di `_DaftarScreenState` agar kata kunci maupun posisi gulir daftar tetap terjaga di dalam `IndexedStack` milik `HomeScreen` saat membuka `DetailScreen` lalu kembali maupun saat berpindah tab.
2. **Ritme Kartu Editorial Non-Monoton (`01–03`):**
   - Gunakan `SliverList` yang memetakan daftar hasil pencarian menjadi band bergantian (kartu lebar untuk indeks 0, 3, 6, 9 dan pasangan `Row(children: [Expanded(...), SizedBox(width: 13), Expanded(...)])` untuk indeks lainnya) saat `_kataKunci.trim().isEmpty`, dan daftar kartu lebar penuh (`Result Card`) saat pencarian aktif (`05`, `07`).
3. **Umpan Balik Ketuk Kartu (`07`) & Transisi ke Detail (`08`):**
   - Gunakan `Card(clipBehavior: Clip.antiAlias)` + `InkWell(splashColor: colorScheme.primary.withValues(alpha: 0.12), highlightColor: Color(0xFFEFE9DC))` untuk efek pressed tonal & ripple Material 3.
   - Untuk kesinambungan visual kartu → Detail, dapat membungkus foto destinasi dengan widget bawaan Flutter `Hero(tag: 'kabkota-photo-${kabKota.id}', child: ...)` tanpa package tambahan (dan mematuhi `MediaQuery.disableAnimations`).
4. **Sticky AppBar pada `DetailScreen` (`08–09`):**
   - Gunakan `CustomScrollView` + `SliverAppBar(expandedHeight: 268, pinned: true)` sehingga foto hero mengecil mulus menjadi `Header / Detail Sticky AppBar` (`56 dp`) berlatar `#F5F0E5` dengan tombol Back & Favorit `IconButton` berarea sentuh bawaan `48 × 48 dp`.
   - Pastikan `CuacaCard(lat: kabKota.lat, lon: kabKota.lon)` tetap dipasang langsung di bawah kartu info dan tidak dibuat ulang *future*-nya ketika `FavoritProvider` memicu rebuild tombol hati.
5. **Aset Foto Lokal & Kepatuhan Lisensi:**
   - Saat fase implementasi Flutter dimulai, foto dari `design/v2.1/assets/photos/` perlu didaftarkan pada `pubspec.yaml` (`assets:`) dengan salinan optimasi ukuran mobile (`<= 1280 px`) serta mencantumkan kredit fotografer & lisensi (`CC BY-SA 4.0`, `CC BY-SA 3.0`, `CC BY 4.0`, `CC0 1.0`) sesuai `PHOTO_ASSET_CREDITS.md`.

---

## 8. Fitur yang Sengaja Tidak Ditambahkan (Di Luar Kontrak P8–P12)

Untuk menjaga integritas kontrak akademik mata kuliah dan mencegah *scope creep*, fitur-fitur berikut **sengaja tidak ditambahkan** pada Milestone 4:

| Fitur yang Tidak Ditambahkan | Alasan Penolakan (Kontrak P8–P12) |
| --- | --- |
| Chip filter kategori (`Semua`, `Kota`, `Kabupaten`) & dropdown urutan (*sort*) | `DaftarScreen` P8 hanya mensyaratkan pencarian teks berdasarkan `nama` (*case-insensitive*) atas urutan resmi `daftarKabKota`. |
| Riwayat pencarian (*recent searches*) atau saran pencarian tersimpan | Tidak ada penyimpanan riwayat pencarian pada kontrak P8–P12 (SQLite P11 khusus menyimpan tabel `favorit(id)`). |
| State *loading* jaringan & *error retry* pada daftar Jelajah | `daftarKabKota` adalah dataset statis lokal di memori (`const List<KabKota>`), bukan endpoint REST API; state jaringan hanya relevan pada `CuacaCard` P12. |
| Peta interaktif, rute GPS, atau jarak lokasi pengguna | Tidak ada permission lokasi maupun package peta yang disetujui dosen. |
| Rating bintang, jumlah ulasan, komentar, atau tombol *Share* | Tidak ada field rating/ulasan pada model `KabKota` maupun backend aplikasi. |
| Galeri multi-foto (*carousel*) atau tab navigasi keempat | Setiap wilayah memetakan 1 foto dokumentasi autentik; `HomeScreen` P10 mewajibkan tepat 3 tab (`Jelajah`, `Favorit`, `Profil`). |
| Tombol favorit langsung di kartu daftar Jelajah | Kontrak P11 menempatkan aksi toggle favorit secara eksplisit pada `AppBar` layar `DetailScreen`. |

---

## 9. Riwayat Revisi Footer & Finalisasi Milestone 4 (`rev4` — Master Final Disetujui)

**Status Final:** **`design/v2.1/jelajah-riau-m4-branding-rev4.figcraft`** ditetapkan sebagai **master final Milestone 4** yang telah lulus tinjauan visual (`Approved — Visual Review Passed (M4 rev4)`). Seluruh revisi sebelumnya (`rev1`–`rev3`, master pra-branding `jelajah-riau.figcraft`, dan master branding M3 `jelajah-riau-branding-rev.figcraft`) tetap dipertahankan utuh sebagai riwayat revisi yang dapat dipulihkan.

### 9.1. Spesifikasi Final Footer Layar 03 (`rev4` — Disetujui)

- **Master Final M4 (`rev4`):** `design/v2.1/jelajah-riau-m4-branding-rev4.figcraft` (`SHA-256: d2369d16365067019db1ed92bef26a958ff2ab4019d1e548872c8734449a9e7b`)
- **Ekspor Final Layar 03 (`786 × 1704 px`):** `design/v2.1/exports/milestone-4-rev4/03-jelajah-browse-end-list.png` (`SHA-256: ac6423b54cd6b9730202ee0a3d1aadee09aa7679c45e6d0bd5e0b85902cc2c8b`)
- **Layar Terdampak:** Hanya **`03 — Jelajah — Penelusuran Daftar (Akhir Direktori)`** (`id: 2451` → `End Footer Block 03`, `id: 2491`, `y: 548..593`, `gap: 4 dp`, ruang napas `30 dp` di bawah kartu terakhir dan `31 dp` di atas `NavigationBar`). Delapan layar M4 lainnya (`01`, `02`, `04–09`) dan halaman `01–05` tidak diubah.
- **Format Tepat 3 Baris (Selalu Tampil, Tanpa Divider, Tanpa *Expand/Collapse*):**
  1. **`12 Kabupaten & Kota di Riau`** (`id: 2492`) — **`Lato Bold 11.5 sp`**, **`#4A5D56`** (kontras **6.17:1 AA** terhadap `#F5F0E5`). *Catatan teknis bobot font:* karena berkas font Lato lokal & Google Fonts hanya menyediakan bobot `Regular` (400), `Italic`, dan `Bold` (700) tanpa `Medium` (500), FigCraft merender `Lato Bold 11.5 sp` agar `0 missing fonts` terjaga.
  2. **`Foto Dokumentasi · Wikimedia Commons`** (`id: 2493`) — **`Lato Regular 10 sp`**, **`#4A5D56`** (kontras **6.17:1 AA** terhadap `#F5F0E5`). *Verifikasi sumber:* merujuk pada audit per-berkas di `docs/design/v2.1/PHOTO_ASSET_CREDITS.md` (13/13 foto terverifikasi di Wikimedia Commons dengan kewajiban atribusi lisensi masing-masing).
  3. **`© 2026 · @ardhycrjr24 · Anak Terubuk Dev`** (`id: 2988`) — **`Lato Regular 9 sp`**, **`#626F67`** (ditingkatkan dari `#89938A` pada `rev3`; kontras terukur via `inspect.contrast`: **`4.63:1`** terhadap latar aktual `#F5F0E5` — **lulus WCAG 2.1 AA** `>= 4.5:1` untuk teks normal).
- **Verifikasi Font & Integritas:** `file.fontReport` = **`0 missing fonts`** (`Lato` & `Playfair Display`); kelima kartu destinasi, header, search bar, scroll indicator, dan `NavigationBar` dipertahankan utuh.

### 9.2. Riwayat Revisi Sebelumnya (Dipertahankan Utuh)

| Versi | Master FigCraft | Ekspor Layar 03 | Catatan Riwayat |
| --- | --- | --- | --- |
| Baseline M1–M4 | `design/v2.1/jelajah-riau.figcraft` | — | Desain M1–M4 pra-branding (dengan Revisi 1 overline `11 sp` & Revisi 2 Hero Search Recovery) |
| Branding M3 | `design/v2.1/jelajah-riau-branding-rev.figcraft` | `milestone-3-branding-rev/` (4 PNG) | Revisi branding developer terpisah pada Splash Flutter Animated & Profil M3 |
| M4 `rev1` | `design/v2.1/jelajah-riau-m4-branding-rev.figcraft` | — | Iterasi awal footer 3 baris dengan divider & teks `Dikembangkan oleh` |
| M4 `rev2` | `design/v2.1/jelajah-riau-m4-branding-rev2.figcraft` | — | Iterasi footer 1 baris `#89938A` di bawah teks penutup lama |
| M4 `rev3` | `design/v2.1/jelajah-riau-m4-branding-rev3.figcraft` | `milestone-4/03-jelajah-browse-end-list.png` | Format final 3 baris tanpa divider dengan warna baris 3 `#89938A` (`2.79:1`) |
| **M4 `rev4` (Final)** | **`design/v2.1/jelajah-riau-m4-branding-rev4.figcraft`** | **`milestone-4-rev4/03-jelajah-browse-end-list.png`** | **Disetujui visual:** peningkatan warna baris 3 menjadi `#626F67` (`4.63:1` WCAG AA) |
