// test/p9_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P9 pada viewport Android (412x917 @ 2x).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P09_SCREENSHOTS=true test/p9_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/widgets/jelajah_crest.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment('CAPTURE_P09_SCREENSHOTS');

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

/// Memuat font OFL lokal (`Playfair Display`, `Lato`) serta `Roboto` &
/// `MaterialIcons` agar screenshot test menampilkan tipografi aktual.
Future<void> _loadAllFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final file = File(path);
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
  if (fontsDir == null) return;

  await loadFamily('Roboto', [
    '${fontsDir.path}/Roboto-Regular.ttf',
    '${fontsDir.path}/Roboto-Medium.ttf',
    '${fontsDir.path}/Roboto-Bold.ttf',
    '${fontsDir.path}/Roboto-Light.ttf',
  ]);
  await loadFamily('MaterialIcons', [
    '${fontsDir.path}/MaterialIcons-Regular.otf',
  ]);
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
    'Tangkap 6 screenshot bukti P9 (Login, Loading, Validasi, SnackBar, Registrasi, Error Registrasi)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(824, 1834);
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

        // Precache crest agar logo kapal layar ikut terekam di screenshot.
        await tester.runAsync(() async {
          await precacheImage(
            const AssetImage(JelajahCrest.assetPath),
            boundaryKey.currentContext!,
          );
        });
        await tester.pumpAndSettle();

        // 1. Layar Login (normal terisi akun dummy)
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'admin@jelajahriau.id',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'riau123',
        );
        await tester.pumpAndSettle();
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-01-login.png',
          );
        }

        // 2. Layar Login saat Loading (simulasi 1 detik)
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'salah123',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Memproses...'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-02-login-loading.png',
          );
        }

        // 3. Layar Login setelah gagal (SnackBar "Email atau password salah")
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        expect(find.text('Email atau password salah'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-04-login-snackbar-salah.png',
          );
        }

        // Biarkan durasi SnackBar selesai agar layar validasi bersih
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // 4. Layar Login error validasi (email "budi", password "123")
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'budi',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          '123',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Format email tidak valid'), findsOneWidget);
        expect(find.text('Password minimal 6 karakter'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-03-login-validasi-error.png',
          );
        }

        // 5. Layar Registrasi normal
        await tester.tap(find.byKey(const Key('login_to_register_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('register_nama_field')),
          'Ardiansyah',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'ardi@jelajahriau.id',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'riau123',
        );
        await tester.enterText(
          find.byKey(const Key('register_konfirmasi_field')),
          'riau123',
        );
        await tester.pumpAndSettle();
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-05-registrasi.png',
          );
        }

        // 6. Layar Registrasi validasi error (4 pesan error)
        await tester.enterText(
          find.byKey(const Key('register_nama_field')),
          'Al',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          '',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          '123',
        );
        await tester.enterText(
          find.byKey(const Key('register_konfirmasi_field')),
          'berbeda',
        );
        await tester.ensureVisible(
          find.byKey(const Key('register_submit_btn')),
        );
        await tester.tap(find.byKey(const Key('register_submit_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Nama minimal 3 karakter'), findsOneWidget);
        expect(find.text('Email wajib diisi'), findsOneWidget);
        expect(find.text('Password minimal 6 karakter'), findsOneWidget);
        expect(find.text('Konfirmasi password tidak sama'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            boundaryKey,
            'docs/testing/P09/screenshots/p09-06-registrasi-error.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
