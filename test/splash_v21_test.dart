// test/splash_v21_test.dart
// Verifikasi Splash V2.1 muncul sebagai layar pembuka dan berpindah ke LoginScreen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/splash_screen.dart';

import 'helpers/fake_favorit_storage.dart';

void main() {
  testWidgets('JelajahRiauApp memakai Splash V2.1 sebagai layar pembuka', (
    tester,
  ) async {
    await tester.pumpWidget(
      JelajahRiauApp(showSplash: true, favoritStorage: FakeFavoritStorage()),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Jelajah Riau'), findsOneWidget);
    expect(find.text('Temukan Pesona Bumi Lancang Kuning'), findsOneWidget);
    expect(
      find.text('Pantai Pesona, Pulau Rupat · Kabupaten Bengkalis'),
      findsOneWidget,
    );
    expect(find.text('12 KABUPATEN & KOTA · PROVINSI RIAU'), findsOneWidget);
  });

  testWidgets('Splash V2.1 berpindah ke LoginScreen satu kali', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          waitForFirstFrame: false,
          duration: Duration(milliseconds: 60),
        ),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
