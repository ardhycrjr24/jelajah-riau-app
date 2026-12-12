// test/overscroll_behavior_test.dart
// Pengujian regresi bugfix efek stretch overscroll Android pada Jelajah Riau.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/edit_profil_screen.dart';
import 'package:jelajah_riau/screens/favorit_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/profil_screen.dart';
import 'package:jelajah_riau/screens/register_screen.dart';

import 'helpers/fake_favorit_storage.dart';

Future<void> _loginDemo(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('login_email_field')),
    'admin@jelajahriau.id',
  );
  await tester.enterText(
    find.byKey(const Key('login_password_field')),
    'riau123',
  );
  await tester.tap(find.byKey(const Key('login_submit_btn')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Finder _daftarListScrollable() {
  return find.descendant(
    of: find.descendant(
      of: find.byType(DaftarScreen),
      matching: find.byType(ListView),
    ),
    matching: find.byType(Scrollable),
  );
}

void main() {
  group(
    'Bugfix Android Overscroll Stretch Effect',
    () {
      testWidgets(
        'MaterialApp memakai NoOverscrollScrollBehavior tanpa StretchingOverscrollIndicator di seluruh layar gulir',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.pumpAndSettle();

          // 1. LoginScreen
          final materialApp =
              tester.widget<MaterialApp>(find.byType(MaterialApp));
          expect(materialApp.scrollBehavior, isA<NoOverscrollScrollBehavior>());
          expect(find.byType(LoginScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);

          // 2. RegisterScreen
          await tester.tap(find.text('Daftar'));
          await tester.pumpAndSettle();
          expect(find.byType(RegisterScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);
          await tester.pageBack();
          await tester.pumpAndSettle();

          // 3. Login -> DaftarScreen (Tab Jelajah)
          await _loginDemo(tester);
          expect(find.byType(DaftarScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);

          // 4. DetailScreen
          final pekanbaruItem = find.byKey(const Key('koridor_item_1'));
          await tester.scrollUntilVisible(
            pekanbaruItem,
            220,
            scrollable: _daftarListScrollable(),
          );
          await tester.tap(pekanbaruItem);
          await tester.pumpAndSettle();
          expect(find.byType(DetailScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);
          await tester.tap(find.byTooltip('Back').first);
          await tester.pumpAndSettle();

          // 5. FavoritScreen (Tab Favorit)
          await tester.tap(find.text('Favorit'));
          await tester.pumpAndSettle();
          expect(find.byType(FavoritScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);

          // 6. ProfilScreen (Tab Profil)
          await tester.tap(find.text('Profil'));
          await tester.pumpAndSettle();
          expect(find.byType(ProfilScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);

          // 7. EditProfilScreen
          await tester.tap(find.text('Edit Nama'));
          await tester.pumpAndSettle();
          expect(find.byType(EditProfilScreen), findsOneWidget);
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(find.byType(GlowingOverscrollIndicator), findsNothing);
        },
        variant: const TargetPlatformVariant(<TargetPlatform>{
          TargetPlatform.android,
        }),
      );

      testWidgets(
        'DaftarScreen: scroll normal berjalan, overscroll atas & bawah menjaga ukuran & posisi widget tetap stabil',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.pumpAndSettle();
          await _loginDemo(tester);

          final listFinder = find.byType(ListView);
          final listScrollable = _daftarListScrollable();
          expect(listFinder, findsOneWidget);

          final heroFinder = find.text('Istana Siak Sri Indrapura');
          expect(heroFinder, findsOneWidget);
          final heroRectBefore = tester.getRect(heroFinder);

          // Tarik melewati batas atas pada posisi awal
          final topGesture = await tester.startGesture(const Offset(400, 260));
          await topGesture.moveBy(const Offset(0, 260));
          await tester.pump();
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(tester.getRect(heroFinder), equals(heroRectBefore));
          await topGesture.up();
          await tester.pumpAndSettle();

          // Scroll normal ke bawah lalu kembali ke atas
          await tester.drag(listFinder, const Offset(0, -350));
          await tester.pumpAndSettle();
          final scrollableState = tester.state<ScrollableState>(listScrollable);
          expect(scrollableState.position.pixels, greaterThan(0));

          await tester.drag(listFinder, const Offset(0, 450));
          await tester.pumpAndSettle();
          expect(scrollableState.position.pixels, equals(0));

          // Scroll sampai batas paling bawah
          final footerFinder = find.text('12 Kabupaten & Kota di Riau');
          await tester.scrollUntilVisible(
            footerFinder,
            260,
            scrollable: listScrollable,
          );
          await tester.drag(listFinder, const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(footerFinder, findsOneWidget);
          final footerRectBefore = tester.getRect(footerFinder);

          // Tarik melewati batas bawah
          final bottomGesture =
              await tester.startGesture(const Offset(400, 420));
          await bottomGesture.moveBy(const Offset(0, -260));
          await tester.pump();
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(tester.getRect(footerFinder), equals(footerRectBefore));
          await bottomGesture.up();
          await tester.pumpAndSettle();
        },
        variant: const TargetPlatformVariant(<TargetPlatform>{
          TargetPlatform.android,
        }),
      );

      testWidgets(
        'DetailScreen: scroll normal berjalan, overscroll atas & bawah menjaga ukuran & posisi widget tetap stabil',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.pumpAndSettle();
          await _loginDemo(tester);

          final pekanbaruItem = find.byKey(const Key('koridor_item_1'));
          await tester.scrollUntilVisible(
            pekanbaruItem,
            220,
            scrollable: _daftarListScrollable(),
          );
          await tester.tap(pekanbaruItem);
          await tester.pumpAndSettle();
          expect(find.byType(DetailScreen), findsOneWidget);

          final titleFinder = find.text('Kota Pekanbaru');
          expect(titleFinder, findsOneWidget);
          final titleRectBefore = tester.getRect(titleFinder);

          // Overscroll batas atas pada DetailScreen
          final topGesture = await tester.startGesture(const Offset(400, 260));
          await topGesture.moveBy(const Offset(0, 260));
          await tester.pump();
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(tester.getRect(titleFinder), equals(titleRectBefore));
          await topGesture.up();
          await tester.pumpAndSettle();

          // Scroll sampai bawah DetailScreen
          final detailScrollable = find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          );
          final wikiFinder = find.text('Baca di Wikipedia');
          await tester.scrollUntilVisible(
            wikiFinder,
            220,
            scrollable: detailScrollable,
          );
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();
          expect(wikiFinder, findsOneWidget);
          final wikiRectBefore = tester.getRect(wikiFinder);

          // Overscroll batas bawah pada DetailScreen
          final bottomGesture =
              await tester.startGesture(const Offset(400, 420));
          await bottomGesture.moveBy(const Offset(0, -260));
          await tester.pump();
          expect(find.byType(StretchingOverscrollIndicator), findsNothing);
          expect(tester.getRect(wikiFinder), equals(wikiRectBefore));
          await bottomGesture.up();
          await tester.pumpAndSettle();
        },
        variant: const TargetPlatformVariant(<TargetPlatform>{
          TargetPlatform.android,
        }),
      );
    },
  );
}
