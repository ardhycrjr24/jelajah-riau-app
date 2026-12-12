// test/widget_test.dart
// Pengujian widget otomatis (REKOMENDASI TEKNIS — quality gate proyek) untuk seluruh
// skenario wajib P8 (Jelajah Riau V2.1), dijalankan setelah melewati layar Login (P9).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kab_kota_photos.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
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

Finder _daftarListScrollable() {
  return find.descendant(
    of: find.descendant(
      of: find.byType(DaftarScreen),
      matching: find.byType(ListView),
    ),
    matching: find.byType(Scrollable),
  );
}

/// Menggulir daftar direktori ke atas lalu mencari target dengan [Key] eksplisit
/// agar pengujian urutan `daftarKabKota` bekerja bersih pada direktori 3 koridor.
Future<void> _scrollKeItemDirektori(
  WidgetTester tester,
  Finder target,
) async {
  final listScrollable = _daftarListScrollable();
  final state = tester.state<ScrollableState>(listScrollable);
  if (state.position.pixels > 0) {
    state.position.jumpTo(0);
    await tester.pumpAndSettle();
  }
  await tester.scrollUntilVisible(
    target,
    240,
    scrollable: listScrollable,
    maxScrolls: 30,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Jelajah Riau P8 V2.1 — Daftar, Pencarian, dan Navigasi Detail', () {
    testWidgets('TC-01: Setelah login menampilkan 12 kabupaten/kota Riau', (
      WidgetTester tester,
    ) async {
      await _masukSebagaiAdmin(tester);

      expect(find.text('Jelajah Riau'), findsOneWidget);
      expect(find.text('12 Wilayah'), findsOneWidget);
      expect(daftarKabKota.length, 12);

      // Pastikan seluruh 12 item dapat ditemukan pada direktori 3 koridor
      for (final item in daftarKabKota) {
        final itemFinder = find.byKey(Key('koridor_item_${item.id}'));
        await _scrollKeItemDirektori(tester, itemFinder);
        expect(itemFinder, findsOneWidget);
        expect(
          find.descendant(of: itemFinder, matching: find.text(item.nama)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: itemFinder,
            matching: find.text('Ibu Kota: ${item.ibukota}'),
          ),
          findsOneWidget,
        );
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
        expect(find.text('Ibu Kota: Bangkinang'), findsOneWidget);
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
        expect(find.text('Ibu Kota: Pekanbaru'), findsOneWidget);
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
      expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);
    });

    testWidgets(
      'TC-05 & TC-06: Ketuk Bengkalis membuka Detail V2.1 dan kembali ke Daftar',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        final bengkalisItem = find.byKey(const Key('koridor_item_3'));
        await _scrollKeItemDirektori(tester, bengkalisItem);
        await tester.tap(bengkalisItem);
        await tester.pumpAndSettle();

        // Verifikasi Hero Foto V2.1, Nama Lengkap, Info Card (2 ListTile), dan Deskripsi
        expect(find.text('Kabupaten Bengkalis'), findsOneWidget);
        final heroPhotoBox = tester.widget<DecoratedBox>(
          find.byKey(const Key('detail_hero_photo')),
        );
        final heroDecoration = heroPhotoBox.decoration as BoxDecoration;
        expect(heroDecoration.image?.image, isA<AssetImage>());
        expect(
          (heroDecoration.image!.image as AssetImage).assetName,
          'assets/images/bengkalis-rumah-melayu.jpg',
        );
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
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);
      },
    );

    testWidgets(
      'TC-08: Navigasi daftar ke detail berhasil untuk seluruh 12 kabupaten/kota',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        for (final item in daftarKabKota) {
          final itemFinder = find.byKey(Key('koridor_item_${item.id}'));
          await _scrollKeItemDirektori(tester, itemFinder);

          await tester.tap(itemFinder);
          await tester.pumpAndSettle();

          final expectedCoord =
              '${item.lat.toStringAsFixed(4)}, ${item.lon.toStringAsFixed(4)}';
          expect(find.text(item.namaLengkap), findsOneWidget);
          expect(find.text(item.ibukota), findsAtLeastNWidgets(1));
          expect(find.text(expectedCoord), findsOneWidget);
        expect(find.text(item.deskripsi), findsOneWidget);

          final photoMeta = fotoUntukKabKota(item.id)!;
          expect(find.text(photoMeta.namaDestinasi), findsAtLeastNWidgets(1));
          expect(
            find.text('${photoMeta.fotografer} · ${photoMeta.lisensi}'),
            findsAtLeastNWidgets(1),
          );
          expect(find.textContaining('Foto:'), findsNothing);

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

    testWidgets(
      'TC-10 (V2.1 M4): Hero Search Recovery, klik Hero Istana Siak, dan multi-hasil "ro"',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        // Awal: Hero Istana Siak tampil
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);

        // Tap search -> fokus -> Hero disembunyikan
        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(find.byKey(const Key('hero_istana_siak_card')), findsNothing);

        // Ketik "ro" -> tampil tepat 2 wilayah (Rokan Hilir & Rokan Hulu)
        await tester.enterText(find.byType(TextField), 'ro');
        await tester.pump();
        expect(find.text('2 Wilayah'), findsOneWidget);
        expect(find.text('Rokan Hilir'), findsOneWidget);
        expect(find.text('Rokan Hulu'), findsOneWidget);
        expect(find.byType(KabKotaCard), findsNWidgets(2));

        // Reset via tombol Reset -> query kosong & fokus dilepas -> Hero kembali tampil
        await tester.tap(find.byKey(const Key('search_meta_reset_btn')));
        await tester.pump();
        expect(find.text('12 Wilayah'), findsOneWidget);
        expect(find.byKey(const Key('hero_istana_siak_card')), findsOneWidget);

        // Ketuk Hero Istana Siak membuka Detail Kabupaten Siak
        await tester.tap(find.byKey(const Key('hero_istana_siak_card')));
        await tester.pumpAndSettle();
        expect(find.text('Kabupaten Siak'), findsOneWidget);
      },
    );

    testWidgets(
      'TC-11 (V2.1 M4 rev4): Akhir direktori menampilkan footer tepat 3 baris',
      (WidgetTester tester) async {
        await _masukSebagaiAdmin(tester);

        final listFinder = _daftarListScrollable();
        await tester.scrollUntilVisible(
          find.text('© 2026 · @ardhycrjr24 · Anak Terubuk Dev'),
          250,
          scrollable: listFinder,
        );
        await tester.pumpAndSettle();

        expect(find.text('12 Kabupaten & Kota di Riau'), findsOneWidget);
        expect(
          find.text('Foto Dokumentasi · Wikimedia Commons'),
          findsOneWidget,
        );
        expect(
          find.text('© 2026 · @ardhycrjr24 · Anak Terubuk Dev'),
          findsOneWidget,
        );
      },
    );
  });
}
