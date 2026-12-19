// lib/services/auth_service.dart
// Klien autentikasi produksi Jelajah Riau menuju backend Better Auth v1.7.x
// (Cloudflare Workers + D1 + plugin bearer & oneTimeToken).

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../utils/network_error_helper.dart';
import 'http_client_factory.dart';

/// Data sesi pengguna yang dikembalikan oleh backend Better Auth.
class AuthSession {
  /// Signed bearer token dari header `set-auth-token` (dipakai di Android).
  /// Pada Web, sesi utama dikelola oleh HttpOnly Secure Cookie browser.
  final String token;
  final String userId;
  final String email;
  final String displayName;
  final bool emailVerified;

  const AuthSession({
    required this.token,
    required this.userId,
    required this.email,
    required this.displayName,
    required this.emailVerified,
  });

  factory AuthSession.fromResponse({
    required Map<String, dynamic> json,
    Map<String, String> headers = const <String, String>{},
  }) {
    final user = (json['user'] as Map<String, dynamic>?) ?? json;
    final headerToken = extractSetAuthToken(headers);
    final bodyToken = (json['token'] as String?) ??
        ((json['session'] as Map<String, dynamic>?)?['token'] as String?) ??
        '';
    return AuthSession(
      token: headerToken.isNotEmpty ? headerToken : bodyToken,
      userId: (user['id'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
      displayName: (user['name'] as String?) ?? '',
      emailVerified: user['emailVerified'] == true,
    );
  }

  /// Mengekstrak nilai header `set-auth-token` secara case-insensitive.
  static String extractSetAuthToken(Map<String, String> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'set-auth-token') {
        return entry.value.trim();
      }
    }
    return '';
  }

  /// Memvalidasi apakah [token] memenuhi format signed bearer token Better Auth
  /// (`<rawToken>.<hmacSignature>` — dua segmen non-kosong dipisahkan tepat satu
  /// titik tanpa spasi atau karakter kontrol ASCII), sesuai kontrak plugin
  /// `bearer({ requireSignature: true })`.
  static bool isSignedBearerToken(String token) {
    final trimmed = token.trim();
    if (trimmed.isEmpty || trimmed.contains(RegExp(r'[\x00-\x20\x7F]'))) {
      return false;
    }
    final dotIndex = trimmed.indexOf('.');
    return dotIndex > 0 &&
        dotIndex < trimmed.length - 1 &&
        trimmed.indexOf('.', dotIndex + 1) == -1;
  }
}

/// Status verifikasi sesi terhadap server Better Auth.
enum SessionCheckStatus { valid, invalidOrRevoked, unreachable }

/// Hasil pengecekan sesi terhadap `/api/auth/get-session`.
class SessionCheckResult {
  final SessionCheckStatus status;
  final AuthSession? session;

  const SessionCheckResult({required this.status, this.session});
}

/// Hasil pendaftaran akun baru melalui Better Auth.
class RegisterResult {
  final String email;
  final bool requiresEmailVerification;
  final String message;

  const RegisterResult({
    required this.email,
    required this.requiresEmailVerification,
    required this.message,
  });
}

/// Exception khusus ketika login ditolak karena email belum diverifikasi (HTTP 403).
class EmailNotVerifiedException implements Exception {
  final String message;

  const EmailNotVerifiedException([
    this.message =
        'Email belum diverifikasi. Periksa kotak masuk email Anda terlebih dahulu.',
  ]);

  @override
  String toString() => message;
}

/// Layanan autentikasi HTTP menuju Cloudflare Workers + Better Auth.
///
/// - Android: menggunakan signed bearer token dari header `set-auth-token` +
///   deep link `jelajahriau://auth/callback?ott=...` (one-time token exchange).
/// - Flutter Web: menggunakan `BrowserClient(withCredentials: true)` agar
///   HttpOnly Secure Cookie bekerja otomatis tanpa menyimpan token di `localStorage`.
/// - Tidak pernah menyimpan password atau menulis token ke log maupun pesan error.
class AuthService {
  static const Duration defaultTimeout = Duration(seconds: 12);

  final String baseUrl;
  final http.Client? _injectedClient;
  final Duration timeout;

  const AuthService({
    String? baseUrl,
    http.Client? client,
    this.timeout = defaultTimeout,
  })  : baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _injectedClient = client;

  String get _normalizedBase =>
      baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  String get _webOriginWithSlash => AppConfig.webAppOrigin.endsWith('/')
      ? AppConfig.webAppOrigin
      : '${AppConfig.webAppOrigin}/';

