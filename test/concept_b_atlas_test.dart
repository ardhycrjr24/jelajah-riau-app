// test/concept_b_atlas_test.dart
// Pengujian widget Concept B (Modern Cultural Atlas — V4):
// 1) Responsivitas tanpa overflow pada lebar 320/360/393/412 dp & text scale 1.35x.
// 2) Filter 3 Koridor Riau, kombinasi pencarian nama + koridor, dan reset.
// 3) Target sentuh >= 48x48 dp dan state tombol Atlas (Primary/Secondary/Tertiary/Icon).
// 4) Seluruh 12 wilayah dapat dibuka pada DetailScreen secara dinamis.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kab_kota_koridor.dart';
import 'package:jelajah_riau/data/kontak.dart';
import 'package:jelajah_riau/models/kab_kota.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/home_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/widgets/atlas_buttons.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

String _mockWeatherPayload() {
  return jsonEncode({
    'main': {'temp': 30.2, 'humidity': 76},
    'weather': [
      {'description': 'cerah berawan', 'icon': '02d'},
    ],
    'wind': {'speed': 2.4},
  });
}

CuacaService _buildSuccessCuacaService() {
  final client = MockClient((_) async {
    return http.Response(
      _mockWeatherPayload(),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return CuacaService(client: client, apiKey: 'test_key_concept_b');
}

Widget _wrapWithApp({
  required FavoritProvider provider,
  required Widget child,
  double textScale = 1.0,
}) {
  return ChangeNotifierProvider<FavoritProvider>.value(
    value: provider,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, inner) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(textScale)),
          child: inner!,
        );
      },
      home: child,
    ),
  );
}

