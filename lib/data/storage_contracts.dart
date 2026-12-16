// lib/data/storage_contracts.dart
// Kontrak penyimpanan lintas platform (Android SQLite & Flutter Web localStorage).

/// Kontrak penyimpanan daftar ID kabupaten/kota favorit.
abstract class FavoritStorage {
  Future<Set<int>> semuaId();
  Future<void> tambah(int id);
  Future<void> hapus(int id);
}

/// Kontrak penyimpanan lokal nama profil berdasarkan email pengguna.
abstract class ProfilStorage {
  Future<String?> bacaNama(String email);
  Future<void> simpanNama(String email, String nama);
}