  static String _localizeAuthError(String? rawMessage, String fallback) {
    final msg = rawMessage?.trim() ?? '';
    if (msg.isEmpty) return fallback;
    final lower = msg.toLowerCase();
    if (lower.contains('invalid email or password')) {
      return 'Email atau password salah.';
    }
    if (lower.contains('user already exists')) {
      return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
    }
    if (lower.contains('email not verified')) {
      return 'Email belum diverifikasi. Periksa kotak masuk email Anda terlebih dahulu.';
    }
    if (lower.contains('too many')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    return msg;
  }

  /// Menentukan `callbackURL` OAuth aman sesuai platform:
  /// - Android: bridge `/api/auth/mobile/complete` (menghasilkan deep link `jelajahriau://auth/callback?ott=...`).
  /// - Web: origin Flutter Web (`https://jelajahriau.web.id/`).
  String resolveOAuthCallbackUrl({bool? isMobileAppOverride}) {
    final isMobile = isMobileAppOverride ?? !kIsWeb;
    if (isMobile) {
      return '$_normalizedBase/api/auth/mobile/complete';
    }
    final webOrigin = AppConfig.webAppOrigin.endsWith('/')
        ? AppConfig.webAppOrigin
        : '${AppConfig.webAppOrigin}/';
    return webOrigin;
  }

  /// Mengembalikan endpoint bridge inisiasi Google OAuth khusus Android
  /// (`GET /api/auth/mobile/start/google`) agar Android Chrome menerima langsung
  /// header `Set-Cookie: __Secure-better-auth.state` sebelum redirect ke Google.
  Uri buildAndroidGoogleStartUri() {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }
    final parsed = Uri.tryParse(
      '$_normalizedBase/api/auth/mobile/start/google',
    );
    final isLocalHttp = parsed != null &&
        parsed.scheme == 'http' &&
        (parsed.host == '127.0.0.1' || parsed.host == 'localhost');
    if (parsed == null || (parsed.scheme != 'https' && !isLocalHttp)) {
      throw Exception('URL bridge autentikasi Google tidak valid.');
    }
    return parsed;
  }

  /// Memulai alur Google OAuth sesuai platform:
  /// - Android (`!kIsWeb`): langsung membuka `GET /api/auth/mobile/start/google` di Chrome
  ///   agar cookie `__Secure-better-auth.state` tersimpan di browser sebelum redirect ke Google
  ///   (mencegah `state_mismatch` tanpa menonaktifkan proteksi CSRF).
  /// - Flutter Web (`kIsWeb`): memanggil `POST /api/auth/sign-in/social` via `BrowserClient`
  ///   (`withCredentials: true`) dan mengembalikan URL otorisasi Google.
  Future<Uri> initiateGoogleSignIn({
    bool? isMobileAppOverride,
    String? callbackUrlOverride,
  }) async {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }

    final isMobile = isMobileAppOverride ?? !kIsWeb;
    if (isMobile && callbackUrlOverride == null) {
      return buildAndroidGoogleStartUri();
    }

    final callbackUrl = callbackUrlOverride ??
        resolveOAuthCallbackUrl(isMobileAppOverride: isMobileAppOverride);
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();