void main() {
  group('Concept B — Filter 3 Koridor & Pencarian', () {
    testWidgets(
      'CB-01: Filter 3 Koridor menyaring tepat 4/5/3 wilayah dan dapat dikombinasikan dengan pencarian nama',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.pumpWidget(
          _wrapWithApp(
            provider: provider,
            child: const HomeScreen(email: 'admin@jelajahriau.id'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('12 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);

        // Buka lembar filter koridor -> pilih Pesisir (4 wilayah)
        await tester.tap(find.byKey(const Key('koridor_filter_btn')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            Key('koridor_opt_${KoridorRiau.pesisirKepulauan.name}'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('4 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('hero_istana_siak_card')), findsNothing);
        expect(find.byKey(const Key('koridor_item_2')), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_3')), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_7')), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_12')), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_8')), findsNothing);

        // Kombinasikan dengan pencarian "ro" -> hanya Rokan Hilir (bukan Rokan Hulu)
        await tester.enterText(find.byType(TextField), 'ro');
        await tester.pumpAndSettle();
        expect(find.text('1 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_7')), findsOneWidget);
        expect(find.byKey(const Key('koridor_item_8')), findsNothing);

        // Kombinasi tidak cocok -> empty state + Reset pencarian pulihkan 12 Wilayah & Hero
        await tester.enterText(find.byType(TextField), 'kam');
        await tester.pumpAndSettle();
        expect(find.text('0 Wilayah'), findsOneWidget);
        expect(find.text('Tidak ditemukan'), findsOneWidget);

        await tester.tap(find.text('Reset pencarian'));
        await tester.pumpAndSettle();
        expect(find.text('12 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);

        // Cek Koridor II (5 wilayah) dan Koridor III (3 wilayah)
        await tester.tap(find.byKey(const Key('koridor_filter_btn')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            Key('koridor_opt_${KoridorRiau.aliranSungaiBesar.name}'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('5 Wilayah'), findsOneWidget);

        await tester.tap(find.byKey(const Key('koridor_filter_btn')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            Key('koridor_opt_${KoridorRiau.huluBukitBarisan.name}'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('3 Wilayah'), findsOneWidget);
      },
    );
  });

  group('Concept B — Button System & Target Sentuh >= 48dp', () {
    testWidgets(
      'CB-02: Seluruh tombol utama, sekunder, tersier, dan ikon memenuhi target sentuh >= 48 dp',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1. Cek tombol Home (filter koridor & Buka Lembar Atlas)
        await tester.pumpWidget(
          _wrapWithApp(
            provider: provider,
            child: const HomeScreen(email: 'admin@jelajahriau.id'),
          ),
        );
        await tester.pumpAndSettle();

        final filterSize =
            tester.getSize(find.byKey(const Key('koridor_filter_btn')));
        expect(filterSize.width, greaterThanOrEqualTo(48));
        expect(filterSize.height, greaterThanOrEqualTo(48));

        final heroCtaSize =
            tester.getSize(find.byKey(const Key('hero_buka_atlas_btn')));
        expect(heroCtaSize.width, greaterThanOrEqualTo(48));
        expect(heroCtaSize.height, greaterThanOrEqualTo(48));

        // 2. Cek tombol Detail (Back, Favorit, Wikipedia, Telepon)
        final siak = daftarKabKota.firstWhere((e) => e.id == 4);
        await tester.pumpWidget(
          _wrapWithApp(
            provider: provider,
            child: DetailScreen(
              kabKota: siak,
              cuacaService: _buildSuccessCuacaService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (final finder in <Finder>[
          find.byTooltip('Back'),
          find.byKey(const Key('detail_favorit_btn')),
          find.byKey(const Key('detail_wikipedia_btn')),
          find.byKey(const Key('detail_telepon_btn')),
        ]) {
          final size = tester.getSize(finder);
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }

        // Cek label eksplisit nomor contoh latihan
        expect(find.textContaining(nomorContoh), findsWidgets);
        expect(find.textContaining('contoh latihan'), findsOneWidget);
      },
    );

    testWidgets(
      'CB-03: AtlasPrimaryButton & AtlasSecondaryButton mendukung state loading dan disabled',
      (WidgetTester tester) async {
        var tapped = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  AtlasPrimaryButton(
                    key: const Key('test_primary_loading'),
                    label: 'Kirim',
                    isLoading: true,
                    onPressed: () => tapped++,
                  ),
                  AtlasSecondaryButton(
                    key: const Key('test_secondary_disabled'),
                    label: 'Batal',
                    onPressed: null,
                  ),
                  AtlasTertiaryButton(
                    key: const Key('test_tertiary_active'),
                    label: 'Buka Lembar',
                    onPressed: () => tapped++,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('test_primary_loading')));
        await tester.tap(find.byKey(const Key('test_secondary_disabled')));
        expect(tapped, 0);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.tap(find.byKey(const Key('test_tertiary_active')));
        expect(tapped, 1);
      },
    );
  });

  group('Concept B — Detail Dinamis Seluruh 12 Wilayah', () {
    testWidgets(
      'CB-04: Semua 12 kabupaten/kota dapat dirender pada DetailScreen tanpa error dan memuat identitas lembar yang tepat',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.binding.setSurfaceSize(const Size(393, 852));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final KabKota wilayah in daftarKabKota) {
          final nomor = wilayah.id.toString().padLeft(2, '0');
          await tester.pumpWidget(
            _wrapWithApp(
              provider: provider,
              child: DetailScreen(
                kabKota: wilayah,
                cuacaService: _buildSuccessCuacaService(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('LEMBAR $nomor / 12 · ATLAS RIAU'), findsOneWidget);
          expect(find.text(wilayah.namaLengkap), findsOneWidget);
          expect(find.text(wilayah.ibukota), findsOneWidget);
          expect(find.text(wilayah.deskripsi), findsOneWidget);
          expect(find.byKey(const Key('detail_hero_photo')), findsOneWidget);
          expect(find.byKey(const Key('detail_photo_caption')), findsOneWidget);
          expect(find.textContaining('Foto:'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('Concept B — Responsivitas Multi-Lebar & Skala Teks Besar', () {
    const widths = <double>[320, 360, 393, 412];

    for (final width in widths) {
      testWidgets(
        'CB-05 ($width dp): HomeScreen & DetailScreen (loading/error/sukses) bebas overflow',
        (WidgetTester tester) async {
          await tester.binding.setSurfaceSize(Size(width, 780));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          final provider = FavoritProvider(storage: FakeFavoritStorage());
          await provider.muat();
          addTearDown(provider.dispose);

          // 1. Home / DaftarScreen
          await tester.pumpWidget(
            _wrapWithApp(
              provider: provider,
              child: const HomeScreen(email: 'admin@jelajahriau.id'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(DaftarScreen), findsOneWidget);

          // 2. DetailScreen — nama terpanjang (Kepulauan Meranti) pada 3 state cuaca
          final meranti = daftarKabKota.firstWhere((e) => e.id == 12);

          // State Loading
          final pending = Completer<http.Response>();
          final loadingService = CuacaService(
            client: MockClient((_) => pending.future),
            apiKey: 'dummy_key',
          );
          await tester.pumpWidget(
            _wrapWithApp(
              provider: provider,
              child: DetailScreen(
                kabKota: meranti,
                cuacaService: loadingService,
              ),
            ),
          );
          await tester.pump();
          expect(find.byKey(const Key('cuaca_card_loading')), findsOneWidget);
          pending.complete(
            http.Response(
              _mockWeatherPayload(),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('cuaca_card_success')), findsOneWidget);

          // State Error (API key kosong)
          await tester.pumpWidget(
            _wrapWithApp(
              provider: provider,
              child: DetailScreen(
                kabKota: meranti,
                cuacaService: const CuacaService(apiKey: ''),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('cuaca_card_error')), findsOneWidget);

          // State Sukses
          await tester.pumpWidget(
            _wrapWithApp(
              provider: provider,
              child: DetailScreen(
                kabKota: meranti,
                cuacaService: _buildSuccessCuacaService(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('cuaca_card_success')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'CB-06: Skala teks besar 1.35x pada lebar 320 dp bebas overflow di Home & Detail',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 780));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        await tester.pumpWidget(
          _wrapWithApp(
            provider: provider,
            textScale: 1.35,
            child: const HomeScreen(email: 'admin@jelajahriau.id'),
          ),
        );
        await tester.pumpAndSettle();

        final kuansing = daftarKabKota.firstWhere((e) => e.id == 9);
        await tester.pumpWidget(
          _wrapWithApp(
            provider: provider,
            textScale: 1.35,
            child: DetailScreen(
              kabKota: kuansing,
              cuacaService: _buildSuccessCuacaService(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
