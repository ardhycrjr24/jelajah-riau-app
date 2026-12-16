// lib/services/sync_service.dart
// Layanan sinkronisasi profil & daftar favorit (ID 1..12) antara klien Flutter
// (SQLite Android / localStorage Web) dan backend Cloudflare Workers + D1.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'http_client_factory.dart';

/// Klien sinkronisasi terautentikasi untuk `/api/profile` dan `/api/favorites`.
///
/// - Android: mengirim `Authorization: Bearer <signed-token>`.
/// - Flutter Web: mengirim HttpOnly Secure Cookie via `BrowserClient(withCredentials: true)`
///   ketika [sessionToken] kosong.
class SyncService {
  static const Duration defaultTimeout = Duration(seconds: 10);

  final String baseUrl;
  final String? sessionToken;
  final http.Client? _injectedClient;
  final Duration timeout;

  const SyncService({
    String? baseUrl,
    this.sessionToken,
    http.Client? client,
    this.timeout = defaultTimeout,
  })  : baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _injectedClient = client;

  String get _normalizedBase =>
      baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  Map<String, String> get _authHeaders {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = sessionToken?.trim() ?? '';
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Mengambil daftar ID favorit dari D1 server.
  Future<Set<int>> fetchFavorites() async {
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final res = await client
          .get(
            Uri.parse('$_normalizedBase/api/favorites'),
            headers: _authHeaders,
          )
          .timeout(timeout);
      if (res.statusCode != 200) {
        throw Exception('Gagal mengambil favorit (kode ${res.statusCode}).');
      }
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['favoriteIds'] as List<dynamic>?) ?? const [];
      return list.whereType<num>().map((e) => e.toInt()).toSet();
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Menyinkronkan daftar favorit lokal ke D1 server (`merge` saat login akun sama
  /// agar favorit offline tidak hilang, atau `replace` saat pengguna toggle).
  Future<Set<int>> syncFavorites(
    Set<int> localIds, {
    bool merge = true,
  }) async {
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final sorted = localIds.toList()..sort();
      final res = await client
          .put(
            Uri.parse('$_normalizedBase/api/favorites'),
            headers: _authHeaders,
            body: jsonEncode(<String, dynamic>{
              'favoriteIds': sorted,
              'mode': merge ? 'merge' : 'replace',
            }),
          )
          .timeout(timeout);
      if (res.statusCode != 200) {
        throw Exception(
          'Gagal menyinkronkan favorit (kode ${res.statusCode}).',
        );
      }
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (decoded['favoriteIds'] as List<dynamic>?) ?? const [];
      return list.whereType<num>().map((e) => e.toInt()).toSet();
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Membaca nama tampilan profil terbaru dari server D1.
  Future<String?> fetchDisplayName() async {
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final res = await client
          .get(
            Uri.parse('$_normalizedBase/api/profile'),
            headers: _authHeaders,
          )
          .timeout(timeout);
      if (res.statusCode != 200) {
        throw Exception('Gagal memuat profil (kode ${res.statusCode}).');
      }
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final name = (decoded['displayName'] as String?)?.trim();
      return (name == null || name.isEmpty) ? null : name;
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Memperbarui nama tampilan profil ke server D1.
  Future<void> updateDisplayName(String displayName) async {
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final res = await client
          .put(
            Uri.parse('$_normalizedBase/api/profile'),
            headers: _authHeaders,
            body: jsonEncode(<String, dynamic>{
              'displayName': displayName.trim(),
            }),
          )
          .timeout(timeout);
      if (res.statusCode != 200) {
        throw Exception('Gagal memperbarui profil (kode ${res.statusCode}).');
      }
    } finally {
      if (ownsClient) client.close();
    }
  }
}
