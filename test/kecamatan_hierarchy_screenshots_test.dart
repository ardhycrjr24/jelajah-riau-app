// test/kecamatan_hierarchy_screenshots_test.dart
// Menangkap bukti visual section "Kecamatan di Wilayah Ini" pada halaman Detail
// Kabupaten/Kota dan halaman Detail Kecamatan untuk 5 viewport:
// 390 (Mobile), 768 (Tablet), 1366, 1440, 1920 (Desktop).
//
// Jalankan:
//   flutter test --dart-define=CAPTURE_KECAMATAN_HIERARCHY=true \
//     test/kecamatan_hierarchy_screenshots_test.dart
//
// Tile peta memakai provider 1x1 transparan agar deterministik tanpa jaringan.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kecamatan_data.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/kecamatan_detail_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

const bool _capture = bool.fromEnvironment('CAPTURE_KECAMATAN_HIERARCHY');

class _TransparentTileProvider extends TileProvider {
  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_png);
  }
}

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
  ]);
  await loadFamily('MaterialIcons', [
    '${fontsDir.path}/MaterialIcons-Regular.otf',
  ]);
}

CuacaService _mockCuaca() {
  return CuacaService(
    apiKey: 'DUMMY_TEST_KEY',
    client: MockClient((request) async {
      return http.Response(
        '{"weather":[{"description":"awan tersebar","icon":"03d"}],'
        '"main":{"temp":29.4,"humidity":78},"wind":{"speed":2.1}}',
        200,
      );
    }),
  );
}

Widget _wrap(Widget child) {
  return ChangeNotifierProvider<FavoritProvider>(
    create: (_) => FavoritProvider(storage: FakeFavoritStorage())..muat(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: child,
    ),
  );
}

Future<void> _save(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

void main() {
  const viewports = <({String nama, double width, double height})>[
    (nama: 'mobile-390', width: 390, height: 844),
    (nama: 'tablet-768', width: 768, height: 1024),
    (nama: 'laptop-1366', width: 1366, height: 900),
    (nama: 'desktop-1440', width: 1440, height: 900),
    (nama: 'desktop-1920', width: 1920, height: 1080),
  ];

  testWidgets('Tangkap screenshot hierarki kecamatan (5 viewport)', (
    tester,
  ) async {
    if (!_capture) return;

    await tester.runAsync(_loadAllFonts);
    final dumai = daftarKabKota.firstWhere((item) => item.id == 2);
    final dumaiBarat = daftarKecamatanRiau.firstWhere(
      (item) => item.kodeWilayah == '14.72.01',
    );

    for (final viewport in viewports) {
      tester.view.physicalSize = Size(viewport.width, viewport.height);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Detail Kabupaten/Kota — section kecamatan
      final boundaryDetail = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryDetail,
          child: _wrap(
            DetailScreen(
              kabKota: dumai,
              cuacaService: _mockCuaca(),
              mapTileProvider: _TransparentTileProvider(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(
        find.byKey(const Key('kecamatan_wilayah_section')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      if (viewport.width < 600) {
        // Mobile memakai bilah atas sticky; geser konten ke bawah agar judul
        // section tidak tertutup bilah tersebut.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 120),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }

      await _save(
        tester,
        boundaryDetail,
        'docs/testing/kecamatan-hierarchy/screenshots/'
        'detail-${viewport.nama}-section-kecamatan.png',
      );

      // 2. Detail Kecamatan
      final boundaryKecamatan = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKecamatan,
          child: _wrap(
            KecamatanDetailScreen(
              kecamatan: dumaiBarat,
              tileProvider: _TransparentTileProvider(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await _save(
        tester,
        boundaryKecamatan,
        'docs/testing/kecamatan-hierarchy/screenshots/'
        'kecamatan-${viewport.nama}-detail.png',
      );
    }
  });
}
