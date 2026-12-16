// test/kecamatan_hierarchy_test.dart
// Pengujian integrasi hierarki Provinsi → Kabupaten/Kota → Kecamatan:
// relasi dataset BIG/Kemendagri, section "Kecamatan di Wilayah Ini",
// pencarian lokal, navigasi ke Detail Kecamatan & kembali, fokus Explorer,
// serta responsivitas Mobile / Tablet / Desktop.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kecamatan_data.dart';
import 'package:jelajah_riau/models/kab_kota.dart';
import 'package:jelajah_riau/models/kecamatan.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/kecamatan_detail_screen.dart';
import 'package:jelajah_riau/screens/kecamatan_explorer_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/widgets/detail/kecamatan_wilayah_section.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

class _FakeOfflineTileProvider extends TileProvider {
  static final Uint8List _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

final KabKota _dumai = daftarKabKota.firstWhere((item) => item.id == 2);
final Kecamatan _dumaiBarat = daftarKecamatanRiau.firstWhere(
  (item) => item.kodeWilayah == '14.72.01',
);

CuacaService _fakeCuacaService() {
  return CuacaService(
    apiKey: 'DUMMY_TEST_KEY',
    client: MockClient((request) async {
      return http.Response('{"cod":401,"message":"invalid"}', 401);
    }),
  );
}

Widget _wrapDetail(KabKota kabKota) {
  return ChangeNotifierProvider<FavoritProvider>(
    create: (_) => FavoritProvider(storage: FakeFavoritStorage())..muat(),
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: DetailScreen(
        kabKota: kabKota,
        cuacaService: _fakeCuacaService(),
        mapTileProvider: _FakeOfflineTileProvider(),
      ),
    ),
  );
}

