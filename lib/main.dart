// lib/main.dart
// Titik masuk utama aplikasi Jelajah Riau (tahap P11: Fitur Native, SQLite, & Provider).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/db_helper.dart';
import 'providers/favorit_provider.dart';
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
        home: showSplash ? const SplashScreen() : const LoginScreen(),
      ),
    );
  }
}
