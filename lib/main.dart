// lib/main.dart
// Titik masuk utama aplikasi Jelajah Riau (tahap P11: Fitur Native, SQLite, & Provider).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/db_helper.dart';
import 'providers/favorit_provider.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const JelajahRiauApp());
}

/// Widget akar aplikasi Jelajah Riau dengan tema Material 3 berbasis `Colors.teal`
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
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.teal);

    return ChangeNotifierProvider<FavoritProvider>(
      lazy: false,
      create: (_) => FavoritProvider(storage: favoritStorage)..muat(),
      child: MaterialApp(
        title: 'Jelajah Riau',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          scaffoldBackgroundColor: colorScheme.surface,
          appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
