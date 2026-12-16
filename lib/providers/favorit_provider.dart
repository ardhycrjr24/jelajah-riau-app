// lib/providers/favorit_provider.dart
// State management daftar ID favorit menggunakan ChangeNotifier dan Set<int> (P11).

import 'package:flutter/foundation.dart';

import '../data/platform_storage_factory.dart';
import '../data/storage_contracts.dart';

/// Mengelola status favorit kabupaten/kota Riau yang disinkronkan dengan SQLite (Android)
/// atau penyimpanan lokal browser (Flutter Web), serta siap sinkronisasi cloud.
class FavoritProvider extends ChangeNotifier {
  final FavoritStorage _storage;
  final Set<int> _ids = <int>{};
  final Set<int> _sedangDiproses = <int>{};
  final Set<int> _ditambahSaatMuat = <int>{};
  final Set<int> _dihapusSaatMuat = <int>{};

  bool _isLoading = false;
  bool _sudahDimuat = false;
  bool _isDisposed = false;
  String? _loadError;
  String? _toggleError;

  /// Callback opsional ketika daftar favorit lokal berubah (untuk sinkronisasi cloud).
  Future<void> Function(Set<int> ids)? onChangedSync;

  FavoritProvider({FavoritStorage? storage, this.onChangedSync})
      : _storage = storage ?? createPlatformFavoritStorage();

  /// Salinan read-only dari seluruh ID favorit yang tersimpan.
  Set<int> get ids => Set.unmodifiable(_ids);

  /// Menandakan proses pemuatan awal dari penyimpanan sedang berjalan.
  bool get isLoading => _isLoading;

  /// Menandakan proses pemuatan awal telah selesai minimal satu kali.
  bool get sudahDimuat => _sudahDimuat;

  /// Pesan kesalahan terakhir ketika [muat] gagal membaca database.
  String? get loadError => _loadError;

  /// Pesan kesalahan terakhir ketika [toggle] gagal menambah atau menghapus data.
  String? get toggleError => _toggleError;

  /// Mengembalikan `true` jika wilayah dengan [id] termasuk favorit.
  bool isFavorit(int id) => _ids.contains(id);

  /// Mengembalikan `true` jika operasi favorit pada [id] masih berlangsung.
  bool isSedangDiproses(int id) => _sedangDiproses.contains(id);

  /// Menghapus pesan kesalahan [toggleError] yang tersisa.
  void clearToggleError() {
    if (_toggleError != null) {
      _toggleError = null;
      _notifySafely();
    }
  }

  /// Memuat seluruh ID favorit dari penyimpanan tanpa menimpa mutasi yang
  /// sempat selesai selama pemuatan berlangsung.
  Future<void> muat() async {
    if (_isDisposed || _isLoading) return;

    _isLoading = true;
    _loadError = null;
    _toggleError = null;
    _ditambahSaatMuat.clear();
    _dihapusSaatMuat.clear();
    _notifySafely();

    try {
      final dariDb = await _storage.semuaId();
      if (_isDisposed) return;

      final hasil = Set<int>.from(dariDb)
        ..addAll(_ditambahSaatMuat)
        ..removeAll(_dihapusSaatMuat);
      _ids
        ..clear()
        ..addAll(hasil);
    } catch (_) {
      if (_isDisposed) return;
      _loadError = 'Gagal memuat daftar favorit. Silakan coba lagi.';
    } finally {
      _ditambahSaatMuat.clear();
      _dihapusSaatMuat.clear();
      _isLoading = false;
      _sudahDimuat = true;
      _notifySafely();
    }
  }

  /// Mengubah status favorit untuk [id] dan menyimpannya ke database.
  ///
  /// Mengembalikan `true` jika operasi database dan pembaruan state berhasil,
  /// atau `false` jika diabaikan oleh guard atau terjadi kegagalan database.
  Future<bool> toggle(int id) async {
    if (_isDisposed || _isLoading || _sedangDiproses.contains(id)) {
      return false;
    }

    _sedangDiproses.add(id);
    _toggleError = null;
    _notifySafely();

    final sedangFavorit = _ids.contains(id);
    try {
      if (sedangFavorit) {
        await _storage.hapus(id);
        if (_isDisposed) return false;
        _ids.remove(id);
        if (_isLoading) {
          _dihapusSaatMuat.add(id);
          _ditambahSaatMuat.remove(id);
        }
      } else {
        await _storage.tambah(id);
        if (_isDisposed) return false;
        _ids.add(id);
        if (_isLoading) {
          _ditambahSaatMuat.add(id);
          _dihapusSaatMuat.remove(id);
        }
      }
      final syncCallback = onChangedSync;
      if (syncCallback != null) {
        // Sinkronisasi cloud bersifat best-effort di latar belakang agar
        // state lokal offline-first tidak terblokir saat jaringan lambat.
        syncCallback(Set<int>.unmodifiable(_ids)).catchError((_) {});
      }
      return true;
    } catch (_) {
      if (_isDisposed) return false;
      _toggleError = sedangFavorit
          ? 'Gagal menghapus favorit. Coba lagi.'
          : 'Gagal menyimpan favorit. Coba lagi.';
      return false;
    } finally {
      _sedangDiproses.remove(id);
      _notifySafely();
    }
  }

  /// Menggabungkan daftar favorit dari server cloud ke penyimpanan lokal
  /// tanpa kehilangan favorit yang belum tersinkron secara offline.
  Future<void> gabungkanDariServer(Set<int> serverIds) async {
    if (_isDisposed) return;
    final gabungan = Set<int>.from(_ids)..addAll(serverIds);
    for (final id in gabungan) {
      if (!_ids.contains(id)) {
        try {
          await _storage.tambah(id);
          if (_isDisposed) return;
          _ids.add(id);
        } catch (_) {
          // Lewati item gagal tanpa merusak state lokal lainnya.
        }
      }
    }
    _notifySafely();
  }

  /// Menyelaraskan cache favorit lokal untuk sesi akun terautentikasi:
  /// - Jika [gantiAkun] == `true` (pengguna berganti ke akun lain di perangkat sama):
  ///   bersihkan dulu favorit milik akun sebelumnya agar TIDAK terjadi kebocoran
  ///   data antar-user, lalu isi persis dengan [serverIds] milik akun baru.
  /// - Jika [gantiAkun] == `false` (akun sama / pemulihan sesi): gabungkan aman
  ///   secara offline-first tanpa menghapus data lokal yang belum tersinkron.
  Future<void> siapkanUntukAkun({
    required Set<int> serverIds,
    required bool gantiAkun,
  }) async {
    if (_isDisposed) return;
    if (!gantiAkun) {
      await gabungkanDariServer(serverIds);
      return;
    }

    final untukDihapus = _ids.where((id) => !serverIds.contains(id)).toList();
    for (final id in untukDihapus) {
      try {
        await _storage.hapus(id);
        if (_isDisposed) return;
        _ids.remove(id);
      } catch (_) {
        // Tetap lanjutkan pembersihan item lainnya.
      }
    }

    for (final id in serverIds) {
      if (!_ids.contains(id)) {
        try {
          await _storage.tambah(id);
          if (_isDisposed) return;
          _ids.add(id);
        } catch (_) {
          // Lewati jika penulisan gagal sementara.
        }
      }
    }
    _notifySafely();
  }

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