Widget _wrapSection(KabKota kabKota) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      backgroundColor: ConceptBColors.ivoryBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: KecamatanWilayahSection(
          kabKota: kabKota,
          tileProvider: _FakeOfflineTileProvider(),
        ),
      ),
    ),
  );
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpHalaman(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  group('Relasi administratif 172 kecamatan → 12 kabupaten/kota', () {
    test(
      '1. Jumlah total 172 dan setiap kabupaten/kota memiliki kecamatan',
      () {
        expect(daftarKecamatanRiau, hasLength(172));

        const ekspektasi = <int, int>{
          1: 15,
          2: 7,
          3: 11,
          4: 14,
          5: 21,
          6: 12,
          7: 18,
          8: 16,
          9: 15,
          10: 14,
          11: 20,
          12: 9,
        };

        final perKab = hitungKecamatanPerKabKota();
        expect(perKab.keys.toSet(), ekspektasi.keys.toSet());
        for (final entry in ekspektasi.entries) {
          expect(
            perKab[entry.key],
            entry.value,
            reason: 'Jumlah kecamatan kabKotaId=${entry.key} tidak sesuai',
          );
          expect(kecamatanUntukKabKota(entry.key), hasLength(entry.value));
        }
        expect(perKab.values.fold<int>(0, (a, b) => a + b), 172);
      },
    );

    test('2. Parent-child konsisten memakai kode Kemendagri resmi', () {
      for (final item in daftarKecamatanRiau) {
        final kab = daftarKabKota.firstWhere((k) => k.id == item.kabKotaId);
        expect(
          item.kodeKabKota,
          kodeKemendagriKabKota[item.kabKotaId],
          reason: 'kodeKabKota ${item.nama} tidak cocok dengan peta Kemendagri',
        );
        expect(item.namaKabKota, kab.namaLengkap);
        expect(item.kodeWilayah.startsWith('${item.kodeKabKota}.'), isTrue);
        expect(item.kabKotaId, inInclusiveRange(1, 12));
      }
    });

    test('3. Tidak ada kode wilayah, ID, atau (kabKota, nama) duplikat', () {
      expect(
        daftarKecamatanRiau.map((e) => e.kodeWilayah).toSet(),
        hasLength(172),
      );
      expect(daftarKecamatanRiau.map((e) => e.id).toSet(), hasLength(172));
      final pasangan = daftarKecamatanRiau
          .map((e) => '${e.kabKotaId}|${e.nama}')
          .toSet();
      expect(pasangan, hasLength(172));
    });

    test('4. Tidak ada kecamatan yatim / tanpa induk sah', () {
      final idKab = daftarKabKota.map((e) => e.id).toSet();
      for (final item in daftarKecamatanRiau) {
        expect(
          idKab.contains(item.kabKotaId),
          isTrue,
          reason: 'Kecamatan ${item.nama} memiliki induk tidak dikenal',
        );
      }
    });
  });

  group('Section Kecamatan di Detail Kabupaten/Kota', () {
    testWidgets('5. Menampilkan hitungan, daftar, dan pencarian lokal', (
      tester,
    ) async {
      await _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(_wrapDetail(_dumai));
      await _pumpHalaman(tester);

      expect(
        find.byKey(const Key('kecamatan_wilayah_section')),
        findsOneWidget,
      );
      expect(find.text('7 KECAMATAN'), findsOneWidget);
      expect(find.byKey(const Key('kecamatan_wilayah_search')), findsOneWidget);
      expect(
        find.byKey(const Key('kecamatan_card_kec-14-72-01')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const Key('kecamatan_wilayah_search')),
      );
      await _pumpHalaman(tester);
      await tester.enterText(
        find.byKey(const Key('kecamatan_wilayah_search')),
        'timur',
      );
      await _pumpHalaman(tester);

      expect(
        find.byKey(const Key('kecamatan_card_kec-14-72-02')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('kecamatan_card_kec-14-72-01')),
        findsNothing,
      );

      await tester.enterText(
        find.byKey(const Key('kecamatan_wilayah_search')),
        'zzz',
      );
      await _pumpHalaman(tester);
      expect(find.byKey(const Key('kecamatan_wilayah_empty')), findsOneWidget);
    });

    testWidgets('6. Navigasi Detail Kab/Kota → Detail Kecamatan → kembali', (
      tester,
    ) async {
      await _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(_wrapDetail(_dumai));
      await _pumpHalaman(tester);

      final kartu = find.byKey(const Key('kecamatan_card_kec-14-72-01'));
      await tester.ensureVisible(kartu);
      await _pumpHalaman(tester);
      // Geser sedikit ke bawah agar kartu tidak tertutup bilah atas sticky.
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 150),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(kartu);
      await _pumpHalaman(tester);

      expect(find.byKey(const Key('kecamatan_detail_screen')), findsOneWidget);
      expect(find.textContaining('Dumai Barat'), findsWidgets);
      expect(find.text('Bagian dari Kota Dumai'), findsOneWidget);
      expect(find.text('14.72.01'), findsWidgets);
      expect(find.text('Beranda'), findsOneWidget);

      await tester.tap(find.byKey(const Key('kecamatan_detail_top_back')));
      await _pumpHalaman(tester);

      expect(
        find.byKey(const Key('kecamatan_wilayah_section')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('kecamatan_detail_screen')), findsNothing);
    });

    testWidgets('7. Breadcrumb Kab/Kota mengembalikan ke halaman induk', (
      tester,
    ) async {
      await _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(_wrapDetail(_dumai));
      await _pumpHalaman(tester);

      final kartu = find.byKey(const Key('kecamatan_card_kec-14-72-01'));
      await tester.ensureVisible(kartu);
      await _pumpHalaman(tester);
      // Geser sedikit ke bawah agar kartu tidak tertutup bilah atas sticky.
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 150),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(kartu);
      await _pumpHalaman(tester);

      await tester.tap(find.byKey(const Key('breadcrumb_kabkota')));
      await _pumpHalaman(tester);

      expect(
        find.byKey(const Key('kecamatan_wilayah_section')),
        findsOneWidget,
      );
    });
  });

  group('Responsivitas section (Mobile / Tablet / Desktop)', () {
    for (final ukuran in const <Size>[
      Size(390, 844),
      Size(768, 1024),
      Size(1366, 900),
    ]) {
      testWidgets(
        '8. Render ${ukuran.width.toInt()}px tanpa overflow & kartu lengkap',
        (tester) async {
          await _setViewport(tester, ukuran);
          await tester.pumpWidget(_wrapSection(_dumai));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const Key('kecamatan_wilayah_section')),
            findsOneWidget,
          );
          for (final item in kecamatanUntukKabKota(_dumai.id)) {
            expect(
              find.byKey(Key('kecamatan_card_${item.id}')),
              findsOneWidget,
            );
          }
        },
      );
    }
  });

  group('Kecamatan Explorer terintegrasi', () {
    testWidgets('9. Fokus awal ke kecamatan yang dipilih', (tester) async {
      await _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: KecamatanExplorerScreen(
            initialKabKotaId: 2,
            initialKecamatanId: 'kec-14-72-01',
            tileProvider: _FakeOfflineTileProvider(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Dumai Barat'), findsWidgets);
    });

    testWidgets('10. Detail Kecamatan membuka Explorer dengan fokus', (
      tester,
    ) async {
      await _setViewport(tester, const Size(768, 1024));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: KecamatanDetailScreen(
            kecamatan: _dumaiBarat,
            tileProvider: _FakeOfflineTileProvider(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tombol = find.byKey(const Key('kecamatan_detail_explorer_btn'));
      await tester.ensureVisible(tombol);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining('Dumai Barat'), findsWidgets);
    });

    testWidgets(
      '11. Navigasi balik Kecamatan Explorer → Detail Kecamatan & tombol Google Maps',
      (tester) async {
        await _setViewport(tester, const Size(1440, 900));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              initialKabKotaId: 2,
              initialKecamatanId: 'kec-14-72-01',
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // Dari kartu kecamatan terpilih di peta Explorer, klik "Lihat Detail"
        final btnDetail = find.byKey(const Key('kec_selected_detail_btn'));
        expect(btnDetail, findsOneWidget);
        await tester.tap(btnDetail);
        await _pumpHalaman(tester);

        expect(find.byKey(const Key('kecamatan_detail_screen')), findsOneWidget);
        expect(find.text('Dumai Barat'), findsWidgets);
        expect(
          find.byKey(const Key('kecamatan_detail_gmaps_btn')),
          findsOneWidget,
        );

        // Verifikasi peluncur Google Maps pada Detail Kecamatan memakai koordinat BIG tepat
        Uri? launchedUri;
        await tester.pumpWidget(
          MaterialApp(
            key: const ValueKey('gmaps_test_app'),
            theme: AppTheme.lightTheme,
            home: KecamatanDetailScreen(
              kecamatan: _dumaiBarat,
              tileProvider: _FakeOfflineTileProvider(),
              urlLauncher: (uri, mode) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final btnGmaps = find.byKey(const Key('kecamatan_detail_gmaps_btn'));
        await tester.ensureVisible(btnGmaps);
        await tester.pumpAndSettle();
        await tester.tap(btnGmaps);
        await tester.pump();

        expect(launchedUri, isNotNull);
        expect(launchedUri!.host, equals('www.google.com'));
        expect(launchedUri!.path, equals('/maps/search/'));
        expect(
          launchedUri!.queryParameters['query'],
          equals(
            '${_dumaiBarat.lat!.toStringAsFixed(5)},${_dumaiBarat.lon!.toStringAsFixed(5)}',
          ),
        );
      },
    );
  });
}
