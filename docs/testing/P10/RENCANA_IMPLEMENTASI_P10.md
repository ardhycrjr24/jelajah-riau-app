# Rencana Implementasi — Pertemuan 10 (P10): Navigasi & Struktur Proyek

- **Proyek:** Jelajah Riau (Tahap 3 dari 5 — Navigasi Multi-Layar & Struktur Proyek)
- **Status Tahap Ini:** Perencanaan saja (Langkah 1 Jobsheet P10 — **belum menulis atau mengubah kode aplikasi**)
- **Basis Checkpoint Git:** Branch `main`, commit P8 `c844c3d` → commit P9 `c2872e9`
- **Referensi Utama:** [`BRIEF.md`](../../../BRIEF.md), [`AGENTS.md`](../../../AGENTS.md), `Jobsheet P10 Navigasi dan Struktur Proyek.docx`, `P10 Navigasi dan Struktur Proyek.pptx` (khususnya Slide 4 & Slide 5), [`DESIGN_SYSTEM.md`](../../design/DESIGN_SYSTEM.md), [`UI_UX_SPECIFICATION.md`](../../design/UI_UX_SPECIFICATION.md)

---

## 1. Ringkasan Kondisi Kode Saat Ini (Hasil Audit Aktual)

Audit langsung terhadap repositori pada commit `c2872e9` (Flutter `3.47.2` stable, Dart `3.13.2`, Material 3 `ColorScheme.fromSeed(seedColor: Colors.teal)`):

| Lokasi | Kondisi Aktual Saat Ini | Kesiapan untuk P10 |
| :--- | :--- | :--- |
| `lib/main.dart` | Hanya berisi `main()` dan `JelajahRiauApp` (`MaterialApp`, tema M3 teal, `home: const LoginScreen()`) | Sudah sesuai Slide 5 & Audit Langkah 7 poin #6 — **tidak perlu diubah** |
| `lib/models/kab_kota.dart` | Model resmi dosen (`KabKota` + `namaLengkap`), 0 perbedaan dari file sumber | Utuh — **tidak diubah** |
| `lib/data/kab_kota_data.dart` | Dataset statis 12 kab/kota Riau resmi dosen (`daftarKabKota`), 0 perbedaan | Utuh — **tidak diubah** |
| `lib/utils/validators.dart` | Sudah ada sejak P9 (`validateEmail`, `validatePassword`, `validateNama`, `validateKonfirmasiPassword`) | Siap dipakai ulang langsung oleh `EditProfilScreen` (`validateNama`) — **tidak perlu duplikasi** |
| `lib/widgets/kab_kota_card.dart` | **Sudah dipisahkan sejak P8** (`KabKotaCard` menerima `KabKota kabKota` dan `VoidCallback onTap`) dan dipakai oleh `DaftarScreen` | Langkah 2 Jobsheet P10 (pecah `KabKotaCard`) sudah terpenuhi — **jangan membuat file duplikat** |
| `lib/screens/login_screen.dart` | Login dummy (`admin@jelajahriau.id` / `riau123`), loading 1 detik, `pushReplacement` ke `DaftarScreen()` | **Akan diubah di P10:** ganti tujuan `pushReplacement` ke `HomeScreen(email: email)` |
| `lib/screens/register_screen.dart` | Form registrasi simulasi + `SnackBar` + `Navigator.pop` | Utuh — **tidak perlu diubah** |
| `lib/screens/daftar_screen.dart` | `StatefulWidget` (`setState`), `AppBar("Jelajah Riau")`, pencarian `nama`, `ListView.builder` memakai `KabKotaCard`, `push` ke `DetailScreen` | Siap langsung dipasang sebagai tab 0 (`Jelajah`) di dalam `HomeScreen` — **tidak perlu diubah/diganti nama** |
| `lib/screens/detail_screen.dart` | `StatelessWidget` (`SingleChildScrollView`, header `primaryContainer`, 2 `ListTile`, deskripsi) | Utuh untuk P10 (fitur Wikipedia/Telepon/Favorit masuk P11) — **tidak diubah** |
| `pubspec.yaml` | Hanya `flutter`, `cupertino_icons` (bawaan), `flutter_test`, `flutter_lints` (0 package eksternal) | Utuh — **tidak menambah package** |
| Pengujian & Analisis | `flutter analyze`: 0 issue; `flutter test`: 29/29 lulus (4 file test P8 & P9) | Menjadi baseline regresi P10 |

