// test/p12_screenshots_test.dart
// Menangkap screenshot aktual tampilan Flutter P12 pada viewport Android (412x917 @ 2x)
// menggunakan MockClient (tanpa API key asli).
// Jalankan dengan:
//   flutter test --dart-define=CAPTURE_P12_SCREENSHOTS=true test/p12_screenshots_test.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _captureEnabled = bool.fromEnvironment('CAPTURE_P12_SCREENSHOTS');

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

Widget _wrapDetail({
  required GlobalKey boundaryKey,
  required FavoritProvider provider,
  required DetailScreen child,
}) {
  final colorScheme = ColorScheme.fromSeed(seedColor: Colors.teal);
  return RepaintBoundary(
    key: boundaryKey,
    child: ChangeNotifierProvider<FavoritProvider>.value(
      value: provider,
      child: MaterialApp(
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
        home: child,
      ),
    ),
  );
}

void main() {
  testWidgets(
    'Tangkap 4 screenshot bukti P12 (Sukses Pekanbaru, Loading Siak, Error Meranti, Tanpa API Key)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(824, 1834);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.runAsync(_loadMaterialFonts);

        final provider = FavoritProvider(
          storage: FakeFavoritStorage(initialIds: {1}),
        );
        await provider.muat();
        addTearDown(provider.dispose);

        final pekanbaru = daftarKabKota.firstWhere(
          (item) => item.nama == 'Pekanbaru',
        );
        final siak = daftarKabKota.firstWhere((item) => item.nama == 'Siak');
        final meranti = daftarKabKota.firstWhere(
          (item) => item.nama == 'Kepulauan Meranti',
        );

        // 1. Detail Pekanbaru — CuacaCard Sukses
        final successClient = MockClient(
          (_) async => http.Response(
            jsonEncode({
              'weather': [
                {'description': 'awan tersebar', 'icon': '03d'},
              ],
              'main': {'temp': 29.4, 'humidity': 78},
              'wind': {'speed': 2.1},
              'name': 'Pekanbaru',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        );
        addTearDown(successClient.close);

        final keySukses = GlobalKey();
        await tester.pumpWidget(
          _wrapDetail(
            boundaryKey: keySukses,
            provider: provider,
            child: DetailScreen(
              kabKota: pekanbaru,
              cuacaService: CuacaService(
                client: successClient,
                apiKey: 'MOCK_ONLY_NO_SECRET',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('29°C'), findsOneWidget);
        expect(find.text('Awan tersebar'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            keySukses,
            'docs/testing/P12/screenshots/p12-01-detail-pekanbaru-cuaca-sukses.png',
          );
        }

        // 2. Detail Siak — CuacaCard Loading
        final loadingCompleter = Completer<http.Response>();
        final loadingClient = MockClient((_) => loadingCompleter.future);
        addTearDown(loadingClient.close);

        final keyLoading = GlobalKey();
        await tester.pumpWidget(
          _wrapDetail(
            boundaryKey: keyLoading,
            provider: provider,
            child: DetailScreen(
              kabKota: siak,
              cuacaService: CuacaService(
                client: loadingClient,
                apiKey: 'MOCK_ONLY_NO_SECRET',
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Memuat data cuaca terkini...'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            keyLoading,
            'docs/testing/P12/screenshots/p12-02-detail-siak-cuaca-loading.png',
          );
        }
        // Selesaikan respons agar timer timeout 10 detik tidak tertunda di akhir test
        loadingCompleter.complete(http.Response('{}', 500));
        await tester.pumpAndSettle();

        // 3. Detail Kepulauan Meranti — CuacaCard Error Jaringan + Coba lagi
        final errorClient = MockClient(
          (_) async => throw const SocketException('Network is unreachable'),
        );
        addTearDown(errorClient.close);

        final keyError = GlobalKey();
        await tester.pumpWidget(
          _wrapDetail(
            boundaryKey: keyError,
            provider: provider,
            child: DetailScreen(
              kabKota: meranti,
              cuacaService: CuacaService(
                client: errorClient,
                apiKey: 'MOCK_ONLY_NO_SECRET',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gagal memuat cuaca'), findsOneWidget);
        expect(find.text('Coba lagi'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            keyError,
            'docs/testing/P12/screenshots/p12-03-detail-meranti-cuaca-error.png',
          );
        }

        // 4. Detail Pekanbaru — Tanpa API Key ("API key belum diatur")
        final keyNoApi = GlobalKey();
        await tester.pumpWidget(
          _wrapDetail(
            boundaryKey: keyNoApi,
            provider: provider,
            child: DetailScreen(
              kabKota: pekanbaru,
              cuacaService: const CuacaService(apiKey: ''),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('API key belum diatur'), findsOneWidget);
        if (_captureEnabled) {
          await _saveScreenshot(
            tester,
            keyNoApi,
            'docs/testing/P12/screenshots/p12-04-detail-tanpa-apikey.png',
          );
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
