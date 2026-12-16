// test/p9_auth_test.dart
// Pengujian unit validator dan pengujian widget seluruh skenario wajib & mandiri P9.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/screens/register_screen.dart';
import 'package:jelajah_riau/utils/validators.dart';

import 'helpers/fake_favorit_storage.dart';

void main() {
  group('Unit Test Validator P9 (lib/utils/validators.dart)', () {
    test(
      'V-01: validateEmail menolak kosong/format salah dan menerima spasi tepi',
      () {
        expect(validateEmail(null), 'Email wajib diisi');
        expect(validateEmail(''), 'Email wajib diisi');
        expect(validateEmail('   '), 'Email wajib diisi');
        expect(validateEmail('budi'), 'Format email tidak valid');
        expect(validateEmail('budi@domain'), 'Format email tidak valid');
        expect(validateEmail('admin@jelajahriau.id'), isNull);
        expect(validateEmail('  admin@jelajahriau.id  '), isNull);
      },
    );

    test(
      'V-02: validatePassword menolak kosong & < 6 karakter, menerima >= 6',
      () {
        expect(validatePassword(null), 'Password wajib diisi');
        expect(validatePassword(''), 'Password wajib diisi');
        expect(validatePassword('123'), 'Password minimal 6 karakter');
        expect(validatePassword('12345'), 'Password minimal 6 karakter');
        expect(validatePassword('riau123'), isNull);
      },
    );

    test('V-03: validateNama menolak kosong & < 3 karakter, menerima >= 3', () {
      expect(validateNama(null), 'Nama wajib diisi');
      expect(validateNama('   '), 'Nama wajib diisi');
      expect(validateNama('Al'), 'Nama minimal 3 karakter');
      expect(validateNama('Ali'), isNull);
      expect(validateNama('  Ardiansyah  '), isNull);
    });

    test(
      'V-04: validateKonfirmasiPassword menolak tidak sama dan menerima sama',
      () {
        expect(
          validateKonfirmasiPassword('', ''),
          'Konfirmasi password wajib diisi',
        );
        expect(
          validateKonfirmasiPassword('', 'riau123'),
          'Konfirmasi password tidak sama',
        );
        expect(
          validateKonfirmasiPassword('salah123', 'riau123'),
          'Konfirmasi password tidak sama',
        );
        expect(validateKonfirmasiPassword('riau123', 'riau123'), isNull);
      },
    );
  });

  group(
    'Widget Test P9 — Login, Registrasi, Validasi, Loading, & Integrasi P8',
    () {
      testWidgets(
        'P9-01: Login email dikosongkan menampilkan "Email wajib diisi"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          expect(find.byType(LoginScreen), findsOneWidget);

          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            'riau123',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();

          expect(find.text('Email wajib diisi'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-02: Login email "budi" menampilkan "Format email tidak valid"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'budi',
          );
          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            'riau123',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();

          expect(find.text('Format email tidak valid'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-03: Login password "123" menampilkan "Password minimal 6 karakter"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'admin@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            '123',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();

          expect(find.text('Password minimal 6 karakter'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-04: Login email dengan spasi di akhir + password benar tetap masuk',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'admin@jelajahriau.id   ',
          );
          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            'riau123',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();

          expect(find.text('Memproses...'), findsOneWidget);

          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();

          expect(find.byType(DaftarScreen), findsOneWidget);
          expect(find.text('12 Wilayah'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-05: Login akun salah menampilkan SnackBar "Email atau password salah"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'admin@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            'salah123',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();

          expect(find.byType(LoginScreen), findsOneWidget);
          expect(find.byType(DaftarScreen), findsNothing);
          expect(find.text('Email atau password salah'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-06: Login benar memakai pushReplacement sehingga back tidak kembali ke Login',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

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

          expect(find.byType(DaftarScreen), findsOneWidget);
          expect(find.byType(LoginScreen), findsNothing);

          final daftarContext = tester.element(find.byType(DaftarScreen));
          expect(Navigator.of(daftarContext).canPop(), isFalse);
        },
      );

      testWidgets(
        'P9-07: Menekan Masuk dua kali cepat menonaktifkan tombol saat loading',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'admin@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('login_password_field')),
            'riau123',
          );

          final tombolMasuk = find.byKey(const Key('login_submit_btn'));
          await tester.tap(tombolMasuk);
          await tester.pump();

          // Pastikan tombol nonaktif dan menampilkan indikator loading
          final buttonWidget = tester.widget<FilledButton>(tombolMasuk);
          expect(buttonWidget.onPressed, isNull);
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(find.text('Memproses...'), findsOneWidget);

          // Ketuk ulang saat loading — tidak boleh crash maupun memicu ganda
          await tester.tap(tombolMasuk, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.byType(LoginScreen), findsOneWidget);

          // Selesaikan sisa waktu simulasi 1 detik
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpAndSettle();
          expect(find.byType(DaftarScreen), findsOneWidget);
        },
      );

      testWidgets(
        'P9-08: Registrasi nama "Al" menampilkan "Nama minimal 3 karakter"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();
          expect(find.byType(RegisterScreen), findsOneWidget);

          await tester.enterText(
            find.byKey(const Key('register_nama_field')),
            'Al',
          );
          await tester.enterText(
            find.byKey(const Key('register_email_field')),
            'ardi@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('register_password_field')),
            'riau123',
          );
          await tester.enterText(
            find.byKey(const Key('register_konfirmasi_field')),
            'riau123',
          );

          await tester.ensureVisible(
            find.byKey(const Key('register_submit_btn')),
          );
          await tester.tap(find.byKey(const Key('register_submit_btn')));
          await tester.pump();

          expect(find.text('Nama minimal 3 karakter'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-09: Registrasi konfirmasi berbeda menampilkan "Konfirmasi password tidak sama"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.byKey(const Key('register_nama_field')),
            'Ardiansyah',
          );
          await tester.enterText(
            find.byKey(const Key('register_email_field')),
            'ardi@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('register_password_field')),
            'riau123',
          );
          await tester.enterText(
            find.byKey(const Key('register_konfirmasi_field')),
            'berbeda123',
          );

          await tester.ensureVisible(
            find.byKey(const Key('register_submit_btn')),
          );
          await tester.tap(find.byKey(const Key('register_submit_btn')));
          await tester.pump();

          expect(find.text('Konfirmasi password tidak sama'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-10: Registrasi valid menampilkan SnackBar simulasi dan kembali ke Login',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.byKey(const Key('register_nama_field')),
            'Ardiansyah',
          );
          await tester.enterText(
            find.byKey(const Key('register_email_field')),
            'ardi@jelajahriau.id',
          );
          await tester.enterText(
            find.byKey(const Key('register_password_field')),
            'riau123',
          );
          await tester.enterText(
            find.byKey(const Key('register_konfirmasi_field')),
            'riau123',
          );

          await tester.ensureVisible(
            find.byKey(const Key('register_submit_btn')),
          );
          await tester.tap(find.byKey(const Key('register_submit_btn')));
          await tester.pumpAndSettle();

          expect(find.byType(LoginScreen), findsOneWidget);
          expect(find.byType(RegisterScreen), findsNothing);
          expect(find.text('Registrasi berhasil (simulasi)'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-11 (Mandiri 1): Login password dikosongkan menampilkan "Password wajib diisi"',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.enterText(
            find.byKey(const Key('login_email_field')),
            'admin@jelajahriau.id',
          );
          await tester.tap(find.byKey(const Key('login_submit_btn')));
          await tester.pump();

          expect(find.text('Password wajib diisi'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-12 (Mandiri 2): Password default tersembunyi (obscureText: true) dan ikon mata berfungsi',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          final pwdTextFieldFinder = find.descendant(
            of: find.byKey(const Key('login_password_field')),
            matching: find.byType(EditableText),
          );
          final emailTextFieldFinder = find.descendant(
            of: find.byKey(const Key('login_email_field')),
            matching: find.byType(EditableText),
          );

          // Cek default keyboard email & obscureText password
          expect(
            tester.widget<EditableText>(emailTextFieldFinder).keyboardType,
            TextInputType.emailAddress,
          );
          expect(
            tester.widget<EditableText>(pwdTextFieldFinder).obscureText,
            isTrue,
          );

          // Ketuk ikon mata untuk menampilkan password
          await tester.tap(find.byKey(const Key('login_password_eye_btn')));
          await tester.pump();
          expect(
            tester.widget<EditableText>(pwdTextFieldFinder).obscureText,
            isFalse,
          );

          // Ketuk lagi untuk menyembunyikan kembali
          await tester.tap(find.byKey(const Key('login_password_eye_btn')));
          await tester.pump();
          expect(
            tester.widget<EditableText>(pwdTextFieldFinder).obscureText,
            isTrue,
          );
        },
      );

      testWidgets(
        'P9-13: Navigasi Login -> Registrasi -> Login (tombol Masuk & tombol Back)',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();
          expect(find.byType(RegisterScreen), findsOneWidget);

          // Kembali lewat tautan "Masuk"
          await tester.ensureVisible(
            find.byKey(const Key('register_to_login_btn')),
          );
          await tester.tap(find.byKey(const Key('register_to_login_btn')));
          await tester.pumpAndSettle();
          expect(find.byType(LoginScreen), findsOneWidget);

          // Buka lagi lalu kembali lewat tombol Back AppBar
          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.byType(LoginScreen), findsOneWidget);
        },
      );

      testWidgets(
        'P9-14: Validasi seluruh kolom kosong pada Registrasi tampil serentak',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );
          await tester.tap(find.byKey(const Key('login_to_register_btn')));
          await tester.pumpAndSettle();

          await tester.ensureVisible(
            find.byKey(const Key('register_submit_btn')),
          );
          await tester.tap(find.byKey(const Key('register_submit_btn')));
          await tester.pump();

          expect(find.text('Nama wajib diisi'), findsOneWidget);
          expect(find.text('Email wajib diisi'), findsOneWidget);
          expect(find.text('Password wajib diisi'), findsOneWidget);
          expect(find.text('Konfirmasi password wajib diisi'), findsOneWidget);
        },
      );

      testWidgets(
        'P9-15: Setelah login berhasil, pencarian & navigasi detail P8 berfungsi penuh',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
          );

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

          expect(find.byType(DaftarScreen), findsOneWidget);

          // Uji pencarian "kam" -> Kampar -> Detail Kampar
          await tester.enterText(find.byType(TextField), 'kam');
          await tester.pump();
          expect(find.text('Kampar'), findsOneWidget);
          expect(find.text('1 Wilayah'), findsOneWidget);

          await tester.tap(find.text('Kampar'));
          await tester.pumpAndSettle();
          expect(find.byType(DetailScreen), findsOneWidget);
          expect(find.text('Kabupaten Kampar'), findsOneWidget);
          expect(find.text('Bangkinang'), findsWidgets);
        },
      );
    },
  );
}
