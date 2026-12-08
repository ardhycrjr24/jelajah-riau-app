// lib/main.dart
// Titik masuk utama aplikasi Jelajah Riau (tahap P9: Login, Registrasi, Daftar, & Detail).

import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  runApp(const JelajahRiauApp());
}

/// Widget akar aplikasi Jelajah Riau dengan tema Material 3 berbasis `Colors.teal`.
class JelajahRiauApp extends StatelessWidget {
  const JelajahRiauApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.teal);

    return MaterialApp(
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
    );
  }
}
