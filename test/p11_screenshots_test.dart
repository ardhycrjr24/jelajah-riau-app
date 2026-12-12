// test/p11_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P11 pada viewport Android (412x917 @ 2x).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P11_SCREENSHOTS=true test/p11_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/favorit_screen.dart';
import 'package:jelajah_riau/widgets/kab_kota_card.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment('CAPTURE_P11_SCREENSHOTS');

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
    'Tangkap 4 screenshot bukti P11 (Detail Bengkalis Favorit, Tab Favorit Terisi, Tab Favorit Kosong, Detail Siak Native)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(824, 1834);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.runAsync(_loadMaterialFonts);

        final storage = FakeFavoritStorage();
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: JelajahRiauApp(favoritStorage: storage),
          ),
        );
        await tester.pumpAndSettle();

        // Login ke HomeScreen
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

        final daftarListScrollable = find.descendant(
          of: find.descendant(
            of: find.byType(DaftarScreen),
            matching: find.byType(ListView),
          ),
          matching: find.byType(Scrollable),
        );

        // 1. Detail Bengkalis dengan hati penuh + tombol Wikipedia & Telepon
        final bengkalisItem = find.byKey(const Key('koridor_item_3'));
        await tester.scrollUntilVisible(
          bengkalisItem,
          250,
          scrollable: daftarListScrollable,
          maxScrolls: 20,
        );
        await tester.pumpAndSettle();
        await tester.tap(bengkalisItem);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(find.text('Baca di Wikipedia'), findsOneWidget);
        expect(find.text('Telepon'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P11/screenshots/p11-01-detail-bengkalis-favorit.png',
          );
        }

        // Kembali ke daftar lalu tambahkan Siak dan Kampar (urut sesuai koridor)
        await tester.pageBack();
        await tester.pumpAndSettle();

        final siakItem = find.byKey(const Key('koridor_item_4'));
        await tester.scrollUntilVisible(
          siakItem,
          250,
          scrollable: daftarListScrollable,
          maxScrolls: 20,
        );
        await tester.pumpAndSettle();
        await tester.tap(siakItem);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();

        // 4. Detail Siak (tombol Wikipedia & Telepon untuk Kasus 6 & 7)
        expect(find.text('Kabupaten Siak'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P11/screenshots/p11-04-detail-siak-native.png',
          );
        }

        await tester.pageBack();
        await tester.pumpAndSettle();

        final kamparItem = find.byKey(const Key('koridor_item_5'));
        await tester.scrollUntilVisible(
          kamparItem,
          250,
          scrollable: daftarListScrollable,
          maxScrolls: 20,
        );
        await tester.pumpAndSettle();
        await tester.tap(kamparItem);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 2. Tab Favorit terisi 3 KabKotaCard (Bengkalis, Siak, Kampar)
        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.byType(KabKotaCard),
          ),
          findsNWidgets(3),
        );
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P11/screenshots/p11-02-tab-favorit-terisi.png',
          );
        }

        // 3. Hapus semua favorit dari Detail -> Tab Favorit kembali kosong
        for (var i = 0; i < 3; i++) {
          await tester.tap(
            find
                .descendant(
                  of: find.byType(FavoritScreen),
                  matching: find.byType(KabKotaCard),
                )
                .first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('detail_favorit_btn')));
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        expect(find.text('Belum ada favorit'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P11/screenshots/p11-03-tab-favorit-kosong.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
