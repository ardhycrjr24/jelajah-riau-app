// test/p8_v21_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P8 V2.1 pada viewport Android
// (393 x 852 dp @ 2x = 786 x 1704 px) melalui Flutter Test Renderer
// (BUKAN screenshot emulator Android fisik).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P08_V21_SCREENSHOTS=true test/p8_v21_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/data/kab_kota_photos.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/theme/app_theme.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment(
  'CAPTURE_P08_V21_SCREENSHOTS',
);

/// Mencari direktori `material_fonts` bawaan SDK Flutter aktif.
Directory? _findFlutterMaterialFontsDir() {
  final candidates = <String>[];
  final envRoot = Platform.environment['FLUTTER_ROOT'];
  if (envRoot != null && envRoot.isNotEmpty) {
    candidates.add('$envRoot/bin/cache/artifacts/material_fonts');
  }

  var current = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidates.add('${current.path}/bin/cache/artifacts/material_fonts');
    candidates.add('${current.path}/cache/artifacts/material_fonts');
    candidates.add('${current.path}/artifacts/material_fonts');
    current = current.parent;
  }

  for (final path in candidates) {
    final dir = Directory(path);
    if (dir.existsSync()) return dir;
  }
  return null;
}

/// Memuat font OFL lokal (`Playfair Display`, `Lato`) serta `Roboto` & `MaterialIcons`
/// agar hasil render test menampilkan tipografi dan ikon aktual V2.1.
Future<void> _loadAllFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final file = File(p);
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }

  await loadFamily(AppTheme.editorialFontFamily, const [
    'assets/fonts/PlayfairDisplay-Regular.ttf',
    'assets/fonts/PlayfairDisplay-SemiBold.ttf',
    'assets/fonts/PlayfairDisplay-Bold.ttf',
  ]);

  await loadFamily(AppTheme.uiFontFamily, const [
    'assets/fonts/Lato-Regular.ttf',
    'assets/fonts/Lato-Medium.ttf',
    'assets/fonts/Lato-SemiBold.ttf',
    'assets/fonts/Lato-Bold.ttf',
  ]);

  final fontsDir = _findFlutterMaterialFontsDir();
  if (fontsDir != null) {
    await loadFamily('Roboto', [
      '${fontsDir.path}/Roboto-Regular.ttf',
      '${fontsDir.path}/Roboto-Medium.ttf',
      '${fontsDir.path}/Roboto-Bold.ttf',
    ]);
    await loadFamily('MaterialIcons', [
      '${fontsDir.path}/MaterialIcons-Regular.otf',
    ]);
  }
}

/// Menyimpan frame `RepaintBoundary` ke berkas PNG resolusi 2x (`786 x 1704 px`).
Future<void> _saveScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String relativePath,
) async {
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File(relativePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(byteData!.buffer.asUint8List());
  });
}

void main() {
  testWidgets(
    'Tangkap 6 screenshot bukti P8 V2.1 (Daftar Awal, Akhir Footer, Cari kam, Cari ro, Kosong xyz, Detail Bengkalis)',
    (WidgetTester tester) async {
      // Viewport acuan M4 Android: 393 x 852 dp @ 2x = 786 x 1704 px
      tester.view.physicalSize = const Size(786, 1704);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.runAsync(_loadAllFonts);

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          ),
        );
        await tester.pumpAndSettle();

        // Precache seluruh 12 foto lokal agar render PNG tajam tanpa frame kosong
        await tester.runAsync(() async {
          final ctx = boundaryKey.currentContext!;
          for (final meta in petaFotoKabKota.values) {
            await precacheImage(AssetImage(meta.assetPath), ctx);
          }
        });
        await tester.pumpAndSettle();

        // Masuk via LoginScreen (kontrak P9 tetap utuh) menuju DaftarScreen
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'admin@jelajahriau.id',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'riau123',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // 1. Layar Daftar Awal (Hero Istana Siak + 12 Wilayah)
        expect(find.text('Jelajah Riau'), findsOneWidget);
        expect(find.text('12 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-01-daftar-awal.png',
          );
        }

        // 2. Akhir Direktori (Sticky Header + Footer 3 baris M4 rev4)
        final listScrollable = find.descendant(
          of: find.descendant(
            of: find.byType(DaftarScreen),
            matching: find.byType(ListView),
          ),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('© 2026 · @ardhycrjr24 · Anak Terubuk Dev'),
          300,
          scrollable: listScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('12 Kabupaten & Kota di Riau'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-02-daftar-akhir-footer.png',
          );
        }

        // Gulir kembali ke puncak untuk membuka Detail Bengkalis
        final bengkalisItem = find.byKey(const Key('koridor_item_3'));
        await tester.scrollUntilVisible(
          bengkalisItem,
          -350,
          scrollable: listScrollable,
          maxScrolls: 25,
        );
        await tester.pumpAndSettle();

        // 3. Layar Detail Destinasi (Kabupaten Bengkalis)
        await tester.tap(bengkalisItem);
        await tester.pumpAndSettle();
        expect(find.text('Kabupaten Bengkalis'), findsOneWidget);
        expect(find.text('1.4700, 102.1000'), findsOneWidget);
        expect(find.byKey(const Key('detail_photo_caption')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('detail_photo_caption')),
            matching: find.text('Rumah Tradisional Melayu Bengkalis'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('detail_photo_caption')),
            matching: find.text('T. A. Devonny · CC BY-SA 4.0'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Foto:'), findsNothing);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-06-detail-bengkalis.png',
          );
        }

        // Kembali ke Daftar
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 4. Pencarian "kam" (hanya Kampar)
        await tester.enterText(find.byType(TextField), 'kam');
        await tester.pumpAndSettle();
        expect(find.text('Kampar'), findsOneWidget);
        expect(find.text('1 Wilayah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-03-pencarian-kam.png',
          );
        }

        // 5. Pencarian multi-hasil "ro" (Rokan Hilir & Rokan Hulu)
        await tester.enterText(find.byType(TextField), 'ro');
        await tester.pumpAndSettle();
        expect(find.text('2 Wilayah'), findsOneWidget);
        expect(find.text('Rokan Hilir'), findsOneWidget);
        expect(find.text('Rokan Hulu'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-04-pencarian-ro.png',
          );
        }

        // 6. Pencarian "xyz" (Empty State "Tidak ditemukan")
        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pumpAndSettle();
        expect(find.text('Tidak ditemukan'), findsOneWidget);
        expect(find.text('0 Wilayah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/v2.1/screenshots/p08-v21-05-pencarian-kosong-xyz.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
