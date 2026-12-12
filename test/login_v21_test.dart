// test/login_v21_test.dart
// Verifikasi header LoginScreen memakai logo kapal layar bersama Splash V2.1.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/widgets/jelajah_crest.dart';

void main() {
  testWidgets('LoginScreen memakai crest, ivory, dan judul Playfair V2.1', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    final crestFinder = find.byKey(const Key('login_crest'));
    expect(crestFinder, findsOneWidget);
    expect(find.byType(JelajahCrest), findsOneWidget);
    expect(JelajahCrest.assetPath, 'assets/images/splash-crest.png');
    expect(
      tester.widget<JelajahCrest>(crestFinder).size,
      greaterThanOrEqualTo(84),
    );

    // Header lama (ikon kompas) tidak boleh tersisa.
    expect(find.byIcon(Icons.explore), findsNothing);

    final judul = tester.widget<Text>(find.text('Jelajah Riau'));
    expect(judul.style?.fontFamily, AppTheme.editorialFontFamily);
    expect(judul.style?.color, AppColors.riauForest);
    expect(
      find.text('Panduan 12 Kabupaten & Kota di Provinsi Riau'),
      findsOneWidget,
    );

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, ConceptBColors.ivoryBg);

    // Seluruh kontrol form login tetap tersedia.
    expect(find.byKey(const Key('login_email_field')), findsOneWidget);
    expect(find.byKey(const Key('login_password_field')), findsOneWidget);
    expect(find.byKey(const Key('login_submit_btn')), findsOneWidget);
    expect(find.byKey(const Key('login_to_register_btn')), findsOneWidget);
  });
}
