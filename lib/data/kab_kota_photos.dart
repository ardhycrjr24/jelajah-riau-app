// lib/data/kab_kota_photos.dart
// Pemetaan non-destruktif aset foto autentik & kredit fotografer (PHOTO_ASSET_CREDITS.md)
// berdasarkan ID kabupaten/kota agar model starter `KabKota` dan `daftarKabKota` tetap utuh.

import 'package:flutter/painting.dart';

/// Metadata fotografi dokumentasi asli untuk satu kabupaten/kota Riau.
class KabKotaPhotoMeta {
  final String assetPath;
  final String namaDestinasi;
  final String overlineWide;
  final String ringkasanSingkat;
  final String fotografer;
  final String lisensi;
  final Alignment alignment;

  const KabKotaPhotoMeta({
    required this.assetPath,
    required this.namaDestinasi,
    required this.overlineWide,
    required this.ringkasanSingkat,
    required this.fotografer,
    required this.lisensi,
    this.alignment = Alignment.center,
  });

  /// Baris atribusi ringkas berformat `nama fotografer · jenis lisensi`.
  String get atribusiRingkas => '$fotografer · $lisensi';
}

/// Peta aset foto terverifikasi untuk seluruh 12 kabupaten/kota di Provinsi Riau.
/// Seluruh foto berasal dari `docs/design/v2.1/PHOTO_ASSET_CREDITS.md` (Wikimedia Commons).
const Map<int, KabKotaPhotoMeta> petaFotoKabKota = {
  1: KabKotaPhotoMeta(
    assetPath: 'assets/images/pekanbaru-anjung-seni-idrus-tintin.jpg',
    namaDestinasi: 'Anjung Seni Idrus Tintin',
    overlineWide: 'KOTA · IBU KOTA PROVINSI',
    ringkasanSingkat: 'Ibu kota provinsi & pusat perdagangan',
    fotografer: 'D.W. Fisher-Freberg',
    lisensi: 'CC BY-SA 3.0',
  ),
  2: KabKotaPhotoMeta(
    assetPath: 'assets/images/dumai-bandar-bakau.jpg',
    namaDestinasi: 'Bandar Bakau Dumai',
    overlineWide: 'KOTA',
    ringkasanSingkat: 'Pelabuhan pesisir timur',
    fotografer: 'Diana Wahyuni',
    lisensi: 'CC BY-SA 4.0',
  ),
  3: KabKotaPhotoMeta(
    assetPath: 'assets/images/bengkalis-rumah-melayu.jpg',
    namaDestinasi: 'Rumah Tradisional Melayu Bengkalis',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Pesisir Selat Malaka',
    fotografer: 'T. A. Devonny',
    lisensi: 'CC BY-SA 4.0',
  ),
  4: KabKotaPhotoMeta(
    assetPath: 'assets/images/siak-istana-sri-indrapura.jpg',
    namaDestinasi: 'Istana Siak Sri Indrapura',
    overlineWide: 'KABUPATEN · KESULTANAN SIAK',
    ringkasanSingkat: 'Bekas pusat Kesultanan & Istana Siak',
    fotografer: 'Wagino 20100516',
    lisensi: 'CC BY-SA 3.0',
  ),
  5: KabKotaPhotoMeta(
    assetPath: 'assets/images/kampar-candi-muara-takus.jpg',
    namaDestinasi: 'Candi Muara Takus',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Candi Muara Takus',
    fotografer: 'Taufik Hadris',
    lisensi: 'CC BY 4.0',
  ),
  6: KabKotaPhotoMeta(
    assetPath: 'assets/images/pelalawan-tesso-nilo.jpg',
    namaDestinasi: 'Taman Nasional Tesso Nilo',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Gelombang Bono & Tesso Nilo',
    fotografer: 'Afrianto silalahi',
    lisensi: 'CC BY-SA 4.0',
  ),
  7: KabKotaPhotoMeta(
    assetPath: 'assets/images/rokan-hilir-bakar-tongkang.jpg',
    namaDestinasi: 'Prosesi Bakar Tongkang',
    overlineWide: 'KABUPATEN · TRADISI PESISIR',
    ringkasanSingkat: 'Terkenal dengan tradisi Bakar Tongkang',
    fotografer: 'Agustinuselwan',
    lisensi: 'CC BY-SA 4.0',
  ),
  8: KabKotaPhotoMeta(
    assetPath: 'assets/images/rokan-hulu-masjid-agung-madani.jpg',
    namaDestinasi: 'Masjid Agung Madani Islamic Centre',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Negeri Seribu Suluk',
    fotografer: 'Syurida',
    lisensi: 'CC0 1.0',
    alignment: Alignment(0, -0.05),
  ),
  9: KabKotaPhotoMeta(
    assetPath: 'assets/images/kuantan-singingi-pacu-jalur.jpg',
    namaDestinasi: 'Festival Pacu Jalur',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Festival Pacu Jalur',
    fotografer: 'Nocomentapapun',
    lisensi: 'CC BY-SA 4.0',
  ),
  10: KabKotaPhotoMeta(
    assetPath: 'assets/images/indragiri-hulu-bukit-tiga-puluh.jpg',
    namaDestinasi: 'Taman Nasional Bukit Tiga Puluh',
    overlineWide: 'KABUPATEN · HUTAN TROPIS',
    ringkasanSingkat: 'Taman Nasional Bukit Tiga Puluh',
    fotografer: 'Ipongk 99',
    lisensi: 'CC BY-SA 4.0',
  ),
  11: KabKotaPhotoMeta(
    assetPath: 'assets/images/indragiri-hilir-menongkah.jpg',
    namaDestinasi: 'Tradisi Menongkah Kerang',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Negeri Seribu Parit',
    fotografer: 'Photo lepas / Afrianto silalahi',
    lisensi: 'CC BY-SA 4.0',
  ),
  12: KabKotaPhotoMeta(
    assetPath: 'assets/images/kepulauan-meranti-pulang-merawai.jpg',
    namaDestinasi: 'Pulang Merawai, Desa Meranti Bunting',
    overlineWide: 'KABUPATEN',
    ringkasanSingkat: 'Kepulauan penghasil sagu',
    fotografer: 'Megat Kalti Takwa',
    lisensi: 'CC BY-SA 4.0',
  ),
};

/// Mengambil metadata foto untuk sebuah ID kabupaten/kota, atau `null` bila tidak ditemukan.
KabKotaPhotoMeta? fotoUntukKabKota(int id) => petaFotoKabKota[id];
