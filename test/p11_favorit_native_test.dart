// test/p11_favorit_native_test.dart
// Pengujian unit & widget otomatis P11 di Dart VM menggunakan FakeFavoritStorage
// dan peluncur URL mock.
// Catatan: Pengujian fake/mock di Dart VM BUKAN bukti bahwa SQLite native,
// browser Android nyata, atau dialer Android nyata telah diverifikasi di perangkat.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kontak.dart';
import 'package:jelajah_riau/main.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/daftar_screen.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/screens/favorit_screen.dart';
import 'package:jelajah_riau/screens/home_screen.dart';
import 'package:jelajah_riau/screens/login_screen.dart';
import 'package:jelajah_riau/widgets/kab_kota_card.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'helpers/fake_favorit_storage.dart';

/// Helper login dummy ke HomeScreen dengan injeksi FakeFavoritStorage.
Future<void> _loginDenganStorage(
  WidgetTester tester,
  FakeFavoritStorage storage,
) async {
  await tester.pumpWidget(JelajahRiauApp(favoritStorage: storage));
  await _submitLoginAdmin(tester);
}

Future<void> _submitLoginAdmin(WidgetTester tester) async {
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

Future<void> _bukaDetailBengkalisDariDaftar(WidgetTester tester) async {
  final listScrollable = find.descendant(
    of: find.descendant(
      of: find.byType(DaftarScreen),
      matching: find.byType(ListView),
    ),
    matching: find.byType(Scrollable),
  );
  final bengkalisItem = find.byKey(const Key('koridor_item_3'));
  await tester.scrollUntilVisible(
    bengkalisItem,
    240,
    scrollable: listScrollable,
    maxScrolls: 20,
  );
  await tester.pumpAndSettle();
  await tester.tap(bengkalisItem);
  await tester.pumpAndSettle();
}

void main() {
  group('Unit Test FavoritProvider P11 (Dart VM — FakeFavoritStorage)', () {
    test(
      'P11-U01: muat() mengisi ID awal, mengatur isLoading, dan ids bersifat read-only',
      () async {
        final loadCompleter = Completer<void>();
        final storage = FakeFavoritStorage(
          initialIds: {3, 10},
          loadCompleter: loadCompleter,
        );
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);

        expect(provider.isLoading, isFalse);
        expect(provider.sudahDimuat, isFalse);

        final muatFuture = provider.muat();
        expect(provider.isLoading, isTrue);

        loadCompleter.complete();
        await muatFuture;

        expect(provider.isLoading, isFalse);
        expect(provider.sudahDimuat, isTrue);
        expect(provider.loadError, isNull);
        expect(provider.isFavorit(3), isTrue);
        expect(provider.isFavorit(10), isTrue);
        expect(provider.isFavorit(1), isFalse);
        expect(() => provider.ids.add(99), throwsUnsupportedError);
      },
    );

    test(
      'P11-U02: toggle() menambah/menghapus setelah DB sukses & mencegah rapid toggle ganda',
      () async {
        final writeCompleter = Completer<void>();
        final storage = FakeFavoritStorage(writeCompleter: writeCompleter);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);
        await provider.muat();

        // Panggil 4x bersamaan untuk ID yang sama (Bengkalis id = 3)
        final f1 = provider.toggle(3);
        final f2 = provider.toggle(3);
        final f3 = provider.toggle(3);
        final f4 = provider.toggle(3);

        // Sebelum operasi DB selesai, state Set<int> belum boleh berubah
        expect(provider.isSedangDiproses(3), isTrue);
        expect(provider.isFavorit(3), isFalse);

        writeCompleter.complete();
        final results = await Future.wait([f1, f2, f3, f4]);

        expect(results, [true, false, false, false]);
        expect(storage.tambahCalls, 1);
        expect(provider.isSedangDiproses(3), isFalse);
        expect(provider.isFavorit(3), isTrue);
        expect(storage.snapshot, {3});

        // Toggle off menghapus ID
        storage.writeCompleter = null;
        final hapusBerhasil = await provider.toggle(3);
        expect(hapusBerhasil, isTrue);
        expect(provider.isFavorit(3), isFalse);
        expect(storage.snapshot, isEmpty);
      },
    );

    test(
      'P11-U03: Kegagalan tambah & hapus ditangani tanpa unhandled exception, state tidak berubah, guard dilepas',
      () async {
        final storage = FakeFavoritStorage(failAdd: true);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);
        await provider.muat();

        // Gagal tambah
        final tambahOk = await provider.toggle(3);
        expect(tambahOk, isFalse);
        expect(provider.isFavorit(3), isFalse);
        expect(provider.isSedangDiproses(3), isFalse);
        expect(provider.toggleError, isNotNull);

        // Setelah storage pulih, tambah kembali bisa dilakukan (guard tidak macet)
        storage.failAdd = false;
        final tambahUlangOk = await provider.toggle(3);
        expect(tambahUlangOk, isTrue);
        expect(provider.isFavorit(3), isTrue);
        expect(provider.toggleError, isNull);

        // Gagal hapus -> ID tetap ada di Set<int> dan guard dilepas
        storage.failRemove = true;
        final hapusOk = await provider.toggle(3);
        expect(hapusOk, isFalse);
        expect(provider.isFavorit(3), isTrue);
        expect(provider.isSedangDiproses(3), isFalse);
        expect(provider.toggleError, isNotNull);

        // Setelah storage pulih, hapus berhasil
        storage.failRemove = false;
        final hapusUlangOk = await provider.toggle(3);
        expect(hapusUlangOk, isTrue);
        expect(provider.isFavorit(3), isFalse);
        expect(provider.toggleError, isNull);
      },
    );

    test(
      'P11-U04: Selama muat() berjalan (isLoading), toggle() ditolak agar tidak bertabrakan',
      () async {
        final loadCompleter = Completer<void>();
        final storage = FakeFavoritStorage(loadCompleter: loadCompleter);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);

        final muatFuture = provider.muat();
        expect(provider.isLoading, isTrue);

        final ditolak = await provider.toggle(3);
        expect(ditolak, isFalse);
        expect(storage.tambahCalls, 0);
        expect(provider.isFavorit(3), isFalse);

        loadCompleter.complete();
        await muatFuture;
        expect(provider.isLoading, isFalse);
      },
    );

    test(
      'P11-U05: Anti-overwrite — mutasi yang selesai saat muat() berjalan tidak tertimpa snapshot lama',
      () async {
        final writeCompleter = Completer<void>();
        final loadCompleter = Completer<void>();
        final storage = FakeFavoritStorage(initialIds: {1});
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);
        await provider.muat();
        expect(provider.ids, {1});

        // Mulai toggle(3) yang tertahan pada writeCompleter
        storage.writeCompleter = writeCompleter;
        final toggleFuture = provider.toggle(3);

        // Mulai muat() ulang yang membaca snapshot lama (belum memuat id 3)
        storage.loadCompleter = loadCompleter;
        final muatFuture = provider.muat();
        expect(provider.isLoading, isTrue);

        // Selesaikan toggle(3) saat muat() masih berjalan
        writeCompleter.complete();
        expect(await toggleFuture, isTrue);
        expect(provider.isFavorit(3), isTrue);

        // Selesaikan muat() -> id 3 tetap bertahan (tidak tertimpa)
        loadCompleter.complete();
        await muatFuture;

        expect(provider.isLoading, isFalse);
        expect(provider.isFavorit(1), isTrue);
        expect(provider.isFavorit(3), isTrue);
      },
    );

    test(
      'P11-U06: Error saat muat() ditangani baik, isLoading kembali false, dan muat() ulang berhasil',
      () async {
        final storage = FakeFavoritStorage(initialIds: {10}, failLoad: true);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);

        await provider.muat();
        expect(provider.isLoading, isFalse);
        expect(provider.sudahDimuat, isTrue);
        expect(provider.loadError, isNotNull);
        expect(provider.ids, isEmpty);

        // Coba lagi setelah storage pulih
        storage.failLoad = false;
        await provider.muat();
        expect(provider.isLoading, isFalse);
        expect(provider.loadError, isNull);
        expect(provider.ids, {10});
      },
    );

    test(
      'P11-U07: dispose() saat muat() atau toggle() masih berjalan tidak melempar error lifecycle',
      () async {
        // 1. dispose() saat muat() berlangsung
        final loadCompleter = Completer<void>();
        final storageMuat = FakeFavoritStorage(loadCompleter: loadCompleter);
        final providerMuat = FavoritProvider(storage: storageMuat);

        final muatFuture = providerMuat.muat();
        providerMuat.dispose();
        loadCompleter.complete();
        await expectLater(muatFuture, completes);

        // 2. dispose() saat toggle() berlangsung
        final writeCompleter = Completer<void>();
        final storageToggle = FakeFavoritStorage();
        final providerToggle = FavoritProvider(storage: storageToggle);
        await providerToggle.muat();

        storageToggle.writeCompleter = writeCompleter;
        final toggleFuture = providerToggle.toggle(3);
        providerToggle.dispose();
        writeCompleter.complete();
        expect(await toggleFuture, isFalse);
      },
    );

    test(
      'P11-U09: toggleError segera dibersihkan saat operasi toggle() atau muat() baru dimulai',
      () async {
        final storage = FakeFavoritStorage(failAdd: true);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);
        await provider.muat();

        expect(await provider.toggle(3), isFalse);
        expect(provider.toggleError, isNotNull);

        // Mulai muat() baru -> toggleError langsung bersih sebelum selesai
        final loadCompleter = Completer<void>();
        storage.loadCompleter = loadCompleter;
        final muatFuture = provider.muat();
        expect(provider.toggleError, isNull);
        loadCompleter.complete();
        await muatFuture;

        // Picu gagal lagi lalu mulai toggle() baru -> toggleError langsung bersih
        expect(await provider.toggle(3), isFalse);
        expect(provider.toggleError, isNotNull);

        final writeCompleter = Completer<void>();
        storage.failAdd = false;
        storage.writeCompleter = writeCompleter;
        final toggleFuture = provider.toggle(3);
        expect(provider.toggleError, isNull);
        writeCompleter.complete();
        expect(await toggleFuture, isTrue);
      },
    );

    test(
      'P11-U08: Simulasi muat ulang FavoritProvider baru pada fake storage mempertahankan ID favorit',
      () async {
        final sharedStorage = FakeFavoritStorage();

        final providerSesi1 = FavoritProvider(storage: sharedStorage);
        await providerSesi1.muat();
        await providerSesi1.toggle(3); // Bengkalis
        providerSesi1.dispose();

        // Simulasi sesi baru membaca storage yang sama (logika Dart VM, bukan SQLite native)
        final providerSesi2 = FavoritProvider(storage: sharedStorage);
        addTearDown(providerSesi2.dispose);
        await providerSesi2.muat();

        expect(providerSesi2.isFavorit(3), isTrue);
        expect(providerSesi2.ids, {3});
      },
    );
  });

  group('Widget Test P11 — Favorit, Fitur Native, Loading/Error UI, & Integrasi P10', () {
    testWidgets(
      'P11-W01 (Kasus 1 & 2): Tap hati di Detail Bengkalis mengubah ikon penuh & tampil di Tab Favorit via KabKotaCard',
      (WidgetTester tester) async {
        final storage = FakeFavoritStorage();
        await _loginDenganStorage(tester, storage);

        // Buka Detail Bengkalis
        await _bukaDetailBengkalisDariDaftar(tester);

        expect(find.byIcon(Icons.favorite_border), findsOneWidget);
        expect(find.byIcon(Icons.favorite), findsNothing);

        // Tap ikon hati
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(find.byIcon(Icons.favorite_border), findsNothing);

        // Kembali lalu buka Tab Favorit
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();

        expect(find.byType(FavoritScreen), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.byType(KabKotaCard),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.text('Bengkalis'),
          ),
          findsOneWidget,
        );
        // Pastikan KabKotaCard tidak menambah ikon hati (fitur opsional tidak dikerjakan)
        expect(
          find.descendant(
            of: find.descendant(
              of: find.byType(FavoritScreen),
              matching: find.byType(KabKotaCard),
            ),
            matching: find.byIcon(Icons.favorite),
          ),
          findsNothing,
        );

        // Ketuk KabKotaCard di Tab Favorit membuka Detail Bengkalis
        await tester.tap(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.byType(KabKotaCard),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DetailScreen), findsOneWidget);
        expect(find.text('Kabupaten Bengkalis'), findsOneWidget);
      },
    );

    testWidgets(
      'P11-W02 (Kasus 4): Tap hati lagi di Detail Bengkalis langsung menghapusnya dari Tab Favorit tanpa restart',
      (WidgetTester tester) async {
        final storage = FakeFavoritStorage(initialIds: {3}); // Bengkalis
        await _loginDenganStorage(tester, storage);

        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.text('Bengkalis'),
          ),
          findsOneWidget,
        );

        // Buka Detail Bengkalis dari Tab Favorit lalu tap hati untuk menghapus
        await tester.tap(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.byType(KabKotaCard),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.favorite), findsOneWidget);

        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.favorite_border), findsOneWidget);

        // Kembali ke Tab Favorit -> langsung kosong
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Belum ada favorit'), findsOneWidget);
      },
    );

    testWidgets(
      'P11-W03 (Kasus 5): Tap hati berkali-kali cepat di Detail Bengkalis tidak membuat duplikasi atau error',
      (WidgetTester tester) async {
        final writeCompleter = Completer<void>();
        final storage = FakeFavoritStorage(writeCompleter: writeCompleter);
        await _loginDenganStorage(tester, storage);

        await _bukaDetailBengkalisDariDaftar(tester);

        final btnFinder = find.byKey(const Key('detail_favorit_btn'));

        // Tap pertama memulai operasi async -> tombol dinonaktifkan selama proses
        await tester.tap(btnFinder);
        await tester.pump();
        expect(tester.widget<IconButton>(btnFinder).onPressed, isNull);

        // Tap berulang saat sedang diproses
        await tester.tap(btnFinder, warnIfMissed: false);
        await tester.tap(btnFinder, warnIfMissed: false);
        await tester.pump();

        writeCompleter.complete();
        await tester.pumpAndSettle();

        expect(storage.tambahCalls, 1);
        expect(storage.snapshot, {3});
        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(tester.widget<IconButton>(btnFinder).onPressed, isNotNull);
      },
    );

    testWidgets(
      'P11-W04 (Kasus 6): Tombol "Baca di Wikipedia" di Detail Siak membangun URI tepat & menampilkan SnackBar jika gagal',
      (WidgetTester tester) async {
        final siak = daftarKabKota.firstWhere((item) => item.nama == 'Siak');
        final launchedUris = <Uri>[];
        final launchedModes = <LaunchMode>[];
        var shouldSucceed = true;

        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(
                kabKota: siak,
                urlLauncher: (uri, mode) async {
                  launchedUris.add(uri);
                  launchedModes.add(mode);
                  return shouldSucceed;
                },
              ),
            ),
          ),
        );
        addTearDown(provider.dispose);

        await tester.ensureVisible(
          find.byKey(const Key('detail_wikipedia_btn')),
        );
        await tester.tap(find.byKey(const Key('detail_wikipedia_btn')));
        await tester.pumpAndSettle();

        expect(launchedUris.length, 1);
        expect(
          launchedUris.first.toString(),
          'https://id.wikipedia.org/wiki/Kabupaten_Siak',
        );
        expect(launchedModes.first, LaunchMode.externalApplication);

        // Uji ketika gagal membuka browser -> SnackBar muncul
        shouldSucceed = false;
        await tester.tap(find.byKey(const Key('detail_wikipedia_btn')));
        await tester.pumpAndSettle();
        expect(
          find.text('Tidak bisa membuka halaman Wikipedia'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'P11-W05 (Kasus 7): Tombol "Telepon" membuka URI tel:081234567890 & menampilkan SnackBar jika gagal',
      (WidgetTester tester) async {
        final siak = daftarKabKota.firstWhere((item) => item.nama == 'Siak');
        final launchedUris = <Uri>[];
        final launchedModes = <LaunchMode>[];
        var shouldThrow = false;

        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(
                kabKota: siak,
                urlLauncher: (uri, mode) async {
                  launchedUris.add(uri);
                  launchedModes.add(mode);
                  if (shouldThrow) {
                    throw Exception('Simulasi dialer tidak tersedia');
                  }
                  return true;
                },
              ),
            ),
          ),
        );
        addTearDown(provider.dispose);

        await tester.ensureVisible(find.byKey(const Key('detail_telepon_btn')));
        await tester.tap(find.byKey(const Key('detail_telepon_btn')));
        await tester.pumpAndSettle();

        expect(nomorContoh, '081234567890');
        expect(launchedUris.length, 1);
        expect(launchedUris.first.toString(), 'tel:081234567890');
        expect(launchedModes.first, LaunchMode.externalApplication);

        // Uji ketika peluncur melempar exception -> tertangani dengan SnackBar
        shouldThrow = true;
        await tester.tap(find.byKey(const Key('detail_telepon_btn')));
        await tester.pumpAndSettle();
        expect(
          find.text('Tidak bisa membuka aplikasi telepon'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'P11-W06 (Kasus 8): Logout lalu login ulang tetap mempertahankan daftar favorit',
      (WidgetTester tester) async {
        final storage = FakeFavoritStorage();
        await _loginDenganStorage(tester, storage);

        // Tambah Bengkalis ke favorit
        await _bukaDetailBengkalisDariDaftar(tester);
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Logout dari Tab Profil (konfirmasi AlertDialog)
        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profil_keluar_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('logout_konfirmasi_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);

        // Login lagi dan periksa Tab Favorit
        await _submitLoginAdmin(tester);
        expect(find.byType(HomeScreen), findsOneWidget);

        await tester.tap(find.text('Favorit'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(FavoritScreen),
            matching: find.text('Bengkalis'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'P11-W07: Kegagalan SQLite saat toggle di DetailScreen menampilkan SnackBar dan tidak mengubah ikon',
      (WidgetTester tester) async {
        final storage = FakeFavoritStorage(failAdd: true);
        await _loginDenganStorage(tester, storage);

        await _bukaDetailBengkalisDariDaftar(tester);

        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.favorite_border), findsOneWidget);
        expect(find.byIcon(Icons.favorite), findsNothing);
        expect(
          find.text('Gagal menyimpan favorit. Coba lagi.'),
          findsOneWidget,
        );
        // Pastikan toggleError sudah dikonsumsi agar tidak menjadi error usang
        final detailContext = tester.element(find.byType(DetailScreen));
        expect(detailContext.read<FavoritProvider>().toggleError, isNull);

        // Setelah storage pulih, tap lagi berhasil menyimpan favorit
        storage.failAdd = false;
        await tester.tap(find.byKey(const Key('detail_favorit_btn')));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.favorite), findsOneWidget);
      },
    );

    testWidgets(
      'P11-W08: Status loading awal menampilkan CircularProgressIndicator di FavoritScreen dan menonaktifkan tombol hati di DetailScreen',
      (WidgetTester tester) async {
        final loadCompleter = Completer<void>();
        final storage = FakeFavoritStorage(
          initialIds: {3},
          loadCompleter: loadCompleter,
        );
        final provider = FavoritProvider(storage: storage)..muat();
        addTearDown(provider.dispose);

        final bengkalis = daftarKabKota.firstWhere(
          (item) => item.nama == 'Bengkalis',
        );

        // 1. Cek tampilan loading pada FavoritScreen
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: const FavoritScreen(),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Memuat daftar favorit...'), findsOneWidget);

        // 2. Cek tombol hati nonaktif pada DetailScreen saat isLoading == true
        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(kabKota: bengkalis),
            ),
          ),
        );

        final favBtn = tester.widget<IconButton>(
          find.byKey(const Key('detail_favorit_btn')),
        );
        expect(favBtn.onPressed, isNull);
        expect(
          find.descendant(
            of: find.byKey(const Key('detail_favorit_btn')),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );

        // 3. Selesaikan pemuatan -> tombol aktif dan ikon hati penuh (id 3)
        loadCompleter.complete();
        await tester.pumpAndSettle();

        final favBtnAfter = tester.widget<IconButton>(
          find.byKey(const Key('detail_favorit_btn')),
        );
        expect(favBtnAfter.onPressed, isNotNull);
        expect(find.byIcon(Icons.favorite), findsOneWidget);
      },
    );

    testWidgets(
      'P11-W09: Error pemuatan awal menampilkan pesan error + tombol Coba lagi di FavoritScreen',
      (WidgetTester tester) async {
        final storage = FakeFavoritStorage(initialIds: {3}, failLoad: true);
        final provider = FavoritProvider(storage: storage);
        addTearDown(provider.dispose);
        await provider.muat();

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: const FavoritScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Gagal memuat favorit'), findsOneWidget);
        expect(find.byKey(const Key('favorit_coba_lagi_btn')), findsOneWidget);

        // Pulihkan storage lalu tekan Coba lagi
        storage.failLoad = false;
        await tester.tap(find.byKey(const Key('favorit_coba_lagi_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(KabKotaCard), findsOneWidget);
        expect(find.text('Bengkalis'), findsOneWidget);
      },
    );
  });
}
