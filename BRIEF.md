# Brief Proyek: Jelajah Riau

Tempel isi file ini di awal percakapan dengan AI, atau simpan di root proyek
dan minta AI membacanya sebelum menulis kode.

## Teknologi
- Flutter 3.xx stable (cek dengan `flutter --version`), Dart 3
- Material 3, tema `ColorScheme.fromSeed(seedColor: Colors.teal)`
- Target: Android (emulator atau HP)
- State: `setState` dulu (Provider mulai P11)
- Jangan menambah package tanpa izin dosen

## Struktur folder
```
lib/
  main.dart
  models/    -> class data (kab_kota.dart)
  data/      -> data statis (kab_kota_data.dart)
  screens/   -> satu file per layar
  widgets/   -> widget kecil yang dipakai ulang
  utils/     -> fungsi bantu, misalnya validasi (mulai P9)
  providers/ -> state bersama dengan Provider (mulai P11)
  services/  -> pemanggilan API (mulai P12)
```

## Aturan kode
- Pakai API terbaru, hindari API yang deprecated
- Satu layar = satu file di `lib/screens/`
- Beri komentar singkat berbahasa Indonesia
- Jelaskan singkat setiap bagian kode yang dibuat
