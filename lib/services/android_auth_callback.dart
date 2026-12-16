// lib/services/android_auth_callback.dart
// Penerima deep link OAuth Android (`jelajahriau://auth/callback?ott=...`) melalui MethodChannel.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hasil parsing URI deep link callback OAuth Android.
class AndroidOAuthCallbackResult {
  final String? oneTimeToken;
  final String? error;

  const AndroidOAuthCallbackResult({this.oneTimeToken, this.error});

  bool get hasToken => oneTimeToken != null && oneTimeToken!.isNotEmpty;
}

/// Parser & listener deep link OAuth Android (`jelajahriau://auth/callback`).
class AndroidAuthCallbackBridge {
  static const MethodChannel _channel = MethodChannel(
    'id.ac.jelajahriau.jelajah_riau/auth_callback',
  );

  /// Memvalidasi dan mengekstrak parameter `ott` / `error` dari URI callback Android.
  /// Menolak skema atau host lain agar tidak memproses URI tak sah.
  static AndroidOAuthCallbackResult? parseCallbackUri(String rawUri) {
    final uri = Uri.tryParse(rawUri.trim());
    if (uri == null) return null;
    if (uri.scheme != 'jelajahriau' ||
        uri.host != 'auth' ||
        !uri.path.startsWith('/callback')) {
      return null;
    }

    final ott = uri.queryParameters['ott']?.trim();
    final err = uri.queryParameters['error']?.trim();
    if ((ott == null || ott.isEmpty) && (err == null || err.isEmpty)) {
      return null;
    }
    return AndroidOAuthCallbackResult(
      oneTimeToken: (ott == null || ott.isEmpty) ? null : ott,
      error: (err == null || err.isEmpty) ? null : err,
    );
  }

  /// Membaca initial deep link URI jika aplikasi Android dibuka dari callback OAuth.
  static Future<AndroidOAuthCallbackResult?> consumeInitialCallback() async {
    if (kIsWeb) return null;
    if (WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return null;
    }
    try {
      final raw = await _channel.invokeMethod<String>('getInitialUri');
      if (raw == null || raw.isEmpty) return null;
      return parseCallbackUri(raw);
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Mendaftarkan listener untuk callback OAuth saat aplikasi Android sudah berjalan (`onNewIntent`).
  static void registerListener(
    void Function(AndroidOAuthCallbackResult result) onResult,
  ) {
    if (kIsWeb) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onCallbackUri' && call.arguments is String) {
        final parsed = parseCallbackUri(call.arguments as String);
        if (parsed != null) {
          onResult(parsed);
        }
      }
    });
  }

  static void clearListener() {
    if (kIsWeb) return;
    _channel.setMethodCallHandler(null);
  }
}
