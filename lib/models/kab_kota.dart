// lib/models/kab_kota.dart
// Model data satu kabupaten/kota di Provinsi Riau.
// Dipakai dari P8 sampai P12, jadi jangan diubah sembarangan.

class KabKota {
  final int id;           // ID unik, dipakai untuk simpan favorit (P11)
  final String nama;      // contoh: "Bengkalis"
  final String jenis;     // "Kabupaten" atau "Kota"
  final String ibukota;   // contoh: "Bengkalis"
  final String deskripsi; // satu-dua kalimat singkat
  final double lat;       // lintang ibu kota, dipakai untuk cuaca (P12)
  final double lon;       // bujur ibu kota, dipakai untuk cuaca (P12)

  const KabKota({
    required this.id,
    required this.nama,
    required this.jenis,
    required this.ibukota,
    required this.deskripsi,
    required this.lat,
    required this.lon,
  });

  // Nama lengkap untuk judul, misalnya "Kabupaten Siak" atau "Kota Dumai"
  String get namaLengkap => '$jenis $nama';
}
