// lib/main.dart
// Titik masuk utama aplikasi Jelajah Riau (tahap P11: Fitur Native, SQLite, & Provider).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/storage_contracts.dart';
import 'providers/favorit_provider.dart';
import 'screens/kecamatan_explorer_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  // Entry point aplikasi memakai Splash V2.1, sedangkan pengujian dan
  // pemanggilan `JelajahRiauApp()` biasa tetap langsung ke LoginScreen.
  runApp(const JelajahRiauApp(showSplash: true));
}

/// Konfigurasi [ScrollBehavior] tingkat aplikasi yang menonaktifkan efek visual
/// overscroll stretch/glow (`StretchingOverscrollIndicator` /
/// `GlowingOverscrollIndicator`) pada Android tanpa mengubah mekanisme gulir,
/// fisika scroll, maupun tata letak widget.
class NoOverscrollScrollBehavior extends MaterialScrollBehavior {
  const NoOverscrollScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Widget akar aplikasi Jelajah Riau dengan tema Material 3 V2.1 berbasis `Colors.teal`
/// serta [FavoritProvider] di atas [MaterialApp] agar status favorit bertahan
/// di seluruh alur navigasi.
class JelajahRiauApp extends StatelessWidget {
  final FavoritStorage? favoritStorage;

  /// Menampilkan Splash V2.1 sebelum LoginScreen. Default `false` agar seluruh
  /// pengujian P8–P12 yang sudah ada tetap memulai alur dari LoginScreen.
  final bool showSplash;

  const JelajahRiauApp({
    super.key,
    this.favoritStorage,
    this.showSplash = false,
  });

  bool _isKecamatanPublicRoute(String? routeName) {
    if (routeName == null || routeName.isEmpty) return false;
    final path = Uri.tryParse(routeName)?.path ?? routeName;
    final normalized = path.endsWith('/') && path.length > 1
        ? path.substring(0, path.length - 1)
        : path;
    return normalized == '/kecamatan' || normalized == '/kecamatan-explorer';
  }

  Widget _resolveEntryWidget(String? routeName) {
    if (_isKecamatanPublicRoute(routeName)) {
      return const KecamatanExplorerScreen();
    }
    return showSplash ? const SplashScreen() : const LoginScreen();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FavoritProvider>(
      lazy: false,
      create: (_) => FavoritProvider(storage: favoritStorage)..muat(),
      child: MaterialApp(
        title: 'Jelajah Riau',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const NoOverscrollScrollBehavior(),
        theme: AppTheme.lightTheme,
        // Menjamin refresh pada subpath Flutter Web (mis. /kecamatan, /jelajah/siak, atau /login)
        // pada Cloudflare Pages SPA langsung merender layar yang tepat tanpa 404/error rute.
        onGenerateInitialRoutes: (String initialRouteName) => <Route<dynamic>>[
          MaterialPageRoute<void>(
            settings: RouteSettings(name: initialRouteName),
            builder: (_) => _resolveEntryWidget(initialRouteName),
          ),
        ],
        onGenerateRoute: (RouteSettings settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => _resolveEntryWidget(settings.name),
        ),
        onUnknownRoute: (RouteSettings settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              showSplash ? const SplashScreen() : const LoginScreen(),
        ),
      ),
    );
  }
}
