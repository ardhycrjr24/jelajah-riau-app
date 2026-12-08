// test/p12_cuaca_test.dart
// Pengujian unit & widget otomatis P12 di Dart VM menggunakan MockClient bawaan package http.
// Catatan: Pengujian mock di Dart VM BUKAN bukti bahwa OpenWeather API live
// maupun perangkat Android nyata telah diverifikasi.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/models/cuaca.dart';
import 'package:jelajah_riau/providers/favorit_provider.dart';
import 'package:jelajah_riau/screens/detail_screen.dart';
import 'package:jelajah_riau/services/cuaca_service.dart';
import 'package:jelajah_riau/widgets/cuaca_card.dart';
import 'package:provider/provider.dart';

import 'helpers/fake_favorit_storage.dart';

/// Wrapper [MockClient] untuk memverifikasi bahwa [CuacaService] tidak pernah
/// menutup client yang diinjeksi dari luar.
class _TrackingMockClient extends http.BaseClient {
  final MockClient _inner;
  bool closed = false;

  _TrackingMockClient(MockClientHandler handler) : _inner = MockClient(handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (closed) {
      throw StateError('Client eksternal tidak boleh ditutup oleh CuacaService');
    }
    return _inner.send(request);
  }

  @override
  void close() {
    closed = true;
    _inner.close();
  }
}

String _sampleWeatherJson({
  num temp = 29.4,
  int humidity = 78,
  num speed = 2.1,
  String description = 'awan tersebar',
  String icon = '03d',
}) {
  return jsonEncode({
    'weather': [
      {'description': description, 'icon': icon},
    ],
    'main': {'temp': temp, 'humidity': humidity},
    'wind': {'speed': speed},
    'name': 'Riau',
  });
}

