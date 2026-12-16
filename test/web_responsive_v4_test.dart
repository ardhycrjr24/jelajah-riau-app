// test/web_responsive_v4_test.dart
// Pengujian adaptasi Flutter Web V4 Concept B:
// - Breakpoint Desktop (1440 px), Tablet (768 px), Mobile (390 px)
// - Tombol Google Sign-In dengan logo resmi Google 4 warna
// - Storage Web (WebFavoritStorage & WebProfilStorage)
// - Proxy CuacaService tanpa API key di klien Web

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/web_storage.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/home_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/register_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/utils/responsive_layout.dart';
import 'package:jelajah_riau/widgets/editorial_destination_card.dart';
import 'package:jelajah_riau/widgets/google_sign_in_button.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

CuacaService _mockProxyCuacaService(void Function(Uri)? onRequest) {
  final client = MockClient((req) async {
    onRequest?.call(req.url);
    return http.Response(
      jsonEncode({
        'main': {'temp': 30.0, 'humidity': 74},
        'weather': [
          {'description': 'cerah berawan', 'icon': '02d'},
        ],
        'wind': {'speed': 2.5},
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return CuacaService(
    client: client,
    apiBaseUrl: 'https://api.jelajahriau.web.id',
  );
}

void main() {
  group('Flutter Web Responsive V4 & Cross-Platform Persistence', () {
    test('ResponsiveLayout klasifikasi breakpoint Mobile / Tablet / Desktop', () {
      expect(ResponsiveLayout.fromWidth(390), ViewportClass.mobile);
      expect(ResponsiveLayout.fromWidth(599), ViewportClass.mobile);
      expect(ResponsiveLayout.fromWidth(600), ViewportClass.tablet);
      expect(ResponsiveLayout.fromWidth(768), ViewportClass.tablet);
      expect(ResponsiveLayout.fromWidth(1023), ViewportClass.tablet);
      expect(ResponsiveLayout.fromWidth(1024), ViewportClass.desktop);
      expect(ResponsiveLayout.fromWidth(1440), ViewportClass.desktop);
    });

    test('WebFavoritStorage & WebProfilStorage roundtrip lokal', () async {
      final fav = WebFavoritStorage.instance;
      await fav.tambah(4);
      await fav.tambah(1);
      expect(await fav.semuaId(), containsAll(<int>[1, 4]));
      await fav.hapus(1);
      expect(await fav.semuaId(), isNot(contains(1)));
      expect(await fav.semuaId(), contains(4));

      final prof = WebProfilStorage.instance;
      await prof.simpanNama('Admin@JelajahRiau.id', 'Ardhy Pratama');
      expect(
        await prof.bacaNama('admin@jelajahriau.id'),
        equals('Ardhy Pratama'),
      );
    });

    test(
      'CuacaService memakai proxy API_BASE_URL tanpa menyertakan parameter appid',
      () async {
        Uri? requestedUri;
        final service = _mockProxyCuacaService((uri) => requestedUri = uri);
        final cuaca = await service.ambilCuaca(0.8, 102.05);

        expect(cuaca.suhu, closeTo(30.0, 0.01));
        expect(requestedUri, isNotNull);
        expect(requestedUri!.host, equals('api.jelajahriau.web.id'));
        expect(requestedUri!.path, equals('/api/weather'));
        expect(requestedUri!.queryParameters.containsKey('appid'), isFalse);
        expect(requestedUri!.queryParameters['lat'], equals('0.8'));
        expect(requestedUri!.queryParameters['lon'], equals('102.05'));
      },
    );

    testWidgets(
      'Desktop 1440: HomeScreen menampilkan Top Editorial Canopy Bar & pindah 3 tab tanpa overflow',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage(initialIds: const {4}));
        await provider.muat();
        addTearDown(provider.dispose);

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(email: 'admin@jelajahriau.id'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('desktop_canopy_nav')), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byKey(const Key('tablet_nav_rail')), findsNothing);

        await tester.tap(find.byKey(const Key('desktop_nav_favorit')));
        await tester.pumpAndSettle();
        expect(find.text('Wilayah Favorit Anda'), findsOneWidget);

        await tester.tap(find.byKey(const Key('desktop_nav_profil')));
        await tester.pumpAndSettle();
        expect(find.text('Profil & Pengaturan Akun'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Tablet 768: HomeScreen menampilkan NavigationRail kiri tanpa overflow',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(768, 1024);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(email: 'admin@jelajahriau.id'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('tablet_nav_rail')), findsOneWidget);
        expect(find.byKey(const Key('desktop_canopy_nav')), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Desktop 1440: DetailScreen memakai layout 2 kolom editorial bebas overflow',
      (tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage(initialIds: const {4}));
        await provider.muat();
        addTearDown(provider.dispose);

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        final siak = daftarKabKota.firstWhere((e) => e.id == 4);
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: DetailScreen(
                kabKota: siak,
                cuacaService: _mockProxyCuacaService(null),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('detail_desktop_two_column')), findsOneWidget);
        expect(find.byKey(const Key('lokasi_peta_card')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Login & Register Desktop menampilkan split editorial & logo resmi Google 4 warna',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_desktop_split')), findsOneWidget);
        expect(find.byKey(const Key('login_google_btn')), findsOneWidget);
        expect(find.text('Lanjutkan dengan Google'), findsOneWidget);
        expect(find.byKey(const Key('google_official_g_logo')), findsOneWidget);

        final img = tester.widget<Image>(
          find.byKey(const Key('google_official_g_logo')),
        );
        expect(
          (img.image as AssetImage).assetName,
          equals(GoogleSignInButton.officialLogoAsset),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const RegisterScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('register_desktop_split')), findsOneWidget);
        expect(find.byKey(const Key('register_google_btn')), findsOneWidget);
        expect(find.text('Daftar dengan Google'), findsOneWidget);
        expect(find.byKey(const Key('google_official_g_logo')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SPA Refresh Web: subpath tidak dikenal (/jelajah/siak) jatuh aman ke onUnknownRoute tanpa error',
      (tester) async {
        tester.binding.platformDispatcher.defaultRouteNameTestValue =
            '/jelajah/siak';
        addTearDown(
          tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
        );

        await tester.pumpWidget(
          JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'ResponsiveLayout helper kolom & lebar konten adaptif untuk 5 target viewport',
      () {
        expect(ResponsiveLayout.contentMaxWidthFor(390), double.infinity);
        expect(ResponsiveLayout.contentMaxWidthFor(768), 920.0);
        expect(ResponsiveLayout.contentMaxWidthFor(1366), 1280.0);
        expect(ResponsiveLayout.contentMaxWidthFor(1440), 1280.0);
        expect(ResponsiveLayout.contentMaxWidthFor(1920), 1440.0);

        expect(ResponsiveLayout.gridColumnsForWidth(350), 1);
        expect(ResponsiveLayout.gridColumnsForWidth(640), 2);
        expect(ResponsiveLayout.gridColumnsForWidth(1200), 3);
        expect(ResponsiveLayout.gridColumnsForWidth(1400), 4);
      },
    );

    testWidgets(
      'Pengalaman Desktop (1366, 1440, 1920) & Tablet (768) memakai layout editorial terpisah dari Mobile (390)',
      (tester) async {
        final provider = FavoritProvider(
          storage: FakeFavoritStorage(initialIds: const {1, 3, 4, 12}),
        );
        await provider.muat();
        addTearDown(provider.dispose);

        for (final size in const [
          Size(1366, 768),
          Size(1440, 900),
          Size(1920, 1080),
        ]) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = size;

          await tester.pumpWidget(
            ChangeNotifierProvider<FavoritProvider>.value(
              value: provider,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: HomeScreen(
                  key: ValueKey('home_${size.width.toInt()}'),
                  email: 'admin@jelajahriau.id',
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Desktop: Top Navigation + DesktopHomeLayout + Dropdown Akun + Kartu Editorial
          expect(find.byKey(const Key('desktop_canopy_nav')), findsOneWidget);
          expect(
            find.byKey(const Key('desktop_account_menu_btn')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('desktop_home_layout')), findsOneWidget);
          expect(find.byKey(const Key('tablet_home_layout')), findsNothing);
          expect(find.byType(NavigationBar), findsNothing);

          // Gulir ke direktori koridor untuk memastikan grid kartu editorial terpasang bebas overflow
          await tester.scrollUntilVisible(
            find.byKey(const Key('koridor_item_1')),
            320,
            scrollable: find
                .descendant(
                  of: find.byKey(const Key('desktop_home_layout')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          expect(find.byType(EditorialDestinationCard), findsWidgets);

          // Tab Favorit memakai galeri kartu editorial berfoto
          await tester.tap(find.byKey(const Key('desktop_nav_favorit')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('desktop_favorit_gallery')),
            findsOneWidget,
          );

          // Tab Profil memakai workspace dua panel
          await tester.tap(find.byKey(const Key('desktop_nav_profil')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('desktop_profil_workspace')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }

        // Tablet 768x1024: NavigationRail + TabletHomeLayout + 2 kolom editorial
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(
                key: ValueKey('home_tablet_768'),
                email: 'admin@jelajahriau.id',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tablet_nav_rail')), findsOneWidget);
        expect(find.byKey(const Key('tablet_home_layout')), findsOneWidget);
        expect(find.byKey(const Key('desktop_home_layout')), findsNothing);
        await tester.scrollUntilVisible(
          find.byKey(const Key('koridor_item_1')),
          320,
          scrollable: find
              .descendant(
                of: find.descendant(
                  of: find.byKey(const Key('tablet_home_layout')),
                  matching: find.byType(ListView),
                ),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(find.byType(EditorialDestinationCard), findsWidgets);

        // Mobile 390x844: Bottom NavigationBar + layout mobile-first tanpa DesktopHomeLayout
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(
                key: ValueKey('home_mobile_390'),
                email: 'admin@jelajahriau.id',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byKey(const Key('desktop_home_layout')), findsNothing);
        expect(find.byKey(const Key('tablet_home_layout')), findsNothing);
        expect(tester.takeException(), isNull);
        tester.view.reset();
      },
    );

    testWidgets(
      'DetailScreen Desktop (1366, 1440, 1920) menampilkan breadcrumb, 2 kolom editorial, & peta luas',
      (tester) async {
        final provider = FavoritProvider(
          storage: FakeFavoritStorage(initialIds: const {3}),
        );
        await provider.muat();
        addTearDown(provider.dispose);

        final bengkalis = daftarKabKota.firstWhere((e) => e.id == 3);
        for (final size in const [
          Size(1366, 768),
          Size(1440, 900),
          Size(1920, 1080),
        ]) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = size;

          await tester.pumpWidget(
            ChangeNotifierProvider<FavoritProvider>.value(
              value: provider,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: DetailScreen(
                  kabKota: bengkalis,
                  cuacaService: _mockProxyCuacaService(null),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('detail_breadcrumb_bar')), findsOneWidget);
          expect(
            find.byKey(const Key('detail_desktop_two_column')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('lokasi_peta_card')), findsOneWidget);
          expect(find.byKey(const Key('detail_favorit_btn')), findsOneWidget);
          expect(find.byKey(const Key('detail_wikipedia_btn')), findsOneWidget);
          expect(find.byKey(const Key('detail_telepon_btn')), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        tester.view.reset();
      },
    );

    testWidgets(
      'Desktop Navbar Polish (1366, 1440, 1920): tinggi 80-88 px, sejajar tanpa tumpuk, & dropdown akun berfungsi',
      (tester) async {
        final provider = FavoritProvider(
          storage: FakeFavoritStorage(initialIds: const {1, 3, 4, 12}),
        );
        await provider.muat();
        addTearDown(provider.dispose);

        for (final size in const [
          Size(1366, 768),
          Size(1440, 900),
          Size(1920, 1080),
        ]) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = size;

          await tester.pumpWidget(
            ChangeNotifierProvider<FavoritProvider>.value(
              value: provider,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: HomeScreen(
                  key: ValueKey('navbar_polish_${size.width.toInt()}'),
                  email: 'admin@jelajahriau.id',
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final navFinder = find.byKey(const Key('desktop_canopy_nav'));
          final navRect = tester.getRect(navFinder);
          expect(navRect.height, inInclusiveRange(80.0, 88.0));

          final jelajahRect = tester.getRect(
            find.byKey(const Key('desktop_nav_jelajah')),
          );
          final favoritRect = tester.getRect(
            find.byKey(const Key('desktop_nav_favorit')),
          );
          final profilRect = tester.getRect(
            find.byKey(const Key('desktop_nav_profil')),
          );
          final accountRect = tester.getRect(
            find.byKey(const Key('desktop_account_menu_btn')),
          );

          // Urutan horizontal tidak bertumpuk dan berada di dalam batas navbar
          expect(jelajahRect.right, lessThan(favoritRect.left));
          expect(favoritRect.right, lessThan(profilRect.left));
          expect(profilRect.right, lessThan(accountRect.left));
          expect(accountRect.right, lessThanOrEqualTo(size.width));

          // Teks utility & counter favorit subtil tampil di navbar
          expect(
            find.descendant(of: navFinder, matching: find.text('12 Wilayah')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: navFinder, matching: find.text('4')),
            findsOneWidget,
          );

          // Dropdown akun berfungsi dan dapat menavigasi ke Profil & Favorit
          await tester.tap(find.byKey(const Key('desktop_account_menu_btn')));
          await tester.pumpAndSettle();
          expect(find.text('Profil & Pengaturan Akun'), findsOneWidget);
          await tester.tap(find.text('Profil & Pengaturan Akun'));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('desktop_profil_workspace')),
            findsOneWidget,
          );

          await tester.tap(find.byKey(const Key('desktop_nav_favorit')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('desktop_favorit_gallery')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
        tester.view.reset();
      },
    );
  });
}
