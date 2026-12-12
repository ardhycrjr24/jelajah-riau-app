// test/edit_profil_snackbar_test.dart
// Pengujian widget untuk alur Edit Nama dan branded toast berbasis SnackBar di ProfilScreen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/edit_profil_screen.dart';
import 'package:jelajah_riau/screens/profil_screen.dart';
import 'package:jelajah_riau/theme/app_theme.dart';

import 'helpers/fake_favorit_storage.dart';

Future<void> _masukKeTabProfil(WidgetTester tester) async {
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

  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
  expect(find.byType(ProfilScreen), findsOneWidget);
}

void main() {
  group('Edit Nama — Branded Toast SnackBar & Validasi', () {
    testWidgets(
      'Menyimpan nama baru memperbarui state Profil dan menampilkan branded toast "Nama berhasil diperbarui"',
      (WidgetTester tester) async {
        await _masukKeTabProfil(tester);

        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );

        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(EditProfilScreen), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          '  Riau Explorer  ',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(EditProfilScreen), findsNothing);
        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'Riau Explorer',
        );
        // Inisial CircleAvatar ikut terbarui langsung mengikuti nama terbaru
        expect(find.text('R'), findsOneWidget);

        // Verifikasi berbasis SnackBar floating dengan durasi 2-3 detik
        final snackBarFinder = find.byType(SnackBar);
        expect(snackBarFinder, findsOneWidget);
        final snackBar = tester.widget<SnackBar>(snackBarFinder);
        expect(snackBar.behavior, SnackBarBehavior.floating);
        expect(
          snackBar.duration.inMilliseconds,
          inInclusiveRange(2000, 3000),
        );

        // Verifikasi konten branded toast (teks, ikon check_circle, warna teal utama, lebar compact)
        expect(find.text('Nama berhasil diperbarui'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        final toastFinder = find.byKey(const Key('profil_nama_toast'));
        expect(toastFinder, findsOneWidget);
        final toastContainer = tester.widget<Container>(toastFinder);
        final decoration = toastContainer.decoration! as BoxDecoration;
        expect(decoration.color, AppColors.materialTeal);

        final screenWidth =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(tester.getSize(toastFinder).width, lessThan(screenWidth * 0.75));
      },
    );

    testWidgets(
      'Menekan Simpan tanpa perubahan nama (termasuk hanya spasi tepi) tidak menampilkan SnackBar',
      (WidgetTester tester) async {
        await _masukKeTabProfil(tester);

        // 1. Tekan Simpan langsung tanpa mengubah teks
        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Nama berhasil diperbarui'), findsNothing);

        // 2. Tambahkan hanya spasi di awal/akhir namun nilai setelah trim tetap sama
        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          '   admin   ',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Nama berhasil diperbarui'), findsNothing);
      },
    );

    testWidgets(
      'Membatalkan Edit Nama lewat tombol kembali tidak mengubah nama dan tidak menampilkan SnackBar',
      (WidgetTester tester) async {
        await _masukKeTabProfil(tester);

        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Nama Dibatalkan',
        );
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.byType(ProfilScreen), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('profil_nama_text'))).data,
          'admin',
        );
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Nama berhasil diperbarui'), findsNothing);
      },
    );

    testWidgets(
      'Validasi gagal (kosong / < 3 karakter) hanya tampil di TextFormField tanpa SnackBar tambahan',
      (WidgetTester tester) async {
        await _masukKeTabProfil(tester);

        await tester.tap(find.byKey(const Key('profil_edit_nama_btn')));
        await tester.pumpAndSettle();

        // Kasus 1: kosong / hanya spasi
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          '   ',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(EditProfilScreen), findsOneWidget);
        expect(find.text('Nama wajib diisi'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Nama berhasil diperbarui'), findsNothing);

        // Kasus 2: kurang dari 3 karakter
        await tester.enterText(
          find.byKey(const Key('edit_profil_nama_field')),
          'Ab',
        );
        await tester.tap(find.byKey(const Key('edit_profil_simpan_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(EditProfilScreen), findsOneWidget);
        expect(find.text('Nama minimal 3 karakter'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Nama berhasil diperbarui'), findsNothing);
      },
    );
  });
}
