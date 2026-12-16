// lib/utils/responsive_layout.dart
// Utilitas breakpoint & strategi adaptive layout Jelajah Riau V4.
// Membedakan pengalaman Mobile App (< 600), Tablet (600-1023),
// Laptop/Desktop (1024-1599), dan Desktop Besar (>= 1600) berdasarkan ruang tersedia.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Kelas ukuran layar utama untuk pemilihan pengalaman antarmuka adaptif.
enum ViewportClass {
  /// Ponsel Android & Mobile Web (`< 600 px`).
  mobile,

  /// Tablet & jendela browser sedang (`600 px – 1023 px`).
  tablet,

  /// Laptop & Desktop browser (`>= 1024 px`).
  desktop,
}

/// Konstanta breakpoint dan helper tata letak adaptif berbasis ruang tersedia.
abstract final class ResponsiveLayout {
  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 1024.0;
  static const double largeDesktopBreakpoint = 1600.0;

  static const double desktopMaxContentWidth = 1280.0;
  static const double largeDesktopMaxContentWidth = 1440.0;
  static const double tabletMaxContentWidth = 920.0;
  static const double navigationRailWidth = 88.0;

  /// Menentukan [ViewportClass] dari lebar layar aktual.
  static ViewportClass fromWidth(double width) {
    if (width >= desktopBreakpoint) return ViewportClass.desktop;
    if (width >= tabletBreakpoint) return ViewportClass.tablet;
    return ViewportClass.mobile;
  }

  /// Menentukan [ViewportClass] dari ukuran layar aktual (lebar & tinggi).
  /// Pada Flutter Web, breakpoint mengikuti lebar secara ketat (`600` / `1024`).
  /// Pada non-Web, viewport pendek `800×600` (mis. test harness Android default)
  /// tetap menggunakan pola ponsel agar navigasi Material 3 `NavigationBar` terjaga.
  static ViewportClass fromSize(Size size) {
    if (size.width >= desktopBreakpoint) return ViewportClass.desktop;
    if (size.width >= tabletBreakpoint &&
        (kIsWeb || size.height >= 660 || size.width >= 900)) {
      return ViewportClass.tablet;
    }
    return ViewportClass.mobile;
  }

  /// Menentukan [ViewportClass] dari [BuildContext] aktif.
  static ViewportClass of(BuildContext context) {
    return fromSize(MediaQuery.sizeOf(context));
  }

  static bool isDesktop(BuildContext context) =>
      of(context) == ViewportClass.desktop;

  static bool isLargeDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= largeDesktopBreakpoint;

  static bool isTablet(BuildContext context) =>
      of(context) == ViewportClass.tablet;

  static bool isMobile(BuildContext context) =>
      of(context) == ViewportClass.mobile;

  /// Lebar maksimum konten editorial yang proporsional terhadap ruang layar:
  /// - Mobile: penuh
  /// - Tablet: 920 px
  /// - Laptop/Desktop (1024–1599 px): 1280 px
  /// - Desktop besar (>= 1600 px, mis. 1920×1080): 1440 px
  static double contentMaxWidthFor(double availableWidth) {
    if (availableWidth >= largeDesktopBreakpoint) {
      return largeDesktopMaxContentWidth;
    }
    if (availableWidth >= desktopBreakpoint) {
      return desktopMaxContentWidth;
    }
    if (availableWidth >= tabletBreakpoint) {
      return tabletMaxContentWidth;
    }
    return double.infinity;
  }

  /// Padding horizontal adaptif sesuai ruang yang tersedia.
  static double horizontalPaddingFor(double availableWidth) {
    if (availableWidth >= largeDesktopBreakpoint) return 48.0;
    if (availableWidth >= desktopBreakpoint) return 32.0;
    if (availableWidth >= tabletBreakpoint) return 24.0;
    return 20.0;
  }

  /// Jumlah kolom grid destinasi yang alami berdasarkan lebar area konten aktual:
  /// - Mobile (< 600 px): 1 kolom
  /// - Tablet (600–1023 px): 2 kolom
  /// - Laptop/Desktop (1024–1599 px): 3 kolom
  /// - Desktop besar (>= 1600 px): 4 kolom
  static int gridColumnsForWidth(double availableWidth) {
    if (availableWidth >= 1360) return 4;
    if (availableWidth >= 900) return 3;
    if (availableWidth >= 540) return 2;
    return 1;
  }
}
