// lib/widgets/jelajah_crest.dart
// Logo kapal layar Melayu bersama untuk Splash Screen V2.1 dan LoginScreen.

import 'package:flutter/material.dart';

/// Menampilkan satu aset logo kapal layar Melayu V2.1 yang dipakai bersama
/// oleh Splash Screen dan LoginScreen, sehingga tidak ada dua versi logo.
class JelajahCrest extends StatelessWidget {
  const JelajahCrest({super.key, required this.size});

  /// Satu-satunya aset logo kapal layar Jelajah Riau.
  static const String assetPath = 'assets/images/splash-crest.png';

  /// Ukuran sisi kotak logo dalam satuan logis.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Logo kapal layar Jelajah Riau',
    );
  }
}
