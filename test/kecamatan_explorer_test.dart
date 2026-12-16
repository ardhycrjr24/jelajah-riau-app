// test/kecamatan_explorer_test.dart
// Pengujian dataset, validasi spasial, klasterisasi, sinkronisasi dua arah daftar <-> peta,
// pencarian, filter kabupaten/kota, serta responsivitas 5 viewport untuk Kecamatan Explorer.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jelajah_riau/data/kab_kota_data.dart';
import 'package:jelajah_riau/data/kecamatan_data.dart';
import 'package:jelajah_riau/models/kecamatan.dart';
import 'package:jelajah_riau/screens/kecamatan_explorer_screen.dart';
import 'package:jelajah_riau/theme/app_theme.dart';
import 'package:jelajah_riau/utils/kecamatan_clustering.dart';

/// TileProvider offline 1x1 PNG transparan agar pengujian widget FlutterMap
/// berjalan deterministik tanpa request jaringan eksternal.
class _FakeOfflineTileProvider extends TileProvider {
  static final Uint8List _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

void main() {
  group('Kecamatan Explorer — Audit & Validasi Dataset Resmi (172 Kecamatan)', () {
    test(
      '1. Seluruh 12 kabupaten/kota memiliki relasi kecamatan yang benar dan lengkap (172 total)',
      () {
        expect(daftarKecamatanRiau.length, 172);
        final counts = hitungKecamatanPerKabKota();
        expect(counts.length, 12);

        const expectedCounts = <int, int>{
          1: 15, // Kota Pekanbaru
          2: 7, // Kota Dumai
          3: 11, // Kabupaten Bengkalis
          4: 14, // Kabupaten Siak
          5: 21, // Kabupaten Kampar
          6: 12, // Kabupaten Pelalawan
          7: 18, // Kabupaten Rokan Hilir
          8: 16, // Kabupaten Rokan Hulu
          9: 15, // Kabupaten Kuantan Singingi
          10: 14, // Kabupaten Indragiri Hulu
          11: 20, // Kabupaten Indragiri Hilir
          12: 9, // Kabupaten Kepulauan Meranti
        };

        for (final kab in daftarKabKota) {
          expect(
            counts[kab.id],
            expectedCounts[kab.id],
            reason: 'Jumlah kecamatan tidak sesuai untuk ${kab.namaLengkap}',
          );
          final subset = kecamatanUntukKabKota(kab.id);
          expect(subset.length, expectedCounts[kab.id]);
          for (final kec in subset) {
            expect(kec.kabKotaId, kab.id);
            expect(kec.namaKabKota, kab.namaLengkap);
            expect(kec.kodeKabKota, kodeKemendagriKabKota[kab.id]);
            expect(kec.kodeWilayah.startsWith('${kec.kodeKabKota}.'), isTrue);
          }
        }
      },
    );

    test('2. Kode wilayah (Kemendagri KDCPUM) dan ID unik tidak duplikat', () {
      final kodeSet = <String>{};
      final idSet = <String>{};
      final kodeRegex = RegExp(r'^14\.\d{2}\.\d{2}$');

      for (final kec in daftarKecamatanRiau) {
        expect(kodeRegex.hasMatch(kec.kodeWilayah), isTrue);
        expect(
          kodeSet.add(kec.kodeWilayah),
          isTrue,
          reason: 'Duplikat kodeWilayah: ${kec.kodeWilayah}',
        );
        expect(
          idSet.add(kec.id),
          isTrue,
          reason: 'Duplikat id: ${kec.id}',
        );
      }
      expect(kodeSet.length, 172);
      expect(idSet.length, 172);
    });

    test('3. Data kecamatan tidak duplikat dan provenance wajib lengkap', () {
      final pairSet = <String>{};
      for (final kec in daftarKecamatanRiau) {
        expect(kec.nama.trim(), isNotEmpty);
        expect(kec.sumberData.trim(), isNotEmpty);
        expect(kec.keteranganAkurasi.trim(), isNotEmpty);
        expect(kec.tanggalPengambilan, '2026-12-14');
        final key = '${kec.kabKotaId}:${kec.nama.toLowerCase()}';
        expect(
          pairSet.add(key),
          isTrue,
          reason: 'Duplikat kecamatan dalam satu kab/kota: $key',
        );
      }
      expect(pairSet.length, 172);
    });

    test(
      '4. Koordinat valid dalam cakupan Riau, status 163 Kantor Camat + 9 Poligon BIG, dan koordinat belum terverifikasi tidak dibuat marker',
      () {
        var kantorCamat = 0;
        var poligonBig = 0;
        for (final kec in daftarKecamatanRiau) {
          expect(kec.memilikiKoordinatValid, isTrue);
          expect(kec.lat, inInclusiveRange(-1.1, 2.5));
          expect(kec.lon, inInclusiveRange(100.0, 103.8));
          if (kec.statusVerifikasi ==
              StatusVerifikasiKoordinat.terverifikasiKantorCamat) {
            kantorCamat++;
          } else if (kec.statusVerifikasi ==
              StatusVerifikasiKoordinat.titikWilayahPoligonBig) {
            poligonBig++;
            expect(
              kec.keteranganAkurasi.toLowerCase(),
              contains('bukan koordinat gedung kantor camat'),
            );
          }
        }
        expect(kantorCamat, 163);
        expect(poligonBig, 9);

        // Uji defensif: kecamatan berstatus belumTerverifikasi / lat-lon null tidak boleh jadi marker
        const unverified = Kecamatan(
          id: 'kec-unverified',
          kodeWilayah: '14.99.99',
          nama: 'Contoh Belum Terverifikasi',
          kabKotaId: 1,
          kodeKabKota: '14.71',
          namaKabKota: 'Kota Pekanbaru',
          lat: null,
          lon: null,
          sumberData: 'Belum tersedia',
          statusVerifikasi: StatusVerifikasiKoordinat.belumTerverifikasi,
          keteranganAkurasi: 'Koordinat belum dapat diverifikasi.',
          tanggalPengambilan: '2026-12-14',
        );
        expect(unverified.memilikiKoordinatValid, isFalse);

        final clusters = KecamatanClustering.buildClusters(
          items: [daftarKecamatanRiau.first, unverified],
          zoom: 12.0,
        );
        expect(clusters.length, 1);
        expect(clusters.first.primary.id, daftarKecamatanRiau.first.id);

        // Uji klasterisasi pada zoom provinsi (172 marker dikelompokkan & marker terpilih tetap tunggal)
        final selectedId = daftarKecamatanRiau.first.id;
        final provinceClusters = KecamatanClustering.buildClusters(
          items: daftarKecamatanRiau,
          zoom: 7.4,
          selectedKecamatanId: selectedId,
        );
        expect(provinceClusters.length, lessThan(daftarKecamatanRiau.length));
        expect(
          provinceClusters.any((c) => !c.isCluster && c.primary.id == selectedId),
          isTrue,
        );
      },
    );
  });

  group('Kecamatan Explorer — Interaksi UI, Sinkronisasi 2 Arah & Responsivitas', () {
    testWidgets(
      '5 & 6. Pencarian kecamatan & filter kabupaten/kota memperbarui daftar dan marker secara konsisten',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('kec_desktop_layout')), findsOneWidget);
        expect(find.text('172 Tampil'), findsOneWidget);

        // Filter Kabupaten Bengkalis (id=3, 11 kecamatan) via chip horizontal
        await tester.ensureVisible(find.byKey(const Key('kec_kab_filter_3')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('kec_kab_filter_3')));
        await tester.pumpAndSettle();
        expect(find.text('11 Tampil'), findsOneWidget);
        expect(find.byKey(const Key('kec_list_item_kec-14-03-01')), findsOneWidget);
        expect(find.byKey(const Key('kec_marker_kec-14-03-01')), findsOneWidget);
        expect(find.byKey(const Key('kec_list_item_kec-14-71-01')), findsNothing);

        // Pencarian kecamatan "Rupat Utara" di dalam Bengkalis
        await tester.enterText(
          find.byKey(const Key('kec_search_field')),
          'Rupat Utara',
        );
        await tester.pumpAndSettle();
        expect(find.text('1 Tampil'), findsOneWidget);
        expect(find.byKey(const Key('kec_list_item_kec-14-03-11')), findsOneWidget);
        expect(find.byKey(const Key('kec_marker_kec-14-03-11')), findsOneWidget);

        // Reset kembali ke seluruh 172 kecamatan
        await tester.tap(find.byKey(const Key('kec_reset_filter_btn')));
        await tester.pumpAndSettle();
        expect(find.text('172 Tampil'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '7, 8, & 9. Sinkronisasi dua arah: pilih dari daftar -> aktifkan marker & info card; pilih marker -> aktifkan item daftar',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        // Mulai dengan Kota Dumai (id=2, 7 kecamatan — seluruh marker tampil individual)
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              initialKabKotaId: 2,
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('7 Tampil'), findsOneWidget);
        expect(find.byKey(const Key('kec_selected_info_card')), findsNothing);

        // A. Pilih Kecamatan Dumai Barat (14.72.01) dari daftar -> info card & marker aktif
        await tester.tap(find.byKey(const Key('kec_list_item_kec-14-72-01')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kec_selected_info_card')), findsOneWidget);
        expect(find.text('Kecamatan Dumai Barat'), findsOneWidget);
        expect(find.text('14.72.01'), findsOneWidget);

        // B. Sesuaikan kamera ke seluruh 7 marker Dumai, lalu pilih marker Bukit Kapur (14.72.03) langsung di peta
        await tester.tap(find.byKey(const Key('kec_map_fit_all')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('kec_marker_kec-14-72-03')));
        await tester.pumpAndSettle();
        expect(find.text('Kecamatan Bukit Kapur'), findsOneWidget);
        expect(find.text('14.72.03'), findsOneWidget);

        // C. Filter keluar kecamatan yang sedang terpilih -> info card otomatis dibersihkan tanpa konflik
        await tester.enterText(
          find.byKey(const Key('kec_search_field')),
          'Medang Kampai',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kec_selected_info_card')), findsNothing);
        expect(find.text('1 Tampil'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '10. Responsivitas 5 viewport (Mobile 390, Tablet 768, Laptop 1366, Desktop 1440, Large 1920) bebas overflow',
      (tester) async {
        // Desktop 1366, 1440, 1920 -> layout 2 kolom desktop
        for (final size in const [
          Size(1366, 768),
          Size(1440, 900),
          Size(1920, 1080),
        ]) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: KecamatanExplorerScreen(
                key: ValueKey('kec_desktop_${size.width.toInt()}'),
                initialKabKotaId: 3,
                tileProvider: _FakeOfflineTileProvider(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('kec_desktop_layout')), findsOneWidget);
          expect(find.byKey(const Key('kecamatan_list_panel')), findsOneWidget);
          expect(find.byKey(const Key('kecamatan_map_panel')), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        // Tablet 768x1024 -> layout 2 kolom proporsional tablet
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              key: const ValueKey('kec_tablet_768'),
              initialKabKotaId: 3,
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kec_tablet_layout')), findsOneWidget);
        expect(find.byKey(const Key('kecamatan_list_panel')), findsOneWidget);
        expect(find.byKey(const Key('kecamatan_map_panel')), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Mobile 390x844 -> layout mobile dengan switcher Daftar | Peta (tanpa 2 kolom desktop)
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              key: const ValueKey('kec_mobile_390'),
              initialKabKotaId: 3,
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kec_mobile_layout')), findsOneWidget);
        expect(find.byKey(const Key('kecamatan_list_panel')), findsOneWidget);
        expect(find.byKey(const Key('kecamatan_map_panel')), findsNothing);

        // Tap kecamatan dari Daftar Mobile -> otomatis beralih ke Peta dengan kartu info aktif
        await tester.tap(find.byKey(const Key('kec_list_item_kec-14-03-01')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kecamatan_map_panel')), findsOneWidget);
        expect(find.byKey(const Key('kec_selected_info_card')), findsOneWidget);
        expect(find.text('Kecamatan Bengkalis'), findsOneWidget);

        // Kembali ke tab Daftar via switcher Mobile
        await tester.tap(find.byKey(const Key('kec_mobile_tab_list')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kecamatan_list_panel')), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.reset();
      },
    );

    testWidgets(
      '11. Sinkronisasi jarak jauh Peta -> Daftar: klik klaster & marker urutan bawah (Kepulauan Meranti) otomatis menggulir ListView malas',
      (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: KecamatanExplorerScreen(
              tileProvider: _FakeOfflineTileProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Pada posisi gulir awal (atas daftar 172 kecamatan), item Kepulauan Meranti belum ter-mount
        const targetId = 'kec-14-10-01'; // Tebing Tinggi, Kepulauan Meranti
        expect(find.byKey(const Key('kec_list_item_$targetId')), findsNothing);

        // Perbesar klaster yang memuat Tebing Tinggi berdasarkan zoom aktual kamera hingga marker individual muncul
        for (var step = 0; step < 3; step++) {
          if (find.byKey(const Key('kec_marker_$targetId')).evaluate().isNotEmpty) {
            break;
          }
          final mapWidget = tester.widget<FlutterMap>(find.byType(FlutterMap));
          final activeZoom = mapWidget.mapController?.camera.zoom ?? 7.4;
          final clusters = KecamatanClustering.buildClusters(
            items: daftarKecamatanRiau,
            zoom: activeZoom,
          );
          final targetCluster = clusters.firstWhere(
            (c) => c.items.any((k) => k.id == targetId),
          );
          if (targetCluster.isCluster) {
            final clusterFinder = find.byKey(
              Key('kec_cluster_${targetCluster.clusterId}'),
            );
            if (clusterFinder.evaluate().isNotEmpty) {
              await tester.tap(clusterFinder);
              await tester.pumpAndSettle();
            } else {
              await tester.tap(find.byKey(const Key('kec_map_zoom_in')));
              await tester.pumpAndSettle();
            }
          }
        }

        expect(find.byKey(const Key('kec_marker_$targetId')), findsOneWidget);

        // Klik marker Tebing Tinggi di peta -> ListView sidebar wajib menggulir ke bawah & me-mount item
        await tester.tap(find.byKey(const Key('kec_marker_$targetId')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('kec_list_item_$targetId')), findsOneWidget);
        expect(find.byKey(const Key('kec_selected_info_card')), findsOneWidget);
        expect(find.text('Kecamatan Tebing Tinggi'), findsOneWidget);
        expect(find.text('14.10.01'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