### Temuan Audit Penyelarasan (Jobsheet vs Desain Sebelumnya)

1. **Nama file tab Jelajah:** `docs/design/UI_UX_SPECIFICATION.md` sempat menyebut `jelajah_screen.dart`, sedangkan **Jobsheet P10, PPTX Slide 5, dan kode aktual P8/P9** menggunakan **`lib/screens/daftar_screen.dart` (`DaftarScreen`)**. Rencana ini **mengikuti Jobsheet & Slide 5** dengan mempertahankan `daftar_screen.dart` tanpa rename maupun duplikasi.
2. **Konfirmasi Logout (Tantangan Opsional Jobsheet P10 vs Keputusan Desain):**
   - **Drawer "Tentang Aplikasi"** (Tantangan 1 Jobsheet P10) tetap **ditiadakan** sesuai keputusan desain pengguna.
   - **Dialog konfirmasi sebelum logout** (Tantangan 2 Jobsheet P10) sudah **disetujui** pada tahap desain (`design/exports/s07-profil-dialog-logout.png`). Pada implementasi P10, saat tombol **Keluar** ditekan, aplikasi dapat menampilkan `AlertDialog` konfirmasi (`Batal` / `Keluar`), lalu setelah pengguna mengonfirmasi **Keluar** (dengan cek `if (!mounted) return;`), memanggil `Navigator.pushAndRemoveUntil` ke `LoginScreen`. Teks isi dialog disesuaikan dengan cakupan P10 (tanpa menyebut data favorit tersimpan di perangkat sebelum fitur P11 dibuat).
3. **Batas P10 vs P11:** Sesuai PPTX P10 Slide 15, fitur `SQLite`, penyimpanan Favorit, serta tombol buka Wikipedia & Telepon (`url_launcher`) masuk ke **P11**, bukan P10.

---

## 2. Rencana Struktur Folder `lib/` Pasca-P10

Mengikuti **PPTX P10 Slide 5** dan [`BRIEF.md`](../../../BRIEF.md) secara persis:

```text
lib/
├── main.dart                      # Entry point & konfigurasi MaterialApp (tema M3 teal, home: LoginScreen)
├── models/
│   └── kab_kota.dart              # Model data KabKota + getter namaLengkap (resmi dosen, tetap)
├── data/
│   └── kab_kota_data.dart         # Dataset statis 12 kabupaten/kota Provinsi Riau (resmi dosen, tetap)
├── utils/
│   └── validators.dart            # Validator reusable (validateEmail, validatePassword, validateNama, validateKonfirmasiPassword)
├── widgets/
│   └── kab_kota_card.dart         # Kartu reusable satu kab/kota (sudah ada sejak P8, dipakai di DaftarScreen)
└── screens/
    ├── login_screen.dart          # Layar masuk dummy; P10 diubah agar pushReplacement -> HomeScreen(email: email)
    ├── register_screen.dart       # Layar pendaftaran simulasi (tetap dari P9)
    ├── home_screen.dart           # [BARU P10] Wadah NavigationBar 3 tab + IndexedStack (menerima String email)
    ├── daftar_screen.dart         # Tab 0 (Jelajah): daftar 12 kab/kota & pencarian (tetap dari P8)
    ├── detail_screen.dart         # Layar detail 1 kab/kota (tetap dari P8)
    ├── favorit_screen.dart        # [BARU P10] Tab 1 (Favorit): placeholder AppBar "Favorit" + "Belum ada favorit"
    ├── profil_screen.dart         # [BARU P10] Tab 2 (Profil): avatar, nama tampilan, email, Edit Nama, Keluar
    └── edit_profil_screen.dart    # [BARU P10] Form ubah nama tampilan + tombol Simpan (pop dengan namaBaru)
```

