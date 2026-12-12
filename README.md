# Jelajah Riau

Aplikasi Flutter Android **Jelajah Riau** — panduan 12 kabupaten & kota di
Provinsi Riau (tugas P8–P12), dengan antarmuka editorial Melayu *Lancang Kuning*.

## Status

- Implementasi Flutter berjalan: Splash, Login, Registrasi, Home/Direktori,
  Detail, Favorit (SQLite/Provider), Profil, dan cuaca OpenWeather.
- `flutter analyze`: **No issues found**.
- `flutter test`: **97 pengujian lulus** (suite P8–P12 + Splash/Login V2.1).
- Verifikasi emulator 12 Desember 2026: cold start tanpa layar putih, Splash →
  Login → Home → Detail berjalan, tanpa overflow.
- Pengujian manual 42 kasus Jobsheet di perangkat fisik belum seluruhnya
  didokumentasikan; statusnya dicatat jujur di `docs/testing/P08`–`P12`.

## Rujukan Desain

Satu implementasi memakai **dua rujukan desain** menurut area:

| Area | Rujukan |
| --- | --- |
| Splash & Login | **V2.1 — M4 `rev4` + revisi branding M3** |
| Home, Direktori, Detail, tombol | **V4 Concept B refined** (*Modern Cultural Atlas*) |

Rincian, berkas acuan, dan hash-nya: [`docs/design/RUJUKAN_DESAIN_FINAL.md`](./docs/design/RUJUKAN_DESAIN_FINAL.md).
Seluruh arsip desain V1–V4 (termasuk setiap revisi `.figcraft` dan ekspor PNG)
tetap disimpan di `design/` dan `docs/design/`.

## Referensi Proyek

- [`BRIEF.md`](./BRIEF.md) — brief resmi dan batasan teknologi.
- [`AGENTS.md`](./AGENTS.md) — panduan kerja agen pada workspace.
- [`LOG_PROMPT.md`](./LOG_PROMPT.md) — catatan faktual aktivitas pengerjaan.
- [`docs/design/`](./docs/design/) — sistem desain, spesifikasi UI/UX, handoff.
- [`docs/testing/`](./docs/testing/) — laporan, audit, dan screenshot P08–P12.

## Struktur Folder

```text
jelajah-riau-app/
├── .agents/skills/        # Skills proyek (figcraft-design, ui-ux-pro-max)
├── assets/
│   ├── fonts/             # Playfair Display & Lato (.ttf, OFL)
│   └── images/            # 12 foto destinasi, crest, motif, foto splash
├── lib/
│   ├── data/              # dataset kab/kota, koridor, kontak, SQLite helper
│   ├── models/            # KabKota, Cuaca
│   ├── providers/         # FavoritProvider (Provider)
│   ├── screens/           # splash, login, register, home, daftar, detail,
│   │                      # favorit, profil, edit profil
│   ├── services/          # CuacaService (OpenWeather REST)
│   ├── theme/             # token warna, tipografi, ThemeData M3
│   ├── utils/             # validator form
│   └── widgets/           # kartu, cuaca, divider, tombol atlas, crest
├── test/                  # unit, widget, screenshot test P8–P12 + V2.1
├── android/               # resource native splash & konfigurasi Android
├── design/                # arsip FigCraft V1–V4 + ekspor PNG
├── docs/
│   ├── design/            # dokumentasi desain & rujukan final
│   └── testing/           # bukti akademik P08–P12
├── AGENTS.md  BRIEF.md  LOG_PROMPT.md  README.md
└── pubspec.yaml
```

## Menjalankan

```bash
flutter pub get
flutter run
```

Cuaca OpenWeather memerlukan API key yang tidak disimpan di repositori:

```bash
cp env.example.json env.json    # isi OWM_API_KEY
flutter run --dart-define-from-file=env.json
```

Tanpa key, aplikasi menampilkan pesan `"API key belum diatur"` tanpa crash.

## Pengujian

```bash
flutter analyze
flutter test
```

Screenshot bukti akademik P08–P12 berada di `docs/testing/*/screenshots/` dan
diregenerasi dengan flag `--dart-define=CAPTURE_Pxx_SCREENSHOTS=true` pada test
terkait.

## Keamanan

`env.json`, `.env`, keystore, `local.properties`, cache build, dan folder demo
lokal (`demo-output/`) tidak dilacak Git. Lihat `.gitignore`.