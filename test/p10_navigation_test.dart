// test/p10_navigation_test.dart
// Pengujian widget otomatis untuk 8 kasus uji wajib Jobsheet P10 + 3 kasus mandiri.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/edit_profil_screen.dart';
import 'package:jelajah_riau/screens/favorit_screen.dart';
import 'package:jelajah_riau/screens/home_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/profil_screen.dart';

import 'helpers/fake_favorit_storage.dart';

/// Helper untuk masuk lewat LoginScreen dengan akun dummy hingga tiba di HomeScreen.
Future<void> _loginKeHome(
  WidgetTester tester, {
  String email = 'admin@jelajahriau.id',
}) async {
  await tester.pumpWidget(
    JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
  );
  await tester.enterText(find.byKey(const Key('login_email_field')), email);
  await tester.enterText(
    find.byKey(const Key('login_password_field')),
    'riau123',
  );
  await tester.tap(find.byKey(const Key('login_submit_btn')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  group('Widget Test P10 — Navigasi Multi-Layar, Alur Data, & State Tab', () {
    testWidgets(
      'P10-01: Login akun benar masuk ke HomeScreen dengan tab Jelajah aktif',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);

        final home = tester.widget<HomeScreen>(find.byType(HomeScreen));
        expect(home.email, 'admin@jelajahriau.id');

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 0);
        expect(find.byType(DaftarScreen), findsOneWidget);
        expect(find.text('12 Wilayah'), findsOneWidget);
      },
    );

    testWidgets(
      'P10-02: Di HomeScreen, Back tidak kembali ke LoginScreen (route root)',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        final homeContext = tester.element(find.byType(HomeScreen));
        expect(Navigator.of(homeContext).canPop(), isFalse);
        expect(find.byType(LoginScreen), findsNothing);

        // Simulasikan tombol back sistem Android — tetap tidak kembali ke Login
        final popped = await Navigator.of(homeContext).maybePop();
        await tester.pumpAndSettle();
        expect(popped, isFalse);
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
      },
    );

    testWidgets(
      'P10-03: Ketik di kotak cari -> buka Detail -> Back, teks pencarian tetap ada',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.enterText(find.byType(TextField), 'kam');
        await tester.pump();
        expect(find.text('Kampar'), findsOneWidget);
        expect(find.text('1 Wilayah'), findsOneWidget);

        // Buka Detail Kampar lalu kembali
        await tester.tap(find.text('Kampar'));
        await tester.pumpAndSettle();
        expect(find.byType(DetailScreen), findsOneWidget);
        expect(find.text('Kabupaten Kampar'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        final searchField = tester.widget<TextField>(find.byType(TextField));
        expect(searchField.controller?.text, 'kam');
        expect(find.text('Kampar'), findsOneWidget);
        expect(find.text('1 Wilayah'), findsOneWidget);

        // Pindah ke tab Favorit lalu kembali ke Jelajah — teks pencarian tetap terjaga
        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Jelajah'));
        await tester.pumpAndSettle();

        final searchFieldAfterTab = tester.widget<TextField>(
          find.byType(TextField),
        );
        expect(searchFieldAfterTab.controller?.text, 'kam');
        expect(find.text('1 Wilayah'), findsOneWidget);
      },
    );

    testWidgets(
      'P10-04: Buka tab Favorit menampilkan AppBar "Favorit" dan "Belum ada favorit"',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 1);
        expect(find.byType(FavoritScreen), findsOneWidget);
        expect(find.text('Belum ada favorit'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Favorit'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'P10-05: Edit nama -> Simpan menampilkan nama baru (ter-trim) di Profil',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(find.byKey(const Key('profil_nama_text')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_email_text'))).data,
          'admin@jelajahriau.id',
        );

        // Buka EditProfilScreen dan verifikasi nilai awal
        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(EditProfilScreen), findsOneWidget);
        expect(find.text('admin'), findsOneWidget);

        // Masukkan nama baru dengan spasi di tepi lalu Simpan
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          '  Ardiansyah  ',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(EditProfilScreen), findsNothing);
        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'Ardiansyah',
        );
      },
    );

    testWidgets(
      'P10-06: Edit nama -> tekan Back tanpa simpan, nama tidak berubah dan tidak error',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();

        // Ubah isi kolom tetapi jangan tekan Simpan
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Nama Batal',
        );
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.byType(EditProfilScreen), findsNothing);
        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );
      },
    );

    testWidgets(
      'P10-07: Ganti nama -> pindah tab Jelajah & Favorit -> kembali ke Profil, nama baru tetap ada',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Riau Explorer',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'Riau Explorer',
        );

        // Pindah ke tab Jelajah lalu Favorit lalu kembali ke Profil
        await tester.tap(find.text('Jelajah'));
        await tester.pumpAndSettle();
        expect(find.byType(DaftarScreen), findsOneWidget);

        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();
        expect(find.text('Belum ada favorit'), findsOneWidget);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'Riau Explorer',
        );
        expect(
          find.descendant(
            of: find.byType(CircleAvatar),
            matching: find.text('R'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'P10-08: Keluar (konfirmasi) memakai pushAndRemoveUntil sehingga Back tetap di Login',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();

        // Konfirmasi di AlertDialog
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Keluar dari akun?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('logout_konfirmasi_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);

        final loginContext = tester.element(find.byType(LoginScreen));
        expect(Navigator.of(loginContext).canPop(), isFalse);
        final popped = await Navigator.of(loginContext).maybePop();
        await tester.pumpAndSettle();
        expect(popped, isFalse);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      },
    );

    testWidgets(
      'P10-09 (Mandiri 1): Validasi EditProfilScreen menolak nama kosong dan < 3 karakter',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();

        // Uji nama kosong (hanya spasi)
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          '   ',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pump();
        expect(find.text('Nama wajib diisi'), findsOneWidget);
        expect(find.byType(EditProfilScreen), findsOneWidget);

        // Uji nama kurang dari 3 karakter
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Al',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pump();
        expect(find.text('Nama minimal 3 karakter'), findsOneWidget);
        expect(find.byType(EditProfilScreen), findsOneWidget);
      },
    );

    testWidgets(
      'P10-10 (Mandiri 2): Membatalkan dialog konfirmasi logout tetap bertahan di Profil',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.byKey(const Key('logout_batal_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
      },
    );

    testWidgets(
      'P10-11 (Mandiri 3): HomeScreen memakai NavigationBar Material 3 dan IndexedStack',
      (WidgetTester tester) async {
        await _loginKeHome(tester);

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(BottomNavigationBar), findsNothing);
        expect(find.byType(IndexedStack), findsOneWidget);

        final indexedStack = tester.widget<IndexedStack>(
          find.byType(IndexedStack),
        );
        expect(indexedStack.children.length, 3);
      },
    );
  });
}
