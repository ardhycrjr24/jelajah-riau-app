// test/p8_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P8 pada viewport Android (412x917 @ 2x).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P08_SCREENSHOTS=true test/p8_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment('CAPTURE_P08_SCREENSHOTS');

/// Mencari direktori `material_fonts` bawaan SDK Flutter yang aktif.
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
    if (dir.existsSync()) {
      return dir;
    }
  }
  return null;
}

/// Memuat font sistem Android (`Roboto` & `MaterialIcons`) agar screenshot
/// merender teks dan ikon asli, bukan kotak placeholder bawaan test harness.
Future<void> _loadMaterialFonts() async {
  final fontsDir = _findFlutterMaterialFontsDir();
  if (fontsDir == null) return;

  final robotoLoader = FontLoader('Roboto');
  const robotoFiles = [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Light.ttf',
  ];
  for (final fileName in robotoFiles) {
    final file = File('${fontsDir.path}/$fileName');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      robotoLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
  }
  await robotoLoader.load();

  final iconsFile = File('${fontsDir.path}/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final iconsLoader = FontLoader('MaterialIcons');
    final bytes = await iconsFile.readAsBytes();
    iconsLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    await iconsLoader.load();
  }
}

/// Menyimpan frame `RepaintBoundary` ke file PNG resolusi 2x.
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
    'Tangkap 4 screenshot bukti P8 (Daftar, Detail, Pencarian kam, Kosong xyz)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(824, 1834);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.runAsync(_loadMaterialFonts);

        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          ),
        );
        await tester.pumpAndSettle();

        // Masuk melalui LoginScreen agar masuk ke DaftarScreen secara utuh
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

        // 1. Layar Daftar (12 kabupaten/kota)
        expect(find.text('Jelajah Riau'), findsOneWidget);
        expect(find.text('12 Wilayah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/screenshots/p08-01-daftar.png',
          );
        }

        // 2. Layar Detail (Bengkalis)
        final daftarScrollable = find.descendant(
          of: find.descendant(
            of: find.byType(DaftarScreen),
            matching: find.byType(ListView),
          ),
          matching: find.byType(Scrollable),
        );
        final bengkalisItem = find.byKey(const Key('koridor_item_3'));
        await tester.scrollUntilVisible(
          bengkalisItem,
          240,
          scrollable: daftarScrollable,
          maxScrolls: 20,
        );
        await tester.pumpAndSettle();
        await tester.tap(bengkalisItem);
        await tester.pumpAndSettle();
        expect(find.text('Kabupaten Bengkalis'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/screenshots/p08-02-detail-bengkalis.png',
          );
        }

        // Kembali ke Layar Daftar
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 3. Pencarian "kam" (hanya Kampar)
        await tester.enterText(find.byType(TextField), 'kam');
        await tester.pumpAndSettle();
        expect(find.text('Kampar'), findsOneWidget);
        expect(find.text('1 Wilayah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/screenshots/p08-03-pencarian-kam.png',
          );
        }

        // 4. Pencarian "xyz" (empty state "Tidak ditemukan")
        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pumpAndSettle();
        expect(find.text('Tidak ditemukan'), findsOneWidget);
        expect(find.text('0 Wilayah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P08/screenshots/p08-04-pencarian-kosong-xyz.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
