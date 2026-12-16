// lib/config/app_config.dart
// Konfigurasi runtime aplikasi Jelajah Riau berbasis `--dart-define`.
// Menjamin tidak ada secret di source code dan menonaktifkan autentikasi dummy pada produksi.

/// Konfigurasi lingkungan aplikasi Jelajah Riau.
abstract final class AppConfig {
  /// Base URL backend Cloudflare Workers (mis. `https://api.jelajahriau.web.id`).
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Lingkungan aplikasi (`development` | `production`).
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Origin aplikasi Web untuk callback OAuth (mis. `https://jelajahriau.web.id`).
  static const String webAppOrigin = String.fromEnvironment(
    'WEB_APP_ORIGIN',
    defaultValue: 'https://jelajahriau.web.id',
  );

  /// `true` jika aplikasi berjalan dalam mode produksi (`APP_ENV=production`).
  static const bool isProduction =
      appEnv == 'production' || appEnv == 'PRODUCTION';

  /// `true` jika endpoint backend API dikonfigurasi saat compile-time.
  static const bool isBackendConfigured = apiBaseUrl != '';

  /// Autentikasi dummy P9 hanya diizinkan pada mode pengembangan/uji akademik lokal
  /// (compile-time constant agar kode dummy ter-tree-shake saat build produksi!).
  static const bool allowDummyAuth = !isProduction && !isBackendConfigured;
}
