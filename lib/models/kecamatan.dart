// lib/models/kecamatan.dart
// Model data satu kecamatan di Provinsi Riau untuk fitur Kecamatan Explorer.
// Menyimpan kode wilayah resmi Kemendagri (KDCPUM), relasi induk kabupaten/kota,
// koordinat terverifikasi, provenance sumber data resmi, serta status akurasi secara transparan.

/// Status verifikasi titik koordinat kecamatan.
///
/// Memisahkan secara tegas antara koordinat gedung Kantor Camat resmi dari BIG RBI
/// dengan titik representatif interior poligon administratif BIG agar titik poligon
/// tidak pernah disajikan seolah-olah merupakan koordinat kantor camat.
enum StatusVerifikasiKoordinat {
  /// Koordinat resmi gedung Kantor Camat dari BIG RBI 1:25.000 (`FCODE = GD002024`)
  /// yang tervalidasi berada di dalam poligon resmi BIG 1:10.000 kecamatannya.
  terverifikasiKantorCamat,

  /// Titik representatif interior poligon administratif resmi BIG 1:10.000
  /// (`TASWIL1000020260612KECAMATAN_AR`), BUKAN koordinat kantor camat.
  titikWilayahPoligonBig,

  /// Koordinat tidak tersedia atau belum dapat diverifikasi; marker tidak boleh ditampilkan.
  belumTerverifikasi,
}

/// Representasi satu kecamatan resmi di Provinsi Riau.
class Kecamatan {
  /// ID unik lokal (contoh: `kec-14-01-01`).
  final String id;

  /// Kode wilayah resmi Kemendagri tingkat kecamatan (contoh: `14.01.01`).
  final String kodeWilayah;

  /// Nama resmi kecamatan sesuai geodatabase BIG/Kemendagri.
  final String nama;

  /// Relasi ke `KabKota.id` pada `lib/data/kab_kota_data.dart` (`1..12`).
  final int kabKotaId;

  /// Kode wilayah resmi Kemendagri tingkat kabupaten/kota (contoh: `14.01`).
  final String kodeKabKota;

  /// Nama lengkap kabupaten/kota induk (contoh: `Kabupaten Kampar`, `Kota Pekanbaru`).
  final String namaKabKota;

  /// Lintang WGS84 (nullable bila belum terverifikasi).
  final double? lat;

  /// Bujur WGS84 (nullable bila belum terverifikasi).
  final double? lon;

  /// Luas wilayah administratif (km²) menurut BIG `TASWIL1000020260612KECAMATAN_AR`.
  final double? luasKm2;

  /// Provenance resmi sumber data koordinat & nama wilayah.
  final String sumberData;

  /// Status verifikasi titik koordinat.
  final StatusVerifikasiKoordinat statusVerifikasi;

  /// Keterangan transparan akurasi, nama objek rujukan, atau keterbatasan data.
  final String keteranganAkurasi;

  /// Tanggal pengambilan data dari layanan resmi (`YYYY-MM-DD`).
  final String tanggalPengambilan;

  const Kecamatan({
    required this.id,
    required this.kodeWilayah,
    required this.nama,
    required this.kabKotaId,
    required this.kodeKabKota,
    required this.namaKabKota,
    required this.lat,
    required this.lon,
    this.luasKm2,
    required this.sumberData,
    required this.statusVerifikasi,
    required this.keteranganAkurasi,
    required this.tanggalPengambilan,
  });

  /// Mengembalikan `true` hanya apabila koordinat terisi, bernilai angka valid,
  /// berada pada rentang geografis Provinsi Riau, dan statusnya terverifikasi
  /// (bukan [StatusVerifikasiKoordinat.belumTerverifikasi]).
  bool get memilikiKoordinatValid {
    if (statusVerifikasi == StatusVerifikasiKoordinat.belumTerverifikasi) {
      return false;
    }
    final latitude = lat;
    final longitude = lon;
    if (latitude == null || longitude == null) return false;
    if (!latitude.isFinite || !longitude.isFinite) return false;
    // Batas kewajaran geografis Provinsi Riau (WGS84)
    return latitude >= -1.5 &&
        latitude <= 3.0 &&
        longitude >= 99.5 &&
        longitude <= 104.5;
  }

  /// Apakah koordinat berasal dari titik gedung Kantor Camat resmi BIG RBI 1:25.000.
  bool get isKantorCamatResmi =>
      statusVerifikasi == StatusVerifikasiKoordinat.terverifikasiKantorCamat;

  /// Label ringkas status verifikasi koordinat untuk badge UI.
  String get labelStatusSingkat {
    switch (statusVerifikasi) {
      case StatusVerifikasiKoordinat.terverifikasiKantorCamat:
        return 'Kantor Camat · BIG';
      case StatusVerifikasiKoordinat.titikWilayahPoligonBig:
        return 'Titik Wilayah · BIG';
      case StatusVerifikasiKoordinat.belumTerverifikasi:
        return 'Belum Terverifikasi';
    }
  }

  /// Label lengkap status verifikasi untuk panel detail marker.
  String get labelStatusLengkap {
    switch (statusVerifikasi) {
      case StatusVerifikasiKoordinat.terverifikasiKantorCamat:
        return 'Terverifikasi · Titik Kantor Camat (BIG RBI 1:25.000)';
      case StatusVerifikasiKoordinat.titikWilayahPoligonBig:
        return 'Titik Wilayah Poligon Administratif BIG 1:10.000 (bukan kantor camat)';
      case StatusVerifikasiKoordinat.belumTerverifikasi:
        return 'Koordinat belum tersedia / belum terverifikasi';
    }
  }

  /// Format koordinat ringkas untuk tampilan UI.
  String get labelKoordinat {
    if (!memilikiKoordinatValid) return 'Koordinat belum terverifikasi';
    return '${lat!.toStringAsFixed(5)}, ${lon!.toStringAsFixed(5)}';
  }
}
