// test/app_base_path_routing_test.dart
// Pengujian normalisasi rute & dukungan base path `/app/` untuk JelajahRiauApp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/kecamatan_explorer_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';

import 'helpers/fake_favorit_storage.dart';

void main() {
  group('JelajahRiauApp base path /app/ routing', () {
    test('normalizeRoutePath menangani root, /app, dan subroute secara konsisten', () {
      expect(JelajahRiauApp.normalizeRoutePath(null), '/');
      expect(JelajahRiauApp.normalizeRoutePath(''), '/');
      expect(JelajahRiauApp.normalizeRoutePath('/'), '/');
      expect(JelajahRiauApp.normalizeRoutePath('/app'), '/');
      expect(JelajahRiauApp.normalizeRoutePath('/app/'), '/');
      expect(JelajahRiauApp.normalizeRoutePath('/app/kecamatan'), '/kecamatan');
      expect(JelajahRiauApp.normalizeRoutePath('/app/kecamatan/'), '/kecamatan');
      expect(
        JelajahRiauApp.normalizeRoutePath('/app/kecamatan-explorer'),
        '/kecamatan-explorer',
      );
      expect(
        JelajahRiauApp.normalizeRoutePath('/app/login?error=STATE_MISMATCH'),
        '/login',
      );
      expect(JelajahRiauApp.normalizeRoutePath('/app/dashboard'), '/dashboard');
    });

    test('isKecamatanPublicPath mengenali /kecamatan dengan maupun tanpa prefix /app', () {
      expect(JelajahRiauApp.isKecamatanPublicPath('/kecamatan'), isTrue);
      expect(JelajahRiauApp.isKecamatanPublicPath('/kecamatan/'), isTrue);
      expect(JelajahRiauApp.isKecamatanPublicPath('/kecamatan-explorer'), isTrue);
      expect(JelajahRiauApp.isKecamatanPublicPath('/app/kecamatan'), isTrue);
      expect(JelajahRiauApp.isKecamatanPublicPath('/app/kecamatan/'), isTrue);
      expect(
        JelajahRiauApp.isKecamatanPublicPath('/app/kecamatan-explorer'),
        isTrue,
      );
      expect(JelajahRiauApp.isKecamatanPublicPath('/app'), isFalse);
      expect(JelajahRiauApp.isKecamatanPublicPath('/app/'), isFalse);
      expect(JelajahRiauApp.isKecamatanPublicPath('/app/login'), isFalse);
      expect(JelajahRiauApp.isKecamatanPublicPath('/app/dashboard'), isFalse);
    });

    testWidgets('onGenerateInitialRoutes untuk /app/ membuka LoginScreen saat showSplash=false', (
      tester,
    ) async {
      await tester.pumpWidget(
        JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('onGenerateRoute untuk /app/kecamatan membuka KecamatanExplorerScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
      );
      await tester.pumpAndSettle();

      final navState = tester.state<NavigatorState>(find.byType(Navigator));
      navState.pushNamed('/app/kecamatan');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(KecamatanExplorerScreen), findsOneWidget);
    });
  });
}
