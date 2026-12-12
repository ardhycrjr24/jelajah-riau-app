// lib/main.dart
// Titik masuk utama aplikasi Jelajah Riau (tahap P11: Fitur Native, SQLite, & Provider).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/db_helper.dart';
import 'providers/favorit_provider.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const JelajahRiauApp());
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

  const JelajahRiauApp({
    super.key,
    this.favoritStorage,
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
        home: const LoginScreen(),
      ),
    );
  }
}
