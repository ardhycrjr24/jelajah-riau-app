// lib/theme/app_theme.dart
// Token warna, tipografi lokal OFL, dan ThemeData Material 3 Jelajah Riau V2.1
// (Premium Tourism Editorial — Melayu Lancang Kuning).

import 'package:flutter/material.dart';

/// Kumpulan token warna resmi Jelajah Riau V2.1 sesuai `DESIGN_SYSTEM.md`
/// dan revisi final `MILESTONE_4.md` (`rev4`).
class AppColors {
  AppColors._();

  /// Identitas utama Material 3 (identik dengan `ColorScheme.fromSeed(Colors.teal)`).
  static const Color materialTeal = Color(0xFF006A60);

  /// Aksen budaya Melayu Riau.
  static const Color riauForest = Color(0xFF245447);
  static const Color lancangGold = Color(0xFFC49A3A);
  static const Color melayuMaroon = Color(0xFF7A263A);

  /// Permukaan hangat editorial.
  static const Color gading = Color(0xFFF5F0E5);
  static const Color cardSurface = Color(0xFFFCFBF7);
  static const Color cardAltSurface = Color(0xFFFBF7EE);
  static const Color navBarSurface = Color(0xFFEFE9DC);
  static const Color emptyPillSurface = Color(0xFFE6E0D3);

  /// Pil & kontainer tonal teal (kontras AAA 7.2:1).
  static const Color tealContainer = Color(0xFFD4E8E2);
  static const Color onTealContainer = Color(0xFF005048);

  /// Tinta & batas garis tipis.
  static const Color charcoal = Color(0xFF172722);
  static const Color secondaryInk = Color(0xFF4A5D56);

  /// Warna kredit pengembang footer M4 `rev4` (kontras terukur 4.63:1 AA pada `#F5F0E5`).
  static const Color developerCreditInk = Color(0xFF626F67);

  static const Color hairline = Color(0xFFDDD5C6);
  static const Color semanticError = Color(0xFFBA1A1A);
}

/// Token warna resmi Jelajah Riau V4 — Concept B (*Modern Cultural Atlas*)
/// sesuai `docs/design/v4-hybrid-melayu/DESIGN_SYSTEM.md` dan
/// `CONCEPT_B_BUTTON_INTERACTION_REFINEMENT.md` (Halaman 3 & Halaman 5).
///
/// Diterapkan secara eksplisit pada komponen yang didesain ulang (Home, Detail,
/// Cuaca, dan Bottom Navigation) sembari mempertahankan `ColorScheme.fromSeed(Colors.teal)`
/// pada `ThemeData` global sesuai `BRIEF.md`.
class ConceptBColors {
  ConceptBColors._();

  /// Identitas utama — Merah Marun Melayu (7.61:1 pada Ivory, 8.78:1 pada Warm White).
  static const Color maroonMelayu = Color(0xFF8B2028);
  static const Color maroonPressed = Color(0xFF6E181F);
  static const Color maroonLoading = Color(0xFF9B3D44);
  static const Color maroonTint = Color(0xFFF6E6E7);
  static const Color maroonWash = Color(0xFFF5E4E3);
  static const Color maroonUnderline = Color(0xFFC78D91);

  /// Warna pendamping — Hijau Tua Melayu (8.32:1 pada Ivory, 9.60:1 pada Warm White).
  static const Color hijauTua = Color(0xFF174C3C);
  static const Color hijauNavInactive = Color(0xFF34574A);
  static const Color hijauTint = Color(0xFFEEF3F0);
  static const Color hijauPressed = Color(0xFFE3ECE8);

  /// Aksen budaya — Emas Songket (HANYA untuk grafis/frieze/keyline, bukan teks kecil).
  static const Color emasSongket = Color(0xFFD6A84B);

  /// Permukaan dominan — Ivory & Warm White.
  static const Color ivoryBg = Color(0xFFF4EBDD);
  static const Color warmWhite = Color(0xFFFFFCF6);
  static const Color warmSand = Color(0xFFEADECF);

  /// Tinta & garis batas arsitektural.
  static const Color cokelatArang = Color(0xFF332A25);
  static const Color mutedBrownRef = Color(0xFF82766B);

  /// Tinta sekunder WCAG AA (6.06:1 pada Ivory, 6.99:1 pada Warm White).
  static const Color mutedBrownInkAA = Color(0xFF62564D);
  static const Color hairlineRule = Color(0xFFD4C5B1);
  static const Color pressedBorder = Color(0xFFBFA98E);

  /// State nonaktif & semantik error.
  static const Color disabledFill = Color(0xFFE2D7C6);
  static const Color disabledSurface = Color(0xFFEFE7DA);
  static const Color disabledBorder = Color(0xFFC9BCAA);
  static const Color disabledIcon = Color(0xFF8A7F75);
  static const Color semanticError = Color(0xFF9E2A2B);
}

/// Konstanta geometri kontrol terpadu Concept B (Halaman 5 Refinement).
class ConceptBMetrics {
  ConceptBMetrics._();

  /// Radius tunggal untuk tombol utama, sekunder, icon button, search field, & nav pill.
  static const double controlRadius = 10.0;

  /// Radius bersarang untuk pemicu di dalam kontainer (filter koridor, stempel, wash).
  static const double controlInnerRadius = 6.0;

  /// Target sentuh minimum untuk seluruh kontrol interaktif.
  static const double minTouchTarget = 48.0;

  /// Tinggi standar tombol Primary, Secondary, dan Search Field.
  static const double buttonHeight = 48.0;
}

/// Konfigurasi `ThemeData` Material 3 dan gaya tipografi editorial Jelajah Riau V2.1.
class AppTheme {
  AppTheme._();

  static const String editorialFontFamily = 'Playfair Display';
  static const String uiFontFamily = 'Lato';

  /// Membuat `ThemeData` terang Material 3 dengan seed `Colors.teal` sesuai `BRIEF.md`
  /// serta penyesuaian permukaan hangat V2.1 tanpa mengubah warna `primary` seed.
  static ThemeData get lightTheme {
    final seedScheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    final colorScheme = seedScheme.copyWith(
      surface: AppColors.gading,
      onSurface: AppColors.charcoal,
      onSurfaceVariant: AppColors.secondaryInk,
      surfaceContainerLowest: AppColors.cardSurface,
      surfaceContainerLow: AppColors.cardAltSurface,
      surfaceContainer: AppColors.navBarSurface,
      surfaceContainerHigh: AppColors.emptyPillSurface,
      secondaryContainer: AppColors.tealContainer,
      onSecondaryContainer: AppColors.onTealContainer,
      outlineVariant: AppColors.hairline,
      error: AppColors.semanticError,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.gading,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.gading,
        foregroundColor: AppColors.charcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBarSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.tealContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? AppColors.onTealContainer
                : AppColors.secondaryInk,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
    );
  }

  /// Gaya judul editorial `Playfair Display` yang mudah digunakan ulang.
  static TextStyle editorialTitle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.charcoal,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: editorialFontFamily,
      fontFamilyFallback: const ['Roboto'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Gaya label overline kapital minimal `11 sp` sesuai revisi M4.
  static TextStyle overline({
    Color color = AppColors.riauForest,
    double letterSpacing = 1.0,
  }) {
    return TextStyle(
      fontFamily: uiFontFamily,
      fontFamilyFallback: const ['Roboto'],
      fontSize: 11,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
