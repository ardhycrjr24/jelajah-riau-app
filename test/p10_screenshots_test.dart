// test/p10_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P10 pada viewport Android (412x917 @ 2x).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P10_SCREENSHOTS=true test/p10_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment('CAPTURE_P10_SCREENSHOTS');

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

/// Memuat font sistem Android (`Roboto` & `MaterialIcons`).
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
    'Tangkap 5 screenshot bukti P10 (Tab Jelajah, Tab Favorit, Tab Profil, Edit Profil, Dialog Logout)',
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

        // Masuk ke HomeScreen melalui LoginScreen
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

        // 1. Tab Jelajah (HomeScreen + NavigationBar M3)
        expect(find.text('Jelajah Riau'), findsOneWidget);
        expect(find.byType(NavigationBar), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P10/screenshots/p10-01-tab-jelajah.png',
          );
        }

        // 2. Tab Favorit
        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();
        expect(find.text('Belum ada favorit'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P10/screenshots/p10-02-tab-favorit.png',
          );
        }

        // 3. Tab Profil
        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        expect(find.text('admin'), findsOneWidget);
        expect(find.text('admin@jelajahriau.id'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P10/screenshots/p10-03-tab-profil.png',
          );
        }

        // 4. Layar Edit Profil
        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Ardiansyah',
        );
        await tester.pumpAndSettle();
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P10/screenshots/p10-04-edit-profil.png',
          );
        }

        // Simpan lalu tampilkan Dialog Konfirmasi Logout pada Tab Profil
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Ardiansyah'), findsOneWidget);

        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Keluar dari akun?'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P10/screenshots/p10-05-profil-dialog-logout.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