**Kepatuhan Aturan Struktur (Slide 5):**
- Satu layar = satu file di `lib/screens/` (total 8 file layar).
- Widget reusable = di `lib/widgets/` (`kab_kota_card.dart` sudah ada sejak P8, tidak diduplikasi).
- Fungsi bantu validasi = di `lib/utils/` (`validators.dart` sudah ada sejak P9, dipakai ulang).
- `lib/main.dart` = hanya `main()` dan `MaterialApp` (ringkas, tanpa logika bisnis).

---

## 3. Peta Alur Navigasi

### 3.1 Diagram Alur Navigasi (Selaras PPTX Slide 4)

```mermaid
flowchart TD
    Login["LoginScreen"] -->|"Daftar (push)"| Register["RegisterScreen"]
    Register -->|"Kembali / Daftar valid (pop)"| Login
    Login -->|"Login benar: pushReplacement(email)"| Home["HomeScreen (NavigationBar + IndexedStack)"]

    subgraph Tabs["3 Tab di HomeScreen (setState _index)"]
        Jelajah["Tab 0: DaftarScreen (Jelajah)"]
        Favorit["Tab 1: FavoritScreen"]
        Profil["Tab 2: ProfilScreen(email)"]
    end

    Home --- Jelajah
    Home --- Favorit
    Home --- Profil

    Jelajah -->|"Ketuk KabKotaCard: push(kabKota)"| Detail["DetailScreen"]
    Detail -->|"Back (pop)"| Jelajah

    Profil -->|"Edit Nama: await push(nama)"| EditProfil["EditProfilScreen"]
    EditProfil -->|"Simpan: pop(namaBaru)"| Profil
    EditProfil -->|"Back tanpa simpan: pop(null)"| Profil

    Profil -->|"Keluar (konfirmasi): pushAndRemoveUntil"| Login
```

### 3.2 Tabel Peta Alur Navigasi Lengkap

| No | Layar Asal | Aksi | Layar Tujuan | Metode Navigasi | Data Dikirim / Dikembalikan | Perilaku Tombol Back |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `LoginScreen` | Login dengan akun valid (`admin@jelajahriau.id` / `riau123`) | `HomeScreen` | `Navigator.pushReplacement` | Mengirim `email` (ternormalisasi `trim().toLowerCase()`) lewat constructor `HomeScreen(email: email)` | Menekan Back di `HomeScreen` keluar dari aplikasi (route stack kosong), **tidak** kembali ke `LoginScreen` |
| 2 | `LoginScreen` | Ketuk tautan `"Belum punya akun? Daftar"` | `RegisterScreen` | `Navigator.push` | Tidak ada data dikirim | Menekan Back di `RegisterScreen` atau selesai daftar (`Navigator.pop`) kembali ke `LoginScreen` |
| 3 | `DaftarScreen` (Tab Jelajah) | Ketuk item `KabKotaCard` | `DetailScreen` | `Navigator.push` | Mengirim objek `KabKota` (`DetailScreen(kabKota: item)`) lewat constructor | Menekan Back di `DetailScreen` (`pop`) kembali ke `HomeScreen` tab Jelajah dengan teks pencarian tetap terjaga (`IndexedStack`) |
| 4 | `ProfilScreen` (Tab Profil) | Ketuk tombol `"Edit Nama"` | `EditProfilScreen` | `await Navigator.push<String>` | Mengirim `nama` tampilan saat ini (`EditProfilScreen(nama: _nama)`) lewat constructor | Menekan Back tanpa menekan Simpan mengembalikan `null`; `ProfilScreen` mengabaikan `null` sehingga nama tidak berubah dan tidak error |
| 5 | `EditProfilScreen` | Isi nama valid (≥ 3 karakter) lalu ketuk `"Simpan"` | `ProfilScreen` | `Navigator.pop(context, namaBaru)` | Mengembalikan `String namaBaru` (`_namaController.text.trim()`) sebagai hasil `await push` | Layar edit ditutup dan `ProfilScreen` memperbarui `_nama` melalui `setState` setelah cek `if (!mounted) return;` dan `hasil != null` |
| 6 | `ProfilScreen` (Tab Profil) | Ketuk tombol `"Keluar"` (dan konfirmasi `"Keluar"` pada dialog) | `LoginScreen` | `Navigator.pushAndRemoveUntil(..., (route) => false)` | Tidak ada data dikirim | Seluruh riwayat layar sebelumnya (`HomeScreen` dkk.) dihapus; menekan Back di `LoginScreen` keluar dari aplikasi, **tidak** kembali ke `HomeScreen` |
| 7 | `HomeScreen` | Tekan tombol Back perangkat di tab mana pun | Keluar aplikasi | Default root route (`canPop == false`) | Tidak ada | Aplikasi keluar secara normal, tidak kembali ke `LoginScreen` karena Login telah diganti dengan `pushReplacement` |

