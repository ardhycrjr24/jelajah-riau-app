// backend/test/geo.test.ts
// Pengujian unit Point-in-Polygon (Polygon, MultiPolygon, holes, garis batas,
// urutan koordinat GeoJSON [lon, lat]) dan geometri batas administratif Provinsi Riau (BIG 1:50.000).

import { describe, expect, it } from 'vitest';

import {
  type GeoJsonMultiPolygonGeometry,
  type GeoJsonPolygonGeometry,
  isPointInGeometry,
} from '../src/geo/point-in-polygon';
import {
  findRiauRegionName,
  getSampleBoundaryVertex,
  isPointInRiau,
  isPointStrictlyInRiau,
  RIAU_BOUNDARY_SUMMARY,
  RIAU_COASTAL_TOLERANCE_DEG,
} from '../src/geo/riau-boundary';

describe('Point-in-Polygon Engine (GeoJSON [longitude, latitude])', () => {
  it('Menangani Polygon, titik tepat di vertex/garis batas, dan menolak titik di luar poligon', () => {
    const square: GeoJsonPolygonGeometry = {
      type: 'Polygon',
      coordinates: [
        [
          [100.0, 0.0],
          [102.0, 0.0],
          [102.0, 2.0],
          [100.0, 2.0],
          [100.0, 0.0],
        ],
      ],
    };

    // Di dalam poligon
    expect(isPointInGeometry(101.0, 1.0, square)).toBe(true);
    // Tepat di vertex
    expect(isPointInGeometry(100.0, 0.0, square)).toBe(true);
    expect(isPointInGeometry(102.0, 2.0, square)).toBe(true);
    // Tepat di garis batas (bawah, atas, kiri, kanan)
    expect(isPointInGeometry(101.0, 0.0, square)).toBe(true);
    expect(isPointInGeometry(101.0, 2.0, square)).toBe(true);
    expect(isPointInGeometry(100.0, 1.0, square)).toBe(true);
    expect(isPointInGeometry(102.0, 1.0, square)).toBe(true);

    // Di luar poligon (termasuk sangat dekat dengan garis batas)
    expect(isPointInGeometry(102.0001, 1.0, square)).toBe(false);
    expect(isPointInGeometry(99.9999, 1.0, square)).toBe(false);
    expect(isPointInGeometry(101.0, -0.0001, square)).toBe(false);

    // Urutan koordinat tertukar [lat, lon] wajib gagal (bukan 101 di sumbu X)
    expect(isPointInGeometry(1.0, 101.0, square)).toBe(false);
  });

  it('Menangani Polygon dengan lubang (interior ring / hole)', () => {
    const donut: GeoJsonPolygonGeometry = {
      type: 'Polygon',
      coordinates: [
        // Exterior ring: [0..10] x [0..10]
        [
          [0, 0],
          [10, 0],
          [10, 10],
          [0, 10],
          [0, 0],
        ],
        // Interior ring (hole): [3..7] x [3..7]
        [
          [3, 3],
          [3, 7],
          [7, 7],
          [7, 3],
          [3, 3],
        ],
      ],
    };

    // Di cincin daratan (dalam exterior, luar hole) -> diterima
    expect(isPointInGeometry(1.5, 5.0, donut)).toBe(true);
    expect(isPointInGeometry(8.5, 8.5, donut)).toBe(true);
    // Tepat di garis tepi lubang -> diterima (inklusif pada garis batas)
    expect(isPointInGeometry(3.0, 5.0, donut)).toBe(true);
    // Tepat di dalam lubang -> WAJIB ditolak
    expect(isPointInGeometry(5.0, 5.0, donut)).toBe(false);
    expect(isPointInGeometry(4.0, 6.0, donut)).toBe(false);
    // Di luar exterior -> ditolak
    expect(isPointInGeometry(11.0, 5.0, donut)).toBe(false);
  });

  it('Menangani MultiPolygon (pulau terpisah) dan menolak perairan di antara pulau', () => {
    const archipelago: GeoJsonMultiPolygonGeometry = {
      type: 'MultiPolygon',
      coordinates: [
        // Pulau 1
        [
          [
            [101.0, 1.0],
            [101.4, 1.0],
            [101.4, 1.4],
            [101.0, 1.4],
            [101.0, 1.0],
          ],
        ],
        // Pulau 2
        [
          [
            [102.0, 1.0],
            [102.5, 1.0],
            [102.5, 1.5],
            [102.0, 1.5],
            [102.0, 1.0],
          ],
        ],
      ],
    };

    expect(isPointInGeometry(101.2, 1.2, archipelago)).toBe(true);
    expect(isPointInGeometry(102.3, 1.3, archipelago)).toBe(true);
    expect(isPointInGeometry(102.5, 1.25, archipelago)).toBe(true); // garis batas Pulau 2
    // Perairan di antara Pulau 1 dan Pulau 2 -> ditolak
    expect(isPointInGeometry(101.7, 1.2, archipelago)).toBe(false);
    // Jauh di luar MultiPolygon -> ditolak
    expect(isPointInGeometry(104.0, 1.2, archipelago)).toBe(false);
  });
});

