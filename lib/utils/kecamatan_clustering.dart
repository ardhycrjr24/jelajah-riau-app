// lib/utils/kecamatan_clustering.dart
// Utilitas pengelompokan marker (spatial clustering) berbasis grid adaptif zoom
// dalam pure Dart untuk peta Kecamatan Explorer — tanpa menambah package eksternal.
// Menjamin:
// 1. Koordinat tidak valid / status `belumTerverifikasi` tidak pernah menjadi marker.
// 2. Kecamatan yang sedang dipilih selalu tampil sebagai marker individual aktif.
// 3. Saat zoom jauh & marker banyak, marker berdekatan dikelompokkan rapi dan dapat
//    diketuk untuk memperbesar (zoom in) ke wilayah cluster tersebut.

import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/kecamatan.dart';

/// Satu item hasil klasterisasi peta: dapat berupa marker tunggal atau cluster >= 2 kecamatan.
class KecamatanMapCluster {
  final String clusterId;
  final LatLng center;
  final List<Kecamatan> items;

  const KecamatanMapCluster({
    required this.clusterId,
    required this.center,
    required this.items,
  });

  bool get isCluster => items.length > 1;
  Kecamatan get primary => items.first;
  int get count => items.length;

  /// Menghitung batas koordinat (`LatLngBounds`) seluruh anggota cluster untuk zoom ekspansi.
  LatLngBounds get bounds {
    var minLat = items.first.lat!;
    var maxLat = items.first.lat!;
    var minLon = items.first.lon!;
    var maxLon = items.first.lon!;
    for (final item in items) {
      final lat = item.lat!;
      final lon = item.lon!;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lon < minLon) minLon = lon;
      if (lon > maxLon) maxLon = lon;
    }
    return LatLngBounds(
      LatLng(minLat, minLon),
      LatLng(maxLat, maxLon),
    );
  }
}

/// Utilitas klasterisasi dan perhitungan viewport kamera untuk [Kecamatan].
abstract final class KecamatanClustering {
  /// Batas default seluruh Provinsi Riau (untuk reset / fallback kamera).
  static final LatLngBounds riauDefaultBounds = LatLngBounds(
    const LatLng(-1.05, 100.05),
    const LatLng(2.35, 103.75),
  );

  /// Titik pusat default peta Provinsi Riau.
  static const LatLng riauDefaultCenter = LatLng(0.55, 101.85);

  /// Ambang zoom di mana seluruh marker tampil individual tanpa klaster.
  static const double unclusterZoomThreshold = 9.8;

  /// Ambang jumlah marker maksimum yang tetap ditampilkan individual walau zoom rendah.
  static const int directRenderMaxCount = 22;

  /// Menyaring hanya kecamatan yang memiliki koordinat valid & terverifikasi.
  static List<Kecamatan> validMarkersOnly(Iterable<Kecamatan> source) {
    return source.where((item) => item.memilikiKoordinatValid).toList();
  }

  /// Mengelompokkan marker kecamatan berdasarkan level [zoom] aktif.
  ///
  /// Kecamatan dengan [selectedKecamatanId] selalu dipisahkan sebagai marker tunggal
  /// agar sorotan marker aktif tidak pernah tersembunyi di dalam cluster.
  static List<KecamatanMapCluster> buildClusters({
    required List<Kecamatan> items,
    required double zoom,
    String? selectedKecamatanId,
  }) {
    final valid = validMarkersOnly(items);
    if (valid.isEmpty) return const [];

    if (zoom >= unclusterZoomThreshold || valid.length <= directRenderMaxCount) {
      return valid
          .map(
            (item) => KecamatanMapCluster(
              clusterId: item.id,
              center: LatLng(item.lat!, item.lon!),
              items: [item],
            ),
          )
          .toList(growable: false);
    }

    // Ukuran sel grid (dalam derajat) menyusut eksponensial seiring zoom bertambah
    // dengan jarak minimum >= ~50 px layar agar lingkaran klaster 42 px tidak bertumpuk.
    final zoomDelta = (zoom - 6.8).clamp(0.0, 3.5);
    final cellSizeDeg = 0.76 / math.pow(2.0, zoomDelta);

    final buckets = <String, List<Kecamatan>>{};
    Kecamatan? selectedItem;

    for (final item in valid) {
      if (selectedKecamatanId != null && item.id == selectedKecamatanId) {
        selectedItem = item;
        continue;
      }
      final gx = (item.lon! / cellSizeDeg).floor();
      final gy = (item.lat! / cellSizeDeg).floor();
      final key = '$gx:$gy';
      buckets.putIfAbsent(key, () => []).add(item);
    }

    final result = <KecamatanMapCluster>[];
    final sortedKeys = buckets.keys.toList()..sort();
    for (final key in sortedKeys) {
      final group = buckets[key]!;
      if (group.length == 1) {
        final single = group.first;
        result.add(
          KecamatanMapCluster(
            clusterId: single.id,
            center: LatLng(single.lat!, single.lon!),
            items: group,
          ),
        );
      } else {
        var sumLat = 0.0;
        var sumLon = 0.0;
        for (final item in group) {
          sumLat += item.lat!;
          sumLon += item.lon!;
        }
        result.add(
          KecamatanMapCluster(
            clusterId: 'cluster-$key-${group.length}',
            center: LatLng(sumLat / group.length, sumLon / group.length),
            items: List<Kecamatan>.unmodifiable(group),
          ),
        );
      }
    }

    // Tambahkan marker terpilih terakhir agar berada pada lapisan paling atas (z-order).
    if (selectedItem != null) {
      result.add(
        KecamatanMapCluster(
          clusterId: selectedItem.id,
          center: LatLng(selectedItem.lat!, selectedItem.lon!),
          items: [selectedItem],
        ),
      );
    }

    return result;
  }

  /// Menghitung batas kamera (`LatLngBounds`) untuk menyesuaikan seluruh marker valid.
  /// Mengembalikan `null` jika tidak ada marker valid.
  static LatLngBounds? boundsFor(List<Kecamatan> items) {
    final valid = validMarkersOnly(items);
    if (valid.isEmpty) return null;
    var minLat = valid.first.lat!;
    var maxLat = valid.first.lat!;
    var minLon = valid.first.lon!;
    var maxLon = valid.first.lon!;
    for (final item in valid) {
      final lat = item.lat!;
      final lon = item.lon!;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lon < minLon) minLon = lon;
      if (lon > maxLon) maxLon = lon;
    }
    // Pastikan bounds tidak kolaps bila hanya 1 titik
    if ((maxLat - minLat).abs() < 0.04) {
      minLat -= 0.03;
      maxLat += 0.03;
    }
    if ((maxLon - minLon).abs() < 0.04) {
      minLon -= 0.03;
      maxLon += 0.03;
    }
    return LatLngBounds(
      LatLng(minLat, minLon),
      LatLng(maxLat, maxLon),
    );
  }
}
