// lib/data/kab_kota_koridor.dart
// Pemetaan non-destruktif 12 kabupaten/kota Provinsi Riau ke dalam 3 koridor
// geografis-editorial untuk tampilan Concept B (Modern Cultural Atlas).
//
// CATATAN AKADEMIK:
// Pengelompokan 3 koridor ini murni merupakan klasifikasi geografis-editorial
// pada lapisan UI untuk memudahkan eksplorasi bentang alam Riau, BUKAN
// pembagian administratif resmi Kemendagri dan TIDAK mengubah model `KabKota`
// maupun dataset starter `daftarKabKota`.

import '../models/kab_kota.dart';

/// Tiga koridor geografis-editorial Provinsi Riau pada Jelajah Riau Concept B.
enum KoridorRiau {
  pesisirKepulauan(
    kodeRomawi: 'I',
    judul: 'Pesisir Selat & Kepulauan',
    labelSingkat: 'Pesisir',
    deskripsi: 'Kawasan pesisir Selat Malaka dan gugus kepulauan timur Riau.',
  ),
  aliranSungaiBesar(
    kodeRomawi: 'II',
    judul: 'Aliran Sungai Besar',
    labelSingkat: 'Sungai',
    deskripsi: 'Koridor kota dan kesultanan di sepanjang sungai utama Riau.',
  ),
  huluBukitBarisan(
    kodeRomawi: 'III',
    judul: 'Hulu & Lereng Bukit Barisan',
    labelSingkat: 'Hulu',
    deskripsi: 'Wilayah hulu sungai, perbukitan, dan lereng Bukit Barisan.',
  );

  final String kodeRomawi;
  final String judul;
  final String labelSingkat;
  final String deskripsi;

  const KoridorRiau({
    required this.kodeRomawi,
    required this.judul,
    required this.labelSingkat,
    required this.deskripsi,
  });

  /// Label header kapital untuk pita koridor Hijau Tua.
  String get judulKapital => '$kodeRomawi · ${judul.toUpperCase()}';
}

/// Pemetaan resmi 12 ID starter `daftarKabKota` (1..12) ke [KoridorRiau].
/// Total: 4 (Pesisir) + 5 (Aliran Sungai Besar) + 3 (Hulu & Bukit Barisan) = 12 wilayah.
const Map<int, KoridorRiau> petaKoridorKabKota = {
  // Koridor I · Pesisir Selat & Kepulauan (4 wilayah)
  2: KoridorRiau.pesisirKepulauan, // Kota Dumai
  3: KoridorRiau.pesisirKepulauan, // Kabupaten Bengkalis
  7: KoridorRiau.pesisirKepulauan, // Kabupaten Rokan Hilir
  12: KoridorRiau.pesisirKepulauan, // Kabupaten Kepulauan Meranti

  // Koridor II · Aliran Sungai Besar (5 wilayah)
  1: KoridorRiau.aliranSungaiBesar, // Kota Pekanbaru
  4: KoridorRiau.aliranSungaiBesar, // Kabupaten Siak
  5: KoridorRiau.aliranSungaiBesar, // Kabupaten Kampar
  6: KoridorRiau.aliranSungaiBesar, // Kabupaten Pelalawan
  11: KoridorRiau.aliranSungaiBesar, // Kabupaten Indragiri Hilir

  // Koridor III · Hulu & Lereng Bukit Barisan (3 wilayah)
  8: KoridorRiau.huluBukitBarisan, // Kabupaten Rokan Hulu
  9: KoridorRiau.huluBukitBarisan, // Kabupaten Kuantan Singingi
  10: KoridorRiau.huluBukitBarisan, // Kabupaten Indragiri Hulu
};

/// Mengembalikan koridor geografis-editorial untuk [id] kabupaten/kota.
KoridorRiau koridorUntukKabKota(int id) {
  return petaKoridorKabKota[id] ?? KoridorRiau.aliranSungaiBesar;
}

/// Menyaring daftar wilayah untuk satu [koridor] dengan mempertahankan urutan
/// asli dari [sumber] (`daftarKabKota`).
List<KabKota> wilayahDalamKoridor(List<KabKota> sumber, KoridorRiau koridor) {
  return sumber
      .where((item) => koridorUntukKabKota(item.id) == koridor)
      .toList();
}

/// Memformat lintang geografis ringkas (`0.80° LU` atau `0.53° LS`).
String formatLintangSingkat(double lat) {
  final arah = lat >= 0 ? 'LU' : 'LS';
  return '${lat.abs().toStringAsFixed(2)}° $arah';
}

/// Memformat bujur geografis ringkas (`102.05° BT`).
String formatBujurSingkat(double lon) {
  final arah = lon >= 0 ? 'BT' : 'BB';
  return '${lon.abs().toStringAsFixed(2)}° $arah';
}