describe('Geometri Batas Administratif Provinsi Riau (BIG 1:50.000)', () => {
  it('Memuat seluruh 12 fitur kabupaten/kota dan 83 poligon pulau/daratan resmi BIG', () => {
    expect(RIAU_BOUNDARY_SUMMARY.featureCount).toBe(12);
    expect(RIAU_BOUNDARY_SUMMARY.polygonCount).toBeGreaterThanOrEqual(80);
    expect(RIAU_BOUNDARY_SUMMARY.source).toContain('Badan Informasi Geospasial');
  });

  it('Menerima seluruh 12 kabupaten/kota Riau, pulau-pulau (Rupat & Meranti), dan titik tepat di garis batas', () => {
    const riau12 = [
      { nama: 'Pekanbaru', lat: 0.5071, lon: 101.4478, expected: 'Kota Pekanbaru' },
      { nama: 'Dumai', lat: 1.6667, lon: 101.45, expected: 'Kota Dumai' },
      { nama: 'Bengkalis', lat: 1.47, lon: 102.1, expected: 'Bengkalis' },
      { nama: 'Bengkalis (pusat kota)', lat: 1.4748, lon: 102.1043, expected: 'Bengkalis' },
      { nama: 'Siak', lat: 0.8, lon: 102.05, expected: 'Siak' },
      { nama: 'Kampar', lat: 0.35, lon: 101.03, expected: 'Kampar' },
      { nama: 'Pelalawan', lat: 0.4, lon: 101.85, expected: 'Pelalawan' },
      { nama: 'Rokan Hilir', lat: 2.15, lon: 100.81, expected: 'Rokan Hilir' },
      { nama: 'Rokan Hulu', lat: 0.87, lon: 100.26, expected: 'Rokan Hulu' },
      { nama: 'Kuantan Singingi', lat: -0.53, lon: 101.55, expected: 'Kuantan Singingi' },
      { nama: 'Indragiri Hulu', lat: -0.38, lon: 102.55, expected: 'Indragiri Hulu' },
      { nama: 'Indragiri Hilir', lat: -0.33, lon: 103.15, expected: 'Indragiri Hilir' },
      { nama: 'Kepulauan Meranti', lat: 1.01, lon: 102.71, expected: 'Kepulauan Meranti' },
      // Pulau-pulau di Riau (MultiPolygon)
      { nama: 'Pulau Rupat (Bengkalis)', lat: 1.88, lon: 101.6, expected: 'Bengkalis' },
      { nama: 'Pulau Rangsang (Meranti)', lat: 0.92, lon: 102.95, expected: 'Kepulauan Meranti' },
    ];

    for (const item of riau12) {
      expect(isPointInRiau(item.lat, item.lon), `Gagal pada ${item.nama}`).toBe(
        true,
      );
      expect(findRiauRegionName(item.lat, item.lon)).toBe(item.expected);
    }

    // Titik tepat di garis batas (vertex poligon BIG) wajib diterima oleh validator eksak
    const [boundaryLon, boundaryLat] = getSampleBoundaryVertex();
    expect(isPointStrictlyInRiau(boundaryLat, boundaryLon)).toBe(true);
    expect(isPointInRiau(boundaryLat, boundaryLon)).toBe(true);
  });

  it('Menolak titik di luar Provinsi Riau termasuk titik yang dulunya lolos bounding box persegi', () => {
    const outsideTargets = [
      { label: 'Batam (Kepri)', lat: 1.0456, lon: 104.0305 },
      { label: 'Singapura', lat: 1.3521, lon: 103.8198 },
      { label: 'Jambi', lat: -1.6101, lon: 103.6131 },
      { label: 'Medan (Sumut)', lat: 3.5952, lon: 98.6722 },
      { label: 'Jakarta', lat: -6.2088, lon: 106.8456 },
      { label: 'Tokyo', lat: 35.6762, lon: 139.6503 },
      // Titik di luar Riau yang dulunya lolos bounding box persegi (-1.25..2.55, 100.0..103.8):
      { label: 'Padang (Sumbar)', lat: -0.9471, lon: 100.4172 },
      { label: 'Bukittinggi (Sumbar)', lat: -0.3056, lon: 100.3692 },
      { label: 'Selat Malaka (laut lepas)', lat: 2.2, lon: 102.2 },
      { label: 'Luar batas barat daya (~20 km di Sumbar)', lat: 0.0, lon: 100.1 },
    ];

    for (const target of outsideTargets) {
      expect(
        isPointInRiau(target.lat, target.lon),
        `Seharusnya menolak ${target.label}`,
      ).toBe(false);
    }
  });

  it('Regression batas darat 4 provinsi tetangga: toleransi pesisir 0.0035° TIDAK bocor ke Sumbar, Jambi, Sumut, maupun Kepri', () => {
    expect(RIAU_COASTAL_TOLERANCE_DEG).toBe(0.0035);
    expect(RIAU_BOUNDARY_SUMMARY.coastalToleranceRegions).toEqual([
      'Bengkalis',
      'Kepulauan Meranti',
      'Kota Dumai',
    ]);

    const neighborBorderPoints = [
      // Sumatera Barat — termasuk titik sangat dekat (~333 m) di barat batas darat Kampar!
      { label: 'Sumbar — 333m barat batas darat Kampar', lat: 0.36044, lon: 100.42631 },
      { label: 'Sumbar — Pangkalan Koto Baru', lat: 0.092, lon: 100.715 },
      { label: 'Sumbar — Payakumbuh', lat: -0.2202, lon: 100.6308 },
      { label: 'Sumbar — Pasaman Timur (Lubuk Sikaping)', lat: 0.1333, lon: 100.1667 },
      { label: 'Sumbar — Sijunjung', lat: -0.692, lon: 101.005 },
      { label: 'Sumbar — Dharmasraya (Pulau Punjung)', lat: -0.967, lon: 101.515 },
      // Jambi — termasuk titik sangat dekat (~222 m) di selatan batas darat Indragiri Hulu!
      { label: 'Jambi — 222m selatan batas darat Inhu', lat: -1.107, lon: 102.2 },
      { label: 'Jambi — Kuala Tungkal (Tanjab Barat)', lat: -0.8167, lon: 103.4667 },
      { label: 'Jambi — Merlung', lat: -1.24, lon: 103.05 },
      { label: 'Jambi — Muara Bungo', lat: -1.495, lon: 102.115 },
      { label: 'Jambi — Muara Tebo', lat: -1.448, lon: 102.435 },
      // Sumatera Utara — termasuk titik sangat dekat (~222 m) di utara batas Rokan Hilir & barat Rokan Hulu!
      { label: 'Sumut — 222m barat batas darat Rokan Hulu', lat: 0.95, lon: 100.048 },
      { label: 'Sumut — 222m utara batas Rokan Hilir', lat: 2.549, lon: 100.8 },
      { label: 'Sumut — Kota Pinang (Labusel)', lat: 1.894, lon: 100.068 },
      { label: 'Sumut — Sibuhuan (Padang Lawas)', lat: 1.073, lon: 99.74 },
      { label: 'Sumut — Panai Hilir (Labuhanbatu)', lat: 2.52, lon: 100.12 },
      // Kepulauan Riau — pulau-pulau terdekat di timur Meranti & Inhil
      { label: 'Kepri — Tanjung Balai Karimun', lat: 0.992, lon: 103.433 },
      { label: 'Kepri — Pulau Kundur', lat: 0.75, lon: 103.41 },
      { label: 'Kepri — Batam', lat: 1.0456, lon: 104.0305 },
      { label: 'Kepri — Tanjungpinang', lat: 0.9186, lon: 104.4555 },
    ];

    for (const point of neighborBorderPoints) {
      expect(
        isPointInRiau(point.lat, point.lon),
        `Kebocoran batas pada ${point.label}`,
      ).toBe(false);
    }
  });

  it('Titik pesisir Bengkalis & Kepulauan Meranti tetap diterima, tetapi perairan > 390 m di luar pulau ditolak', () => {
    const coastalAccepted = [
      { label: 'Bengkalis dataset (239m dari pantai)', lat: 1.47, lon: 102.1 },
      { label: 'Bengkalis Pelabuhan Bandar Sri Laksamana', lat: 1.4715, lon: 102.103 },
      { label: 'Bengkalis pusat kota', lat: 1.4748, lon: 102.1043 },
      { label: 'Pulau Rupat Pantai Pesona', lat: 2.095, lon: 101.665 },
      { label: 'Kepulauan Meranti dataset (Selatpanjang)', lat: 1.01, lon: 102.71 },
      { label: 'Selatpanjang waterfront (305m dari pantai)', lat: 1.015, lon: 102.705 },
      { label: 'Pulau Rangsang (Meranti)', lat: 0.92, lon: 102.95 },
    ];

    for (const p of coastalAccepted) {
      expect(isPointInRiau(p.lat, p.lon), `Gagal pada ${p.label}`).toBe(true);
    }

    // 1.1 km di tengah Selat Bengkalis/Malaka (> 0.0035°) ditolak
    expect(isPointInRiau(1.46, 102.1)).toBe(false);
  });

  it('Performa 83 poligon sangat cepat untuk Cloudflare Workers (< 0.1 ms rata-rata per request)', () => {
    const sampleCoords: Array<[number, number]> = [
      [0.5071, 101.4478], // Pekanbaru (inside)
      [1.47, 102.1], // Bengkalis (coastal tolerance)
      [1.01, 102.71], // Meranti (MultiPolygon island)
      [-0.9471, 100.4172], // Padang (outside, inside envelope)
      [35.6762, 139.6503], // Tokyo (outside envelope O(1))
    ];

    const iterations = 1000;
    const start = performance.now();
    for (let i = 0; i < iterations; i++) {
      const [lat, lon] = sampleCoords[i % sampleCoords.length]!;
      isPointInRiau(lat, lon);
    }
    const elapsedMs = performance.now() - start;
    // 1000 evaluasi wajib selesai jauh di bawah 100 ms (< 0.1 ms/request)
    expect(elapsedMs).toBeLessThan(100);
  });
});