void main() {
  const dummyKey = 'DUMMY_KEY_TIDAK_RAHASIA_TEST_ONLY';

  group('Unit Test Model Cuaca P12 (lib/models/cuaca.dart)', () {
    test(
      'P12-U01: Cuaca.fromJson memetakan nilai double maupun int dan membangun iconUrl',
      () {
        final cuacaDouble = Cuaca.fromJson(
          jsonDecode(_sampleWeatherJson()) as Map<String, dynamic>,
        );
        expect(cuacaDouble.suhu, 29.4);
        expect(cuacaDouble.deskripsi, 'awan tersebar');
        expect(cuacaDouble.ikon, '03d');
        expect(cuacaDouble.kelembapan, 78);
        expect(cuacaDouble.kecepatanAngin, 2.1);
        expect(
          cuacaDouble.iconUrl,
          'https://openweathermap.org/img/wn/03d@2x.png',
        );

        // Pastikan angka bulat (int) pada temp & wind.speed tetap aman
        final cuacaInt = Cuaca.fromJson(
          jsonDecode(
            _sampleWeatherJson(temp: 30, speed: 3, description: 'cerah'),
          ) as Map<String, dynamic>,
        );
        expect(cuacaInt.suhu, 30.0);
        expect(cuacaInt.kecepatanAngin, 3.0);
        expect(cuacaInt.deskripsi, 'cerah');
      },
    );

    test(
      'P12-U02: Cuaca.fromJson melempar FormatException jika struktur JSON cacat',
      () {
        expect(() => Cuaca.fromJson(<String, dynamic>{}), throwsFormatException);
        expect(
          () => Cuaca.fromJson({
            'weather': <dynamic>[],
            'main': {'temp': 29, 'humidity': 70},
            'wind': {'speed': 2},
          }),
          throwsFormatException,
        );
        expect(
          () => Cuaca.fromJson({
            'weather': [
              {'description': 'cerah', 'icon': '01d'},
            ],
            'main': {'temp': 'bukan_angka', 'humidity': 70},
            'wind': {'speed': 2},
          }),
          throwsFormatException,
        );
      },
    );
  });

  group('Unit Test CuacaService P12 (Dart VM — MockClient)', () {
    test(
      'P12-U03: HTTP 200 untuk Pekanbaru & Kepulauan Meranti memakai parameter tepat dan tidak menutup client injeksi',
      () async {
        final capturedUris = <Uri>[];
        final client = _TrackingMockClient((request) async {
          capturedUris.add(request.url);
          return http.Response(
            _sampleWeatherJson(temp: 31.2, humidity: 72, speed: 2.5),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);
        final pekanbaru = daftarKabKota.firstWhere(
          (item) => item.nama == 'Pekanbaru',
        );
        final meranti = daftarKabKota.firstWhere(
          (item) => item.nama == 'Kepulauan Meranti',
        );

        final cuacaPku = await service.ambilCuaca(pekanbaru.lat, pekanbaru.lon);
        final cuacaMeranti = await service.ambilCuaca(meranti.lat, meranti.lon);

        expect(client.closed, isFalse);
        expect(cuacaPku.suhu, 31.2);
        expect(cuacaMeranti.kelembapan, 72);
        expect(capturedUris.length, 2);

        expect(capturedUris[0].host, 'api.openweathermap.org');
        expect(capturedUris[0].path, '/data/2.5/weather');
        expect(capturedUris[0].queryParameters['lat'], '0.5071');
        expect(capturedUris[0].queryParameters['lon'], '101.4478');
        expect(capturedUris[0].queryParameters['units'], 'metric');
        expect(capturedUris[0].queryParameters['lang'], 'id');
        expect(capturedUris[0].queryParameters['appid'], dummyKey);

        expect(capturedUris[1].queryParameters['lat'], '1.01');
        expect(capturedUris[1].queryParameters['lon'], '102.71');
      },
    );

    test(
      'P12-U04: API key kosong melempar "API key belum diatur" tanpa request jaringan',
      () async {
        var requestCount = 0;
        final client = _TrackingMockClient((request) async {
          requestCount++;
          return http.Response(_sampleWeatherJson(), 200);
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: '   ');

        await expectLater(
          service.ambilCuaca(0.5071, 101.4478),
          throwsA(
            predicate<Object>(
              (e) => e.toString().contains('API key belum diatur'),
            ),
          ),
        );
        expect(requestCount, 0);
        expect(client.closed, isFalse);
      },
    );

    test(
      'P12-U05: HTTP 401 melempar "API key salah atau belum aktif" tanpa membocorkan key/URL',
      () async {
        final client = _TrackingMockClient((request) async {
          return http.Response('{"cod":401,"message":"Invalid API key"}', 401);
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);

        try {
          await service.ambilCuaca(0.5071, 101.4478);
          fail('Seharusnya melempar Exception untuk HTTP 401');
        } catch (e) {
          final pesan = e.toString();
          expect(pesan, contains('API key salah atau belum aktif'));
          expect(pesan, isNot(contains(dummyKey)));
          expect(pesan, isNot(contains('openweathermap.org')));
        }
        expect(client.closed, isFalse);
      },
    );

    test(
      'P12-U06: HTTP 500 melempar pesan error jelas tanpa membocorkan key/URL',
      () async {
        final client = _TrackingMockClient((request) async {
          return http.Response('Internal Server Error', 500);
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);

        try {
          await service.ambilCuaca(0.5071, 101.4478);
          fail('Seharusnya melempar Exception untuk HTTP 500');
        } catch (e) {
          final pesan = e.toString();
          expect(pesan, contains('500'));
          expect(pesan, isNot(contains(dummyKey)));
          expect(pesan, isNot(contains('openweathermap.org')));
        }
        expect(client.closed, isFalse);
      },
    );

    test(
      'P12-U07: Timeout default 10 detik dan TimeoutException ditangani dengan pesan jelas',
      () async {
        expect(CuacaService.defaultTimeout, const Duration(seconds: 10));

        final client = _TrackingMockClient((request) async {
          await Future<void>.delayed(const Duration(milliseconds: 120));
          return http.Response(_sampleWeatherJson(), 200);
        });
        addTearDown(client.close);

        final service = CuacaService(
          client: client,
          apiKey: dummyKey,
          timeout: const Duration(milliseconds: 20),
        );

        try {
          await service.ambilCuaca(0.5071, 101.4478);
          fail('Seharusnya melempar Exception saat timeout');
        } catch (e) {
          final pesan = e.toString();
          expect(pesan, contains('melebihi batas waktu'));
          expect(pesan, isNot(contains(dummyKey)));
          expect(pesan, isNot(contains('openweathermap.org')));
        }
        expect(client.closed, isFalse);
      },
    );

    test(
      'P12-U08: SocketException & ClientException (dengan URI ber-key) tidak membocorkan key/URL dan tidak menutup client',
      () async {
        final socketClient = _TrackingMockClient((request) async {
          throw const SocketException('Failed host lookup');
        });
        addTearDown(socketClient.close);

        final serviceSocket = CuacaService(
          client: socketClient,
          apiKey: dummyKey,
        );
        try {
          await serviceSocket.ambilCuaca(0.5071, 101.4478);
          fail('Seharusnya melempar Exception saat SocketException');
        } catch (e) {
          final pesan = e.toString();
          expect(pesan, contains('Periksa koneksi internet'));
          expect(pesan, isNot(contains(dummyKey)));
          expect(pesan, isNot(contains('openweathermap.org')));
        }
        expect(socketClient.closed, isFalse);

        final httpErrClient = _TrackingMockClient((request) async {
          throw http.ClientException('Connection closed', request.url);
        });
        addTearDown(httpErrClient.close);

        final serviceHttpErr = CuacaService(
          client: httpErrClient,
          apiKey: dummyKey,
        );
        try {
          await serviceHttpErr.ambilCuaca(0.5071, 101.4478);
          fail('Seharusnya melempar Exception saat ClientException');
        } catch (e) {
          final pesan = e.toString();
          expect(pesan, contains('Periksa koneksi internet'));
          expect(pesan, isNot(contains(dummyKey)));
          expect(pesan, isNot(contains('openweathermap.org')));
        }
        expect(httpErrClient.closed, isFalse);
      },
    );
  });

  group('Widget Test CuacaCard & DetailScreen P12 (Dart VM — MockClient)', () {
    testWidgets(
      'P12-W01 (Kasus 1): Detail Pekanbaru menampilkan loading lalu cuaca sukses tepat di bawah Card info',
      (WidgetTester tester) async {
        final completer = Completer<http.Response>();
        final client = _TrackingMockClient((request) => completer.future);
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final pekanbaru = daftarKabKota.firstWhere(
          (item) => item.nama == 'Pekanbaru',
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(kabKota: pekanbaru, cuacaService: service),
            ),
          ),
        );

        // 1. Kondisi loading
        expect(find.byKey(const Key('cuaca_card_loading')), findsOneWidget);
        expect(find.text('Memuat data cuaca terkini...'), findsOneWidget);

        // 2. Posisi CuacaCard berada tepat di bawah Card info dan di atas Tentang Wilayah
        final infoTop = tester.getTopLeft(find.text('Koordinat')).dy;
        final cuacaTop = tester
            .getTopLeft(find.byKey(const Key('cuaca_card_loading')))
            .dy;
        final deskripsiTop = tester.getTopLeft(find.text('Tentang Wilayah')).dy;
        expect(cuacaTop, greaterThan(infoTop));
        expect(deskripsiTop, greaterThan(cuacaTop));

        // 3. Selesaikan respons -> tampil cuaca sukses
        completer.complete(
          http.Response(
            _sampleWeatherJson(
              temp: 29.4,
              humidity: 78,
              speed: 2.1,
              description: 'awan tersebar',
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('cuaca_card_success')), findsOneWidget);
        expect(find.text('29°C'), findsOneWidget);
        expect(find.text('Awan tersebar'), findsOneWidget);
        expect(find.text('Kelembapan 78%'), findsOneWidget);
        expect(find.text('Angin 2.1 m/s'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        // Di Dart VM test tanpa jaringan gambar, errorBuilder menampilkan ikon fallback tanpa crash
        expect(find.byIcon(Icons.cloud_outlined), findsOneWidget);
      },
    );

    testWidgets(
      'P12-W02 (Kasus 2): Detail Kepulauan Meranti memuat cuaca memakai koordinat (1.01, 102.71)',
      (WidgetTester tester) async {
        Uri? requestedUri;
        final client = _TrackingMockClient((request) async {
          requestedUri = request.url;
          return http.Response(
            _sampleWeatherJson(
              temp: 28.0,
              humidity: 84,
              speed: 3.4,
              description: 'hujan ringan',
              icon: '10d',
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final meranti = daftarKabKota.firstWhere(
          (item) => item.nama == 'Kepulauan Meranti',
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(kabKota: meranti, cuacaService: service),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(requestedUri?.queryParameters['lat'], '1.01');
        expect(requestedUri?.queryParameters['lon'], '102.71');
        expect(find.text('28°C'), findsOneWidget);
        expect(find.text('Hujan ringan'), findsOneWidget);
        expect(find.text('Kelembapan 84%'), findsOneWidget);
        expect(find.text('Angin 3.4 m/s'), findsOneWidget);
      },
    );

    testWidgets(
      'P12-W03 (Kasus 3 & 4): Mode offline tampil error + Coba lagi, lalu berhasil saat pulih dan tombol ditekan',
      (WidgetTester tester) async {
        var offline = true;
        var requestCount = 0;
        final client = _TrackingMockClient((request) async {
          requestCount++;
          if (offline) {
            throw const SocketException('Network is unreachable');
          }
          return http.Response(
            _sampleWeatherJson(
              temp: 30.1,
              humidity: 75,
              speed: 1.8,
              description: 'cerah berawan',
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final pekanbaru = daftarKabKota.firstWhere(
          (item) => item.nama == 'Pekanbaru',
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(kabKota: pekanbaru, cuacaService: service),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(requestCount, 1);
        expect(find.byKey(const Key('cuaca_card_error')), findsOneWidget);
        expect(find.text('Gagal memuat cuaca'), findsOneWidget);
        expect(find.byKey(const Key('cuaca_coba_lagi_btn')), findsOneWidget);

        // Pulihkan jaringan lalu tap Coba lagi
        offline = false;
        await tester.tap(find.byKey(const Key('cuaca_coba_lagi_btn')));
        await tester.pumpAndSettle();

        expect(requestCount, 2);
        expect(client.closed, isFalse);
        expect(find.byKey(const Key('cuaca_card_success')), findsOneWidget);
        expect(find.text('30°C'), findsOneWidget);
        expect(find.text('Cerah berawan'), findsOneWidget);
      },
    );

    testWidgets(
      'P12-W04 (Kasus 5): Tanpa API key menampilkan pesan "API key belum diatur" dan tidak crash',
      (WidgetTester tester) async {
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final pekanbaru = daftarKabKota.firstWhere(
          (item) => item.nama == 'Pekanbaru',
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(
                kabKota: pekanbaru,
                cuacaService: const CuacaService(apiKey: ''),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('cuaca_card_error')), findsOneWidget);
        expect(find.text('API key belum diatur'), findsOneWidget);
        expect(find.byKey(const Key('cuaca_coba_lagi_btn')), findsOneWidget);
      },
    );

    testWidgets(
      'P12-W05 (Kasus 6): Mengetuk ikon hati favorit 3 kali tidak memicu request HTTP cuaca ulang',
      (WidgetTester tester) async {
        var requestCount = 0;
        final client = _TrackingMockClient((request) async {
          requestCount++;
          return http.Response(
            _sampleWeatherJson(temp: 29.0, humidity: 78, speed: 2.1),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);
        final provider = FavoritProvider(storage: FakeFavoritStorage());
        await provider.muat();
        addTearDown(provider.dispose);

        final bengkalis = daftarKabKota.firstWhere(
          (item) => item.nama == 'Bengkalis',
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<FavoritProvider>.value(
            value: provider,
            child: MaterialApp(
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              ),
              home: DetailScreen(kabKota: bengkalis, cuacaService: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(requestCount, 1);

        // Tap ikon hati 3 kali (tambah -> hapus -> tambah)
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.byKey(const Key('detail_favorit_btn')));
          await tester.pumpAndSettle();
        }

        expect(provider.isFavorit(bengkalis.id), isTrue);
        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(requestCount, 1);
      },
    );

    testWidgets(
      'P12-W06: CuacaCard memuat ulang hanya ketika koordinat lat/lon berubah',
      (WidgetTester tester) async {
        var requestCount = 0;
        final client = _TrackingMockClient((request) async {
          requestCount++;
          return http.Response(_sampleWeatherJson(), 200);
        });
        addTearDown(client.close);

        final service = CuacaService(client: client, apiKey: dummyKey);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CuacaCard(
                lat: 0.5071,
                lon: 101.4478,
                cuacaService: service,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(requestCount, 1);

        // Rebuild dengan koordinat sama -> tidak memanggil API lagi
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CuacaCard(
                lat: 0.5071,
                lon: 101.4478,
                cuacaService: service,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(requestCount, 1);

        // Ganti koordinat ke Kepulauan Meranti -> memicu request baru
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CuacaCard(
                lat: 1.01,
                lon: 102.71,
                cuacaService: service,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(requestCount, 2);
      },
    );
  });
}
