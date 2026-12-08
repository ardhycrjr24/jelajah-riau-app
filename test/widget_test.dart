// test/widget_test.dart
// Pengujian widget otomatis untuk seluruh skenario wajib P8 (Jelajah Riau),
// dijalankan setelah berhasil melewati layar Login (tahap P9).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/widgets/kab_kota_card.dart';

import 'helpers/fake_favorit_storage.dart';

/// Helper untuk masuk menggunakan akun dummy P9 hingga tiba di `DaftarScreen`.
Future<void> _masukSebagaiAdmin(WidgetTester tester) async {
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
}

void main() {
  group('Jelajah Riau P8 — Daftar, Pencarian, dan Navigasi Detail', () {
    testWidgets('TC-01: Setelah login menampilkan 12 kabupaten/kota Riau', (
      WidgetTester tester,
    ) async {
      await _masukSebagaiAdmin(tester);

      expect(find.text('Jelajah Riau'), findsOneWidget);
      expect(find.text('12 Wilayah'), findsOneWidget);
      expect(daftarKabKota.length, 12);

      // Pastikan seluruh 12 item dapat ditemukan saat daftar digulir
      final listFinder = find.byType(Scrollable).first;
      for (final item in daftarKabKota) {
        await tester.scrollUntilVisible(
          find.text(item.nama),
          250,
          scrollable: listFinder,
        );
        expect(find.text(item.nama), findsOneWidget);
        expect(find.text('${item.jenis} • ${item.ibukota}'), findsOneWidget);
      }
    });

    testWidgets(
      'TC-02: Pencarian "kam" hanya menampilkan Kampar (berdasarkan nama)',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        await tester.enterText(find.byType(TextField), 'kam');
        await tester.pump();

        expect(find.text('1 Wilayah'), findsOneWidget);
        expect(find.byType(KabKotaCard), findsOneWidget);
        expect(find.text('Kampar'), findsOneWidget);
        expect(find.text('Kabupaten • Bangkinang'), findsOneWidget);
        // Pelalawan menyebut "Sungai Kampar" di deskripsi, tidak boleh ikut muncul
        expect(find.text('Pelalawan'), findsNothing);
      },
    );

    testWidgets(
      'TC-03: Pencarian "PEKAN" (huruf besar) tetap menemukan Pekanbaru',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        await tester.enterText(find.byType(TextField), 'PEKAN');
        await tester.pump();

        expect(find.text('1 Wilayah'), findsOneWidget);
        expect(find.byType(KabKotaCard), findsOneWidget);
        expect(find.text('Pekanbaru'), findsOneWidget);
        expect(find.text('Kota • Pekanbaru'), findsOneWidget);
      },
    );

    testWidgets('TC-04: Menghapus isi kotak cari menampilkan 12 wilayah lagi', (
      WidgetTester tester,
    ) async {
      await _masukSebagaiAdmin(tester);

      await tester.enterText(find.byType(TextField), 'kam');
      await tester.pump();
      expect(find.text('1 Wilayah'), findsOneWidget);

      // Uji penghapusan lewat tombol clear di kotak pencarian
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      expect(find.text('12 Wilayah'), findsOneWidget);
      expect(find.text('Pekanbaru'), findsOneWidget);
    });

    testWidgets(
      'TC-05 & TC-06: Ketuk Bengkalis membuka Detail dan kembali ke Daftar',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        await tester.tap(find.text('Bengkalis'));
        await tester.pumpAndSettle();

        // Verifikasi AppBar, Header, Info Card (2 ListTile), dan Deskripsi
        expect(find.text('Kabupaten Bengkalis'), findsOneWidget);
        expect(find.byIcon(Icons.location_city), findsOneWidget);
        expect(find.text('Ibu Kota'), findsOneWidget);
        expect(find.text('Koordinat'), findsOneWidget);
        expect(find.text('1.4700, 102.1000'), findsOneWidget);
        expect(
          find.text(
            'Kabupaten pesisir di tepi Selat Malaka dengan budaya Melayu yang kuat.',
          ),
          findsOneWidget,
        );

        // Tekan tombol kembali ke layar daftar
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('Jelajah Riau'), findsOneWidget);
        expect(find.text('12 Wilayah'), findsOneWidget);
      },
    );

    testWidgets(
      'TC-07: Pencarian "xyz" tidak crash, tampil empty state, dan bisa reset',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pump();

        expect(find.text('0 Wilayah'), findsOneWidget);
        expect(find.byType(KabKotaCard), findsNothing);
        expect(find.text('Tidak ditemukan'), findsOneWidget);
        expect(find.text('Reset pencarian'), findsOneWidget);

        // Uji tombol Reset pencarian
        await tester.tap(find.text('Reset pencarian'));
        await tester.pump();

        expect(find.text('12 Wilayah'), findsOneWidget);
        expect(find.text('Pekanbaru'), findsOneWidget);
      },
    );

    testWidgets(
      'TC-08: Navigasi daftar ke detail berhasil untuk seluruh 12 kabupaten/kota',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        for (final item in daftarKabKota) {
          final listFinder = find.byType(Scrollable).first;
          await tester.scrollUntilVisible(
            find.text(item.nama),
            250,
            scrollable: listFinder,
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text(item.nama));
          await tester.pumpAndSettle();

          final expectedCoord =
              '${item.lat.toStringAsFixed(4)}, ${item.lon.toStringAsFixed(4)}';
          expect(find.text(item.namaLengkap), findsOneWidget);
          expect(find.text(item.ibukota), findsAtLeastNWidgets(1));
          expect(find.text(expectedCoord), findsOneWidget);
          expect(find.text(item.deskripsi), findsOneWidget);

          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('Jelajah Riau'), findsOneWidget);
        }
      },
    );

    testWidgets('TC-09: Aplikasi memakai tema Material 3 dengan seed teal', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        JelajahRiauApp(favoritStorage: FakeFavoritStorage()),
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Jelajah Riau');
      expect(materialApp.theme?.useMaterial3, isTrue);

      final expectedPrimary = ColorScheme.fromSeed(
        seedColor: Colors.teal,
      ).primary;
      expect(materialApp.theme?.colorScheme.primary, expectedPrimary);
    });
  });
}
