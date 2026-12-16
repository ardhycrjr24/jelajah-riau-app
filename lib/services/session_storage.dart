// lib/services/session_storage.dart
// Penyimpanan sesi aman lintas platform:
// - Android: AndroidKeyStore AES-256-GCM via MethodChannel (`MainActivity.kt`),
//   tidak pernah menyimpan password pengguna.
// - Flutter Web: TIDAK menyimpan bearer token di localStorage (sesi dijaga oleh
//   HttpOnly Secure Cookie milik Better Auth); hanya menyimpan `last_synced_user_id`
//   non-sensitif untuk isolasi cache favorit antar-akun.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/web_kv_store.dart';
import 'auth_service.dart';

/// Kontrak penyimpanan sesi aman (dapat disuntikkan fake in-memory saat unit test).
abstract class SessionStorage {
  Future<void> saveSession(AuthSession session);
  Future<AuthSession?> readSession();
  Future<void> clearSession();
  Future<String?> readLastSyncedUserId();
  Future<void> writeLastSyncedUserId(String userId);
}

/// Implementasi produksi [SessionStorage].
class PlatformSessionStorage implements SessionStorage {
  static const MethodChannel _channel = MethodChannel(
    'id.ac.jelajahriau.jelajah_riau/secure_storage',
  );
  static const String _sessionKey = 'jelajah_riau_auth_session_v1';
  static const String _lastUserIdKey = 'jelajah_riau_last_user_id_v1';

  PlatformSessionStorage._();
  static final PlatformSessionStorage instance = PlatformSessionStorage._();

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  Future<void> saveSession(AuthSession session) async {
    if (_isWidgetTest) return;
    if (kIsWeb) {
      // Pada Web, token sesi berada di HttpOnly Secure Cookie browser (bukan localStorage).
      if (session.userId.isNotEmpty) {
        await writeLastSyncedUserId(session.userId);
      }
      return;
    }

    final payload = jsonEncode(<String, dynamic>{
      'token': session.token,
      'userId': session.userId,
      'email': session.email,
      'displayName': session.displayName,
      'emailVerified': session.emailVerified,
    });
    try {
      await _channel.invokeMethod<bool>('write', <String, String>{
        'key': _sessionKey,
        'value': payload,
      });
    } on MissingPluginException {
      // Aman saat berjalan di lingkungan tanpa Android Keystore channel (mis. Dart VM test).
    }
    if (session.userId.isNotEmpty) {
      await writeLastSyncedUserId(session.userId);
    }
  }

  @override
  Future<AuthSession?> readSession() async {
    if (_isWidgetTest) return null;
    if (kIsWeb) {
      // Sesi Web dipulihkan dari HttpOnly cookie melalui GET /api/auth/get-session.
      return null;
    }

    try {
      final raw = await _channel.invokeMethod<String>('read', <String, String>{
        'key': _sessionKey,
      });
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final session = AuthSession(
        token: (decoded['token'] as String?) ?? '',
        userId: (decoded['userId'] as String?) ?? '',
        email: (decoded['email'] as String?) ?? '',
        displayName: (decoded['displayName'] as String?) ?? '',
        emailVerified: decoded['emailVerified'] == true,
      );
      if (session.token.isEmpty || session.email.isEmpty) return null;
      return session;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearSession() async {
    if (_isWidgetTest || kIsWeb) return;
    try {
      await _channel.invokeMethod<bool>('delete', <String, String>{
        'key': _sessionKey,
      });
    } on MissingPluginException {
      // Abaikan pada Dart VM test.
    }
  }

  @override
  Future<String?> readLastSyncedUserId() async {
    if (_isWidgetTest) return null;
    if (kIsWeb) {
      final v = readBrowserStorage(_lastUserIdKey)?.trim();
      return (v == null || v.isEmpty) ? null : v;
    }
    try {
      final raw = await _channel.invokeMethod<String>('read', <String, String>{
        'key': _lastUserIdKey,
      });
      final trimmed = raw?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeLastSyncedUserId(String userId) async {
    if (_isWidgetTest) return;
    final trimmed = userId.trim();
    if (trimmed.isEmpty) return;
    if (kIsWeb) {
      writeBrowserStorage(_lastUserIdKey, trimmed);
      return;
    }
    try {
      await _channel.invokeMethod<bool>('write', <String, String>{
        'key': _lastUserIdKey,
        'value': trimmed,
      });
    } on MissingPluginException {
      // Abaikan pada Dart VM test.
    }
  }
}
