// test/peta_lokasi_test.dart
// Pengujian widget fitur Peta Interaktif OpenStreetMap (LokasiPetaCard & DetailScreen).
// Memakai TileProvider tiruan berbasis PNG 1x1 in-memory sehingga 100% stabil,
// cepat, dapat direproduksi, dan tidak bergantung pada koneksi internet maupun server OSM live.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/models/kab_kota.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/widgets/lokasi_peta_card.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'helpers/fake_favorit_storage.dart';

late ui.Image _sharedTestTileImage;

/// ImageProvider terkontrol untuk menguji loading (Completer), sukses, dan error tile
/// secara 100% deterministik di zona fake-async Dart VM tanpa I/O jaringan.
class _ControlledTileImageProvider
    extends ImageProvider<_ControlledTileImageProvider> {
  final int id;
  final bool shouldFail;
  final Completer<void>? gate;

  const _ControlledTileImageProvider({
    required this.id,
    required this.shouldFail,
    this.gate,
  });

  @override
  Future<_ControlledTileImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<_ControlledTileImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _ControlledTileImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(_resolveImageInfo());
  }

  Future<ImageInfo> _resolveImageInfo() async {
    if (gate != null && !gate!.isCompleted) {
      await gate!.future;
    }
    if (shouldFail) {
      throw Exception('Simulasi kegagalan tile peta');
    }
    return ImageInfo(image: _sharedTestTileImage.clone(), scale: 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is _ControlledTileImageProvider &&
      other.id == id &&
      other.shouldFail == shouldFail &&
      other.gate == gate;

  @override
  int get hashCode => Object.hash(id, shouldFail, gate);
}

/// TileProvider offline yang sepenuhnya dapat dikontrol pada test Dart VM.
class _FakeMapTileProvider extends TileProvider {
  bool shouldFail;
  Completer<void>? gate;
  int _counter = 0;

  _FakeMapTileProvider({this.shouldFail = false, this.gate});

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    _counter++;
    return _ControlledTileImageProvider(
      id: _counter,
      shouldFail: shouldFail,
      gate: gate,
    );
  }
}