**Perbandingan dengan Diagram PPTX Slide 4 & Tabel Jobsheet P10:**
Seluruh 7 alur di atas cocok 100% dengan panah pada **PPTX Slide 4** (`Login --push/pop--> Registrasi`, `Login --pushReplacement(email)--> HomeScreen`, `Jelajah --push(kabKota)--> Detail`, `Profil --push(nama)/pop(namaBaru)--> Edit Profil`, `Keluar --pushAndRemoveUntil--> Login`) dan **Jobsheet P10 Langkah 6** (8 kasus uji navigasi).

---

## 4. Tabel Alur Data Antar Layar

| Data | Dikirim dari | Diterima di | Cara Pengiriman | Penjelasan Konkret Berdasarkan Kode |
| :--- | :--- | :--- | :--- | :--- |
| `email` (`String`) | `LoginScreen` | `HomeScreen` → `ProfilScreen` | Constructor | Setelah validasi & loading 1 detik di `LoginScreen._handleLogin()`, `email` dikirim ke `HomeScreen(email: email)`, lalu diteruskan ke `ProfilScreen(email: widget.email)` di dalam `IndexedStack`. |
| `kabKota` (`KabKota`) | `DaftarScreen` | `DetailScreen` | Constructor | Sudah berjalan sejak P8: `DaftarScreen._bukaDetail(item)` memanggil `Navigator.push` menuju `DetailScreen(kabKota: item)` yang menyimpan `final KabKota kabKota`. |
| `nama` (`String`) | `ProfilScreen` | `EditProfilScreen` | Constructor | Saat tombol `"Edit Nama"` ditekan, `ProfilScreen` mengirim state `_nama` ke `EditProfilScreen(nama: _nama)` untuk mengisi nilai awal `_namaController`. |
| `namaBaru` (`String?`) | `EditProfilScreen` | `ProfilScreen` | `Navigator.pop` result | Saat form valid dan tombol `"Simpan"` ditekan, `EditProfilScreen` memanggil `Navigator.pop(context, _namaController.text.trim())`. `ProfilScreen` menerima lewat `final hasil = await Navigator.push<String>(...)`, mengecek `if (!mounted) return;`, dan memperbarui `setState(() => _nama = hasil)` hanya jika `hasil != null && hasil.isNotEmpty`. |

---

## 5. Arsitektur `HomeScreen` dan `FavoritScreen`

### 5.1 `HomeScreen` (`lib/screens/home_screen.dart`)
- **Tipe widget:** `StatefulWidget` dengan parameter wajib `final String email;`.
- **State internal:** `int _selectedIndex = 0;` (tab default `0` = **Jelajah**).
- **Komponen navigasi bawah:** `NavigationBar` Material 3 (bukan `BottomNavigationBar` lama) dengan 3 `NavigationDestination` (tanpa badge favorit & tanpa Drawer, sesuai keputusan desain):
  1. **Jelajah** — `icon: Icon(Icons.explore_outlined)`, `selectedIcon: Icon(Icons.explore)` → `const DaftarScreen()`
  2. **Favorit** — `icon: Icon(Icons.favorite_border)`, `selectedIcon: Icon(Icons.favorite)` → `const FavoritScreen()`
  3. **Profil** — `icon: Icon(Icons.person_outline)`, `selectedIcon: Icon(Icons.person)` → `ProfilScreen(email: widget.email)`
