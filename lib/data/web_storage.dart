// lib/data/web_storage.dart
// Implementasi FavoritStorage & ProfilStorage untuk Flutter Web berbasis browser localStorage.

import 'dart:convert';

import 'storage_contracts.dart';
import 'web_kv_store.dart';

/// Penyimpanan favorit lokal browser untuk Flutter Web.
class WebFavoritStorage implements FavoritStorage {
  static const String storageKey = 'jelajah_riau_favorites_v1';

  WebFavoritStorage._();
  static final WebFavoritStorage instance = WebFavoritStorage._();

  @override
  Future<Set<int>> semuaId() async {
    final raw = readBrowserStorage(storageKey);
    if (raw == null || raw.isEmpty) return <int>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<num>().map((e) => e.toInt()).toSet();
      }
    } catch (_) {
      // Abaikan payload rusak dan mulai dari set kosong.
    }
    return <int>{};
  }

  Future<void> _tulis(Set<int> ids) async {
    final sorted = ids.toList()..sort();
    writeBrowserStorage(storageKey, jsonEncode(sorted));
  }

  @override
  Future<void> tambah(int id) async {
    final current = await semuaId();
    current.add(id);
    await _tulis(current);
  }

  @override
  Future<void> hapus(int id) async {
    final current = await semuaId();
    current.remove(id);
    await _tulis(current);
  }
}

/// Penyimpanan nama profil lokal browser untuk Flutter Web.
class WebProfilStorage implements ProfilStorage {
  static const String storageKey = 'jelajah_riau_profiles_v1';

  WebProfilStorage._();
  static final WebProfilStorage instance = WebProfilStorage._();

  Map<String, String> _bacaSemua() {
    final raw = readBrowserStorage(storageKey);
    if (raw == null || raw.isEmpty) return <String, String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    } catch (_) {
      // Abaikan JSON rusak.
    }
    return <String, String>{};
  }

  @override
  Future<String?> bacaNama(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final map = _bacaSemua();
    final nama = map[normalized]?.trim();
    return (nama == null || nama.isEmpty) ? null : nama;
  }

  @override
  Future<void> simpanNama(String email, String nama) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final map = _bacaSemua();
    map[normalized] = nama.trim();
    writeBrowserStorage(storageKey, jsonEncode(map));
  }
}