CuacaService _mockCuacaService() {
  final client = MockClient((_) async {
    return http.Response(
      jsonEncode({
        'main': {'temp': 29.0, 'humidity': 78},
        'weather': [
          {'description': 'awan tersebar', 'icon': '03d'},
        ],
        'wind': {'speed': 2.1},
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return CuacaService(client: client, apiKey: 'dummy_map_test_key');
}

Widget _wrapDetail({
  required FavoritProvider favoritProvider,
  required Widget child,
}) {
  return ChangeNotifierProvider<FavoritProvider>.value(
    value: favoritProvider,
    child: MaterialApp(theme: AppTheme.lightTheme, home: child),
  );
}

void main() {
  setUpAll(() async {
    _sharedTestTileImage = await createTestImage(width: 2, height: 2);
  });

  tearDownAll(() {
    _sharedTestTileImage.dispose();
  });

  group('Fitur Peta Interaktif OpenStreetMap — DetailScreen & LokasiPetaCard', () {
    testWidgets(
      'PM-01 & PM-02 & PM-03: Marker, pusat peta, zoom in/out, nama wilayah, koordinat 4 desimal, dan atribusi OSM sesuai objek KabKota',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final bengkalis = daftarKabKota.firstWhere((e) => e.id == 3);
        final mapController = MapController();
        addTearDown(mapController.dispose);
        final tileProvider = _FakeMapTileProvider();

        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: bengkalis,
              cuacaService: _mockCuacaService(),
              mapTileProvider: tileProvider,
              mapController: mapController,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Nama kabupaten/kota dan koordinat max 4 desimal tampil
        expect(find.byKey(const Key('lokasi_peta_card')), findsOneWidget);
        expect(find.text('Lokasi Kabupaten Bengkalis'), findsOneWidget);
        expect(find.text('Lat 1.4700'), findsOneWidget);
        expect(find.text('Lon 102.1000'), findsOneWidget);

        // 2. Atribusi wajib OpenStreetMap tampil dan TileLayer memakai template + User-Agent resmi
        expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
        final tileLayer = tester.widget<TileLayer>(find.byType(TileLayer));
        expect(tileLayer.urlTemplate, LokasiPetaCard.osmTileUrlTemplate);
        expect(
          tileLayer.tileProvider.headers['User-Agent'],
          contains('id.ac.jelajahriau.jelajah_riau'),
        );

        // 3. Pusat peta dan marker memakai koordinat exact KabKota.lat & KabKota.lon
        final flutterMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
        expect(
          flutterMap.options.initialCenter,
          LatLng(bengkalis.lat, bengkalis.lon),
        );
        expect(
          mapController.camera.center.latitude,
          closeTo(bengkalis.lat, 0.0001),
        );
        expect(
          mapController.camera.center.longitude,
          closeTo(bengkalis.lon, 0.0001),
        );

        final markerLayer = tester.widget<MarkerLayer>(
          find.byType(MarkerLayer),
        );
        expect(markerLayer.markers, hasLength(1));
        expect(
          markerLayer.markers.single.point,
          LatLng(bengkalis.lat, bengkalis.lon),
        );

        // 4. Kontrol zoom in & zoom out berfungsi mengubah zoom kamera
        final zoomAwal = mapController.camera.zoom;
        final zoomInBtn = find.byKey(const Key('peta_zoom_in_btn'));
        await tester.ensureVisible(zoomInBtn);
        await tester.pumpAndSettle();
        // Turunkan sedikit agar tombol tidak tertutup bilah atas sticky setelah
        // section kecamatan menambah tinggi konten halaman.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 160),
        );
        await tester.pumpAndSettle();
        await tester.tap(zoomInBtn);
        await tester.pumpAndSettle();
        expect(mapController.camera.zoom, closeTo(zoomAwal + 1.0, 0.01));

        final zoomOutBtn = find.byKey(const Key('peta_zoom_out_btn'));
        await tester.tap(zoomOutBtn);
        await tester.pumpAndSettle();
        expect(mapController.camera.zoom, closeTo(zoomAwal, 0.01));
      },
    );

    testWidgets(
      'PM-04: Tombol Buka di Google Maps memakai koordinat tepat via url_launcher & menampilkan SnackBar jika gagal',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final meranti = daftarKabKota.firstWhere((e) => e.id == 12);
        Uri? launchedUri;
        LaunchMode? launchedMode;
        var shouldSucceed = true;

        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: meranti,
              cuacaService: _mockCuacaService(),
              mapTileProvider: _FakeMapTileProvider(),
              urlLauncher: (uri, mode) async {
                launchedUri = uri;
                launchedMode = mode;
                return shouldSucceed;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final gmapsBtn = find.byKey(const Key('detail_google_maps_btn'));
        await tester.ensureVisible(gmapsBtn);
        await tester.pumpAndSettle();
        // Turunkan sedikit agar tombol tidak tertutup bilah atas sticky setelah
        // section kecamatan menambah tinggi konten halaman.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 160),
        );
        await tester.pumpAndSettle();
        await tester.tap(gmapsBtn);
        await tester.pumpAndSettle();

        expect(launchedMode, LaunchMode.externalApplication);
        expect(
          launchedUri.toString(),
          'https://www.google.com/maps/search/?api=1&query=1.0100%2C102.7100',
        );

        // Uji gagal membuka Google Maps -> tampil SnackBar tanpa crash
        shouldSucceed = false;
        await tester.tap(gmapsBtn);
        await tester.pumpAndSettle();
        expect(find.text('Tidak bisa membuka Google Maps'), findsOneWidget);
      },
    );

    testWidgets(
      'PM-05: Pergantian Detail antar kabupaten/kota memperbarui koordinat peta dan marker tanpa mempertahankan marker lama',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final siak = daftarKabKota.firstWhere((e) => e.id == 4);
        final meranti = daftarKabKota.firstWhere((e) => e.id == 12);
        final mapController = MapController();
        addTearDown(mapController.dispose);
        final tileProvider = _FakeMapTileProvider();

        // 1. Buka Detail Siak
        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: siak,
              cuacaService: _mockCuacaService(),
              mapTileProvider: tileProvider,
              mapController: mapController,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lokasi Kabupaten Siak'), findsOneWidget);
        expect(find.text('Lat 0.8000'), findsOneWidget);
        expect(find.text('Lon 102.0500'), findsOneWidget);
        var markers = tester
            .widget<MarkerLayer>(find.byType(MarkerLayer))
            .markers;
        expect(markers, hasLength(1));
        expect(markers.single.point, LatLng(siak.lat, siak.lon));

        // 2. Ganti ke Detail Kepulauan Meranti
        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: meranti,
              cuacaService: _mockCuacaService(),
              mapTileProvider: tileProvider,
              mapController: mapController,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lokasi Kabupaten Kepulauan Meranti'), findsOneWidget);
        expect(find.text('Lokasi Kabupaten Siak'), findsNothing);
        expect(find.text('Lat 1.0100'), findsOneWidget);
        expect(find.text('Lon 102.7100'), findsOneWidget);
        markers = tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;
        expect(markers, hasLength(1));
        expect(markers.single.point, LatLng(meranti.lat, meranti.lon));
        expect(
          mapController.camera.center.latitude,
          closeTo(meranti.lat, 0.0001),
        );
        expect(
          mapController.camera.center.longitude,
          closeTo(meranti.lon, 0.0001),
        );
      },
    );

    testWidgets(
      'PM-06: Indikator loading tampil saat tile sedang dimuat dan menghilang setelah tile selesai dimuat',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final siak = daftarKabKota.firstWhere((e) => e.id == 4);
        final tileGate = Completer<void>();
        final tileProvider = _FakeMapTileProvider(gate: tileGate);

        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: siak,
              cuacaService: _mockCuacaService(),
              mapTileProvider: tileProvider,
            ),
          ),
        );
        await tester.pump();

        expect(find.byKey(const Key('peta_loading_indicator')), findsOneWidget);
        expect(find.text('Memuat peta...'), findsOneWidget);
        expect(find.byKey(const Key('peta_error_banner')), findsNothing);

        // Selesaikan pemuatan tile -> indikator loading menghilang
        tileGate.complete();
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('peta_loading_indicator')), findsNothing);
        expect(find.byKey(const Key('peta_error_banner')), findsNothing);
      },
    );

    testWidgets(
      'PM-07: Kegagalan tile tidak membuat DetailScreen crash, tampil pesan error + tombol Muat ulang peta yang dapat pulih',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final KabKota pekanbaru = daftarKabKota.firstWhere((e) => e.id == 1);
        final tileProvider = _FakeMapTileProvider(shouldFail: true);

        await tester.pumpWidget(
          _wrapDetail(
            favoritProvider: provider,
            child: DetailScreen(
              kabKota: pekanbaru,
              cuacaService: _mockCuacaService(),
              mapTileProvider: tileProvider,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // DetailScreen tetap tampil normal dan pesan error informatif muncul
        expect(find.byType(DetailScreen), findsOneWidget);
        expect(find.byKey(const Key('peta_error_banner')), findsOneWidget);
        expect(find.text('Peta gagal dimuat'), findsOneWidget);
        expect(find.byKey(const Key('peta_retry_btn')), findsOneWidget);
        expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Pulihkan tile lalu ketuk Muat ulang peta -> error hilang
        tileProvider.shouldFail = false;
        final retryBtn = find.byKey(const Key('peta_retry_btn'));
        await tester.ensureVisible(retryBtn);
        await tester.pumpAndSettle();
        // Turunkan sedikit agar tombol tidak tertutup bilah atas sticky setelah
        // section kecamatan menambah tinggi konten halaman.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 160),
        );
        await tester.pumpAndSettle();
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('peta_error_banner')), findsNothing);
        expect(find.byKey(const Key('peta_loading_indicator')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    test('MAP-06: Konfigurasi HTTP caching produksi memakai BuiltInMapCachingProvider dan header User-Agent sesuai platform', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'jelajah_riau_osm_cache_test_',
      );
      addTearDown(() async {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });

      final caching = LokasiPetaCard.resolveDefaultCachingProvider(
        isWidgetTestOverride: false,
        cacheDirectory: tempDir.path,
      );
      expect(caching, isA<BuiltInMapCachingProvider>());
      expect(caching, isNot(isA<DisabledMapCachingProvider>()));

      final nativeProvider = LokasiPetaCard.buildDefaultTileProvider(
        cachingProvider: caching,
        isWebOverride: false,
      );
      expect(nativeProvider.cachingProvider, same(caching));
      expect(
        nativeProvider.headers['User-Agent'],
        equals(LokasiPetaCard.osmUserAgentHeader),
      );

      final webProvider = LokasiPetaCard.buildDefaultTileProvider(
        cachingProvider: caching,
        isWebOverride: true,
      );
      expect(webProvider.headers.containsKey('User-Agent'), isFalse);

      // Hentikan worker isolate cache agar pengujian Dart VM selesai bersih.
      await (caching as BuiltInMapCachingProvider).destroy(deleteCache: true);
    });
  });
}