- **Pembungkus konten tab:** `IndexedStack(index: _selectedIndex, children: [...])` agar:
  - Teks pencarian di `DaftarScreen` tetap bertahan saat pindah tab atau buka Detail lalu kembali.
  - Perubahan nama tampilan `_nama` di `ProfilScreen` tetap bertahan saat pengguna berpindah ke tab Jelajah/Favorit lalu kembali ke Profil (memenuhi Kasus Uji #3 & #7 Jobsheet P10).
- **Penggantian tab:** `onDestinationSelected: (index) => setState(() => _selectedIndex = index)`.
- **Styling visual (selaras FigCraft `03-home-jelajah.png` & `DESIGN_SYSTEM.md`):** Pemisah tipis `1 dp` (`outlineVariant`) di atas `NavigationBar`, permukaan `surfaceContainer`, pil aktif `secondaryContainer`, tanpa badge angka.

### 5.2 `FavoritScreen` (`lib/screens/favorit_screen.dart`)
- **Tipe widget:** `StatelessWidget` (belum membutuhkan state/SQLite karena fitur simpan favorit baru dibuat di P11).
- **Struktur visual (selaras Jobsheet P10 Langkah 3 & `s06-favorit-kosong.png`):**
  - `Scaffold` dengan `AppBar(title: Text('Favorit'))`.
  - Konten terpusat (`Center`): medali lingkaran `surfaceContainer` berisi `Icon(Icons.favorite_border)` warna `primary`, judul bold **`Belum ada favorit`**, dan teks bantu singkat yang netral untuk tahap P10 (*"Daftar kabupaten dan kota favorit Anda akan tampil di sini."* — tidak menjanjikan tombol hati P11 yang belum ada).

---

## 6. Rencana `ProfilScreen` dan `EditProfilScreen`

### 6.1 `ProfilScreen` (`lib/screens/profil_screen.dart`)
- **Tipe widget:** `StatefulWidget` menerima `final String email;` lewat constructor.
- **Inisialisasi nama tampilan (`initState`):**
  - Mengambil bagian `widget.email` sebelum karakter `@`:
    ```dart
    final parts = widget.email.split('@');
    final prefix = parts.first.trim();
    _nama = prefix.isNotEmpty ? prefix : 'Pengguna';
    ```
  - Contoh: untuk `admin@jelajahriau.id`, nama awal adalah **`admin`** dengan inisial avatar **`A`**.
- **Struktur visual (selaras `05-profil.png` & `DESIGN_SYSTEM.md`):**
  - `AppBar(title: Text('Profil'))`.
  - Kartu profil elevated (`Card` putih radius `20`, border `outlineVariant`):
    - `CircleAvatar` radius `38` (`primaryContainer` / `onPrimaryContainer`) berisi huruf awal `_nama.toUpperCase()`.
    - Teks nama tampilan `_nama` (`headlineSmall` bold).
    - Teks email `widget.email` (`bodyMedium`, `onSurfaceVariant`).
    - Divider tipis + baris status (`Status Akun` · `Aktif · Jelajah Riau`).
  - Tombol penuh **`Edit Nama`** (`FilledButton.icon`, `Icons.edit_outlined`, tinggi `50 dp`, `StadiumBorder`):
    - Menjalankan `final hasil = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => EditProfilScreen(nama: _nama)));`
    - Wajib mengecek `if (!mounted) return;` tepat setelah `await`.
    - Cek `if (hasil != null && hasil.trim().isNotEmpty)` → `setState(() => _nama = hasil.trim());`.
  - Tombol penuh **`Keluar`** (`OutlinedButton.icon`, `Icons.logout`, warna aksen `error`, tinggi `50 dp`, `StadiumBorder`):
    - Menampilkan `AlertDialog` konfirmasi logout (fitur opsional yang telah disetujui pada desain `s07-profil-dialog-logout.png` & Tantangan 2 Jobsheet P10): tombol `Batal` (`Navigator.pop(dialogContext, false)`) dan tombol `Keluar` merah (`Navigator.pop(dialogContext, true)`).
    - Setelah `await showDialog<bool>(...)`: cek `if (!mounted) return;`, dan jika `konfirmasi == true`, jalankan:
      ```dart
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      ```
    - *(Catatan untuk persetujuan: jika dosen/pengguna menginginkan tombol Keluar langsung logout tanpa dialog konfirmasi di P10, dialog ini dapat dinonaktifkan sebelum kode ditulis.)*

### 6.2 `EditProfilScreen` (`lib/screens/edit_profil_screen.dart`)
- **Tipe widget:** `StatefulWidget` menerima `final String nama;` lewat constructor.
- **Form & Controller:**
  - `final GlobalKey<FormState> _formKey = GlobalKey<FormState>();`
  - `late final TextEditingController _namaController;` diinisialisasi di `initState()` dengan `TextEditingController(text: widget.nama)`.
  - Wajib dibuang di `dispose()`: `_namaController.dispose(); super.dispose();`.
- **Validasi:**
  - Menggunakan langsung `validateNama` dari [`lib/utils/validators.dart`](../../../lib/utils/validators.dart) (wajib diisi, spasi saja ditolak, minimal 3 karakter → `"Nama wajib diisi"` / `"Nama minimal 3 karakter"`).
- **Struktur visual (selaras `06-edit-profil.png`):**
  - `AppBar(title: Text('Edit Nama'))` (tombol Back otomatis memanggil `Navigator.pop(context)` dengan hasil `null`).
  - Kartu form elevated berisi label `"Nama Tampilan"`, satu `TextFormField` (`Icons.person_outline`, `validator: validateNama`, `textInputAction: TextInputAction.done`, `onFieldSubmitted: (_) => _simpan()`), teks panduan singkat (*"Wajib diisi, minimal 3 karakter. Tekan kembali jika ingin membatalkan perubahan."*), dan tombol penuh **`Simpan`** (`FilledButton`, `StadiumBorder`).
- **Aksi Simpan:**
  - Memanggil `_formKey.currentState?.validate()`.
  - Jika valid, memanggil `Navigator.pop(context, _namaController.text.trim())`.

---

## 7. Tabel Perbandingan terhadap Jobsheet P10 (Langkah 1)

| Poin Jobsheet | Rencana AI | Sesuai diagram/materi? | Catatan |
| :--- | :--- | :---: | :--- |
| Login → Home memakai `pushReplacement` | `LoginScreen` mengganti route ke `HomeScreen(email: email)` dengan `Navigator.pushReplacement` | **Sesuai** | Sama persis dengan PPTX Slide 4 & Jobsheet Langkah 3; menekan Back di Home keluar dari aplikasi |
| Daftar → Detail memakai `push` dan membawa `kabKota` | `DaftarScreen` (Tab Jelajah) membuka `DetailScreen(kabKota: item)` dengan `Navigator.push` | **Sesuai** | Sudah terimplementasi sejak P8 dan dipertahankan utuh di dalam Tab 0 `HomeScreen` |
| Profil → Edit memakai `await push` dan kembali dengan `pop` | `ProfilScreen` memakai `await Navigator.push<String>` mengirim `nama`, cek `mounted` & `hasil != null`; `EditProfilScreen` mengembalikan `namaBaru` lewat `Navigator.pop(context, namaBaru)` | **Sesuai** | Cocok dengan PPTX Slide 4 & Slide 8; pembatalan lewat Back mengembalikan `null` dengan aman |
| Keluar memakai `pushAndRemoveUntil` | Tombol Keluar memanggil `Navigator.pushAndRemoveUntil(..., (route) => false)` ke `LoginScreen` (diawali `AlertDialog` konfirmasi yang sudah disetujui pada desain) | **Sesuai** | Seluruh riwayat route dihapus sehingga Back di Login tidak kembali ke Home (memenuhi Kasus Uji #8) |
| Ada folder `widgets/` dan `utils/` | `lib/widgets/kab_kota_card.dart` (sejak P8) & `lib/utils/validators.dart` (sejak P9) tetap dipertahankan dan dipakai ulang tanpa duplikasi | **Sesuai** | Cocok 100% dengan struktur folder PPTX Slide 5; file `daftar_screen.dart` juga dipertahankan sesuai Slide 5 |

---

## 8. Daftar File yang Akan Dibuat dan Diubah (Saat Implementasi Disetujui)

### File Baru (4 Screen + Pengujian & Dokumentasi P10)
1. `lib/screens/home_screen.dart` — wadah `NavigationBar` 3 tab + `IndexedStack`.
2. `lib/screens/favorit_screen.dart` — placeholder tab Favorit (`"Belum ada favorit"`).
3. `lib/screens/profil_screen.dart` — layar Profil (avatar, nama awal sebelum `@`, email, Edit Nama, Keluar).
4. `lib/screens/edit_profil_screen.dart` — form ubah nama tampilan dengan `validateNama`.
5. `test/p10_navigation_test.dart` — pengujian otomatis seluruh 8 kasus uji navigasi Jobsheet P10 + pengujian edge case (batal edit, batal logout, validasi Edit Profil, cek `mounted`/null safety).
6. `test/p10_screenshots_test.dart` — verifikasi & capture screenshot aktual P10 (`docs/testing/P10/screenshots/`: 3 tab + Edit Profil + Dialog Logout).
7. `docs/testing/P10/LAPORAN_PENGUJIAN_P10.md` & `docs/testing/P10/AUDIT_KODE_P10.md`.

### File yang Akan Diubah
1. `lib/screens/login_screen.dart` — mengubah tujuan `Navigator.pushReplacement` dari `DaftarScreen()` menjadi `HomeScreen(email: email)`.
2. `test/p9_auth_test.dart` (dan pengecekan `test/widget_test.dart` / `test/p8_screenshots_test.dart`) — menyesuaikan ekspektasi route pasca-login (`HomeScreen` yang membungkus `DaftarScreen`) tanpa mengurangi cakupan uji P8 maupun P9.
3. `LOG_PROMPT.md` — mencatat aktivitas implementasi & pengujian P10 secara faktual.

### File yang Sengaja Tidak Diubah
- `lib/main.dart`, `lib/models/kab_kota.dart`, `lib/data/kab_kota_data.dart`, `lib/utils/validators.dart`, `lib/widgets/kab_kota_card.dart`, `lib/screens/register_screen.dart`, `lib/screens/daftar_screen.dart`, `lib/screens/detail_screen.dart`, `pubspec.yaml`, `BRIEF.md`, `design/final/jelajah-riau.figcraft`, dan `design/exports/`.

---

## 9. Risiko dan Strategi Pengujian

### Potensi Risiko Teknis
1. **Regresi Test P8 & P9:** Setelah `LoginScreen` diarahkan ke `HomeScreen`, `P9-06` (`Navigator.of(daftarContext).canPop()`) tetap `false` karena `HomeScreen` tidak menambah nested `Navigator`, namun `P9-04`/`P9-06`/`P9-07` perlu juga memverifikasi kehadiran `HomeScreen` dan `NavigationBar` tanpa mematahkan `find.byType(DaftarScreen)`.
2. **Kehilangan State Tab tanpa `IndexedStack`:** Menggunakan `children[_index]` biasa akan membuang state pencarian `DaftarScreen` dan nama baru `_nama` di `ProfilScreen`. **Mitigasi:** Wajib memakai `IndexedStack`.
3. **Null Dereference saat Pengguna Membatalkan Edit Profil:** Jika pengguna menekan Back di `EditProfilScreen`, hasil `await Navigator.push<String>` adalah `null`. **Mitigasi:** Cek `if (!mounted) return;` dan `if (hasil != null && hasil.isNotEmpty)`.
4. **Edge Case Email & Inisial Avatar:** Jika suatu saat string email tidak memiliki `@` atau nama kosong, `split('@').first` dan akses `nama[0]` bisa bermasalah. **Mitigasi:** Fallback aman `'Pengguna'` dan `inital = _nama.isNotEmpty ? _nama[0].toUpperCase() : '?'`.
5. **Pengujian Perangkat Android Fisik/Emulator:** Android SDK/AVD belum tersedia pada host macOS saat ini, sehingga uji langsung di perangkat Android masih tetap berstatus **PENDING** (sama seperti P8 & P9), sedangkan pengujian fungsional dan visual tetap diverifikasi penuh lewat `flutter test` dan Flutter test renderer (`TargetPlatform.android`).

### Strategi Pengujian P10 (Mencakup 8 Kasus Uji Jobsheet P10 Langkah 6)
1. Login akun benar → masuk ke `HomeScreen`, tab **Jelajah** aktif (`selectedIndex == 0`).
2. Di `HomeScreen`, cek tombol Back (`Navigator.canPop() == false`) → tidak kembali ke `LoginScreen`.
3. Ketik `"kam"` di kotak cari → buka Detail Kampar → tekan Back → kembali ke Jelajah dan teks `"kam"` masih ada.
4. Ketuk tab **Favorit** → tampil `AppBar("Favorit")` dan teks `"Belum ada favorit"`.
5. Ketuk tab **Profil** → tap **Edit Nama** → ubah nama menjadi `"Ardiansyah"` → tap **Simpan** → nama baru `"Ardiansyah"` dan inisial `"A"` tampil di Profil.
6. Tap **Edit Nama** → ubah input tanpa Simpan → tekan Back → nama tetap `"Ardiansyah"` dan tidak error.
7. Setelah ganti nama → pindah ke tab **Jelajah** dan **Favorit** → kembali ke tab **Profil** → nama baru `"Ardiansyah"` masih bertahan (`IndexedStack`).
8. Tap **Keluar** (dan konfirmasi di dialog) → kembali ke `LoginScreen` dengan `pushAndRemoveUntil` → cek `Navigator.canPop() == false` (Back tidak kembali ke `HomeScreen`).
9. Pengujian tambahan: validasi `EditProfilScreen` (nama kosong & `"Al"` → `"Nama minimal 3 karakter"`), batal pada dialog logout tetap di Profil, serta seluruh 29 test P8 + P9 tetap lulus 100%.

---

## 10. Checklist Implementasi Berikutnya (Menunggu Persetujuan)

- [ ] Konfirmasi persetujuan rencana ini (termasuk konfirmasi pemakaian `AlertDialog` konfirmasi logout pada P10).
- [ ] Buat `lib/screens/home_screen.dart` (`NavigationBar` M3 + `IndexedStack`).
- [ ] Buat `lib/screens/favorit_screen.dart` (AppBar `"Favorit"` + `"Belum ada favorit"`).
- [ ] Buat `lib/screens/profil_screen.dart` dan `lib/screens/edit_profil_screen.dart`.
- [ ] Perbarui `lib/screens/login_screen.dart` agar `pushReplacement` menuju `HomeScreen(email: email)`.
- [ ] Tulis `test/p10_navigation_test.dart` & `test/p10_screenshots_test.dart`, serta pastikan seluruh test P8, P9, dan P10 lulus.
- [ ] Jalankan `flutter pub get`, `flutter analyze` (0 issue), dan `flutter test -r expanded -j 1`.
- [ ] Tangkap & verifikasi visual screenshot 3 tab + Edit Profil (+ Dialog Logout) ke `docs/testing/P10/screenshots/`.
- [ ] Susun `LAPORAN_PENGUJIAN_P10.md`, `AUDIT_KODE_P10.md` (7 poin audit Langkah 7), dan perbarui `LOG_PROMPT.md`.


---

## 11. Catatan Realisasi Pasca-Implementasi

- Seluruh 4 layar baru (`home_screen.dart`, `favorit_screen.dart`, `profil_screen.dart`, `edit_profil_screen.dart`) dan pembaruan `login_screen.dart` diimplementasikan persis mengikuti rencana di atas.
- Pengujian eksisting P8 (`test/widget_test.dart`, `test/p8_screenshots_test.dart`) dan P9 (`test/p9_auth_test.dart`, `test/p9_screenshots_test.dart`) **tidak memerlukan modifikasi apa pun** karena `HomeScreen` merender `DaftarScreen` secara langsung pada Tab 0 di dalam `IndexedStack` dengan `canPop == false`, sehingga seluruh 29 test lama + 12 test baru P10 lulus (**41/41**).