    try {
      final response = await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/sign-in/social'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{
              'provider': 'google',
              'callbackURL': callbackUrl,
              'disableRedirect': true,
            }),
          )
          .timeout(timeout);

      final decoded = _tryDecodeMap(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final rawUrl = (decoded?['url'] as String?)?.trim() ?? '';
        final parsed = Uri.tryParse(rawUrl);
        if (parsed == null || parsed.scheme != 'https') {
          throw Exception('URL otorisasi Google dari server tidak valid.');
        }
        return parsed;
      }

      throw Exception(
        (decoded?['error'] as String?) ??
            (decoded?['message'] as String?) ??
            'Gagal memulai Google Sign-In (kode ${response.statusCode}).',
      );
    } on TimeoutException {
      throw Exception('Permintaan Google Sign-In melebihi batas waktu.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server autentikasi.');
    } catch (error) {
      if (isNetworkSocketException(error)) {
        throw Exception('Koneksi internet terputus. Periksa jaringan Anda.');
      }
      rethrow;
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Menukar short-lived one-time token (`ott`) dari deep link callback Android
  /// melalui `POST /api/auth/one-time-token/verify` menjadi [AuthSession] aktif.
  Future<AuthSession> exchangeMobileOneTimeToken(String oneTimeToken) async {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }
    final cleanOtt = oneTimeToken.trim();
    if (cleanOtt.isEmpty) {
      throw Exception('Kode autentikasi callback kosong.');
    }

    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final response = await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/one-time-token/verify'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, String>{'token': cleanOtt}),
          )
          .timeout(timeout);

      final decoded = _tryDecodeMap(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded != null) {
        return AuthSession.fromResponse(
          json: decoded,
          headers: response.headers,
        );
      }
      throw Exception('Sesi callback tidak valid atau telah kedaluwarsa.');
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Memeriksa status sesi secara terperinci (membedakan sesi dicabut/kedaluwarsa
  /// vs jaringan offline sementara agar token lokal tidak terhapus saat airplane mode).
  Future<SessionCheckResult> checkSession({String? bearerToken}) async {
    if (_normalizedBase.isEmpty) {
      return const SessionCheckResult(status: SessionCheckStatus.unreachable);
    }

    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final headers = <String, String>{'Accept': 'application/json'};
      final cleanToken = bearerToken?.trim() ?? '';
      if (cleanToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $cleanToken';
      }

      final response = await client
          .get(
            Uri.parse('$_normalizedBase/api/auth/get-session'),
            headers: headers,
          )
          .timeout(timeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        return const SessionCheckResult(
          status: SessionCheckStatus.invalidOrRevoked,
        );
      }
      if (response.statusCode != 200) {
        return const SessionCheckResult(status: SessionCheckStatus.unreachable);
      }
      final trimmedBody = response.body.trim();
      if (trimmedBody == 'null') {
        return const SessionCheckResult(
          status: SessionCheckStatus.invalidOrRevoked,
        );
      }
      final decoded = _tryDecodeMap(trimmedBody);
      if (decoded == null) {
        // Respons HTTP 200 kosong/non-JSON (mis. captive portal Wi-Fi atau proxy
        // rusak) tidak boleh menghapus signed token lokal yang masih sah.
        return const SessionCheckResult(status: SessionCheckStatus.unreachable);
      }
      final rawUser = decoded['user'];
      if (rawUser == null) {
        return const SessionCheckResult(
          status: SessionCheckStatus.invalidOrRevoked,
        );
      }
      if (rawUser is! Map<String, dynamic>) {
        return const SessionCheckResult(status: SessionCheckStatus.unreachable);
      }
      final parsed = AuthSession.fromResponse(
        json: decoded,
        headers: response.headers,
      );
      // Kontrak Better Auth 1.7.x (`bearer({ requireSignature: true })`):
      // `GET /api/auth/get-session` dalam jendela `< updateAge` (24 jam) mengembalikan
      // `body.session.token` mentah (unsigned) TANPA header `set-auth-token`.
      // Hanya perbarui token jika server mengirim header `set-auth-token` bertanda tangan
      // yang sah; jangan pernah menimpa signed bearer token lama dengan token body unsigned.
      final refreshedHeaderToken = AuthSession.extractSetAuthToken(
        response.headers,
      );
      final resolvedToken =
          AuthSession.isSignedBearerToken(refreshedHeaderToken)
              ? refreshedHeaderToken
              : (cleanToken.isNotEmpty ? cleanToken : '');
      final resolved = AuthSession(
        token: resolvedToken,
        userId: parsed.userId,
        email: parsed.email,
        displayName: parsed.displayName,
        emailVerified: parsed.emailVerified,
      );
      return SessionCheckResult(
        status: SessionCheckStatus.valid,
        session: resolved,
      );
    } catch (_) {
      return const SessionCheckResult(status: SessionCheckStatus.unreachable);
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Memeriksa & memulihkan sesi aktif melalui `GET /api/auth/get-session`
  /// (memakai Bearer token di Android atau HttpOnly cookie di Web).
  Future<AuthSession?> getSession({String? bearerToken}) async {
    final result = await checkSession(bearerToken: bearerToken);
    return result.session;
  }

  /// Login menggunakan email dan password ke `/api/auth/sign-in/email`.
  Future<AuthSession> signInEmailPassword({
    required String email,
    required String password,
  }) async {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }

    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final response = await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/sign-in/email'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{
              'email': email.trim().toLowerCase(),
              'password': password,
            }),
          )
          .timeout(timeout);

      final decoded = _tryDecodeMap(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          throw Exception('Respons autentikasi tidak valid.');
        }
        return AuthSession.fromResponse(
          json: decoded,
          headers: response.headers,
        );
      }

      if (response.statusCode == 401 || response.statusCode == 400) {
        throw Exception(
          _localizeAuthError(
            decoded?['message'] as String?,
            'Email atau password salah.',
          ),
        );
      }
      if (response.statusCode == 403) {
        throw const EmailNotVerifiedException();
      }
      if (response.statusCode == 429) {
        throw Exception(
          'Terlalu banyak percobaan masuk. Tunggu beberapa saat lalu coba lagi.',
        );
      }

      throw Exception('Gagal masuk ke server (kode ${response.statusCode}).');
    } on TimeoutException {
      throw Exception('Permintaan login melebihi batas waktu. Coba lagi.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server autentikasi.');
    } catch (error) {
      if (isNetworkSocketException(error)) {
        throw Exception('Koneksi internet terputus. Periksa jaringan Anda.');
      }
      rethrow;
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Registrasi akun baru ke `/api/auth/sign-up/email`.
  Future<RegisterResult> signUpEmailPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }

    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final response = await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/sign-up/email'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{
              'name': name.trim(),
              'email': email.trim().toLowerCase(),
              'password': password,
              'callbackURL': _webOriginWithSlash,
            }),
          )
          .timeout(timeout);

      final decoded = _tryDecodeMap(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final user = (decoded?['user'] as Map<String, dynamic>?) ?? decoded;
        final verified = user?['emailVerified'] == true;
        final hasActiveToken =
            (decoded?['token'] as String?)?.trim().isNotEmpty == true;
        final requiresVerification = !verified && !hasActiveToken;
        return RegisterResult(
          email: email.trim().toLowerCase(),
          requiresEmailVerification: requiresVerification,
          message: requiresVerification
              ? 'Pendaftaran berhasil. Periksa email Anda untuk verifikasi akun.'
              : 'Pendaftaran berhasil. Silakan masuk.',
        );
      }

      throw Exception(
        _localizeAuthError(
          decoded?['message'] as String?,
          'Gagal mendaftarkan akun (kode ${response.statusCode}).',
        ),
      );
    } on TimeoutException {
      throw Exception('Permintaan pendaftaran melebihi batas waktu.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server pendaftaran.');
    } catch (error) {
      if (isNetworkSocketException(error)) {
        throw Exception('Koneksi internet terputus. Periksa jaringan Anda.');
      }
      rethrow;
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Meminta pengiriman ulang email verifikasi melalui Better Auth
  /// (`/api/auth/send-verification-email`) dengan `callbackURL` ke origin aplikasi Web.
  Future<void> sendVerificationEmail({required String email}) async {
    if (_normalizedBase.isEmpty) {
      throw Exception('API_BASE_URL belum dikonfigurasi.');
    }
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      throw Exception('Alamat email wajib diisi.');
    }

    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final response = await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/send-verification-email'),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, dynamic>{
              'email': cleanEmail,
              'callbackURL': _webOriginWithSlash,
            }),
          )
          .timeout(timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }
      final decoded = _tryDecodeMap(response.body);
      throw Exception(
        _localizeAuthError(
          decoded?['message'] as String?,
          'Gagal mengirim ulang email verifikasi (kode ${response.statusCode}).',
        ),
      );
    } on TimeoutException {
      throw Exception('Permintaan kirim ulang verifikasi melebihi batas waktu.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server autentikasi.');
    } catch (error) {
      if (isNetworkSocketException(error)) {
        throw Exception('Koneksi internet terputus. Periksa jaringan Anda.');
      }
      rethrow;
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Mencabut sesi aktif pada backend Better Auth (`/api/auth/sign-out`).
  /// Mengirim Bearer token pada Android atau HttpOnly cookie pada Web.
  Future<void> signOut({String? token}) async {
    if (_normalizedBase.isEmpty) return;
    final ownsClient = _injectedClient == null;
    final client = _injectedClient ?? createPlatformHttpClient();
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final cleanToken = token?.trim() ?? '';
      if (cleanToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $cleanToken';
      }
      await client
          .post(
            Uri.parse('$_normalizedBase/api/auth/sign-out'),
            headers: headers,
            body: '{}',
          )
          .timeout(timeout);
    } catch (_) {
      // Logout lokal tetap dilanjutkan walau perangkat sedang offline.
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  Map<String, dynamic>? _tryDecodeMap(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Abaikan respons non-JSON.
    }
    return null;
  }
}
