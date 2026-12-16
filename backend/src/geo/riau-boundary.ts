// backend/src/geo/riau-boundary.ts
// Validator batas administratif Provinsi Riau berbasis geometri lokal resmi BIG 1:50.000
// (Badan Informasi Geospasial — BATASWILAYAH/BATAS_WILAYAH MapServer Layer 12, TASWIL50000 2023/2024).

import riauBoundaryJson from '../data/riau-boundary.geojson.json';
import {
  type BoundingBox,
  computeRingBBox,
  DEFAULT_GEOMETRY_EPSILON,
  distanceToRing,
  type GeoJsonAreaFeatureCollection,
  type GeoJsonPolygonCoords,
  isPointInPolygonCoords,
} from './point-in-polygon';

interface IndexedPolygon {
  readonly regionName: string;
  readonly allowCoastalTolerance: boolean;
  readonly coords: GeoJsonPolygonCoords;
  readonly bbox: BoundingBox;
}

interface RiauFeatureProps extends Record<string, unknown> {
  readonly namobj: string;
  readonly wadmpr: string;
  readonly kdppum: string;
  readonly metadata: string;
}

const riauCollection =
  riauBoundaryJson as unknown as GeoJsonAreaFeatureCollection<RiauFeatureProps>;

/**
 * Hanya wilayah pesisir/kepulauan Riau yang TIDAK memiliki perbatasan darat
 * dengan provinsi tetangga (Sumatera Barat, Sumatera Utara, Jambi) yang boleh
 * memakai toleransi pesisir. Seluruh batas darat antar-provinsi wajib 0° (eksak).
 *
 * Jarak laut terdekat dari wilayah ini ke Kepulauan Riau (Pulau Karimun / Kundur)
 * adalah > 14 km (> 0.12°), jauh melampaui toleransi 0.0035° (~390 m).
 */
const COASTAL_ONLY_REGIONS = new Set<string>([
  'Bengkalis',
  'Kepulauan Meranti',
  'Kota Dumai',
]);

/**
 * Toleransi pesisir sempit (0.0035° ≈ 390 meter) khusus pada garis pantai
 * `COASTAL_ONLY_REGIONS` untuk mengakomodasi generalisasi garis pantai BIG (~222 m)
 * dan titik dermaga/ibu kota pesisir 2 desimal (mis. Bengkalis 1.4700, 102.1000
 * yang berjarak ~239 m dari garis pantai Pulau Bengkalis, atau waterfront Selatpanjang ~305 m).
 */
export const RIAU_COASTAL_TOLERANCE_DEG = 0.0035;

const indexedPolygons: IndexedPolygon[] = [];
const coastalIndexedPolygons: IndexedPolygon[] = [];
let overallMinLon = Infinity;
let overallMaxLon = -Infinity;
let overallMinLat = Infinity;
let overallMaxLat = -Infinity;

for (const feature of riauCollection.features) {
  const regionName = feature.properties.namobj;
  const allowCoastalTolerance = COASTAL_ONLY_REGIONS.has(regionName);
  const polys: readonly GeoJsonPolygonCoords[] =
    feature.geometry.type === 'MultiPolygon'
      ? feature.geometry.coordinates
      : [feature.geometry.coordinates];

  for (const poly of polys) {
    const exterior = poly[0];
    if (!exterior || exterior.length < 3) continue;
    const bbox = computeRingBBox(exterior);
    const indexed: IndexedPolygon = {
      regionName,
      allowCoastalTolerance,
      coords: poly,
      bbox,
    };
    indexedPolygons.push(indexed);
    if (allowCoastalTolerance) {
      coastalIndexedPolygons.push(indexed);
    }

    if (bbox.minLon < overallMinLon) overallMinLon = bbox.minLon;
    if (bbox.maxLon > overallMaxLon) overallMaxLon = bbox.maxLon;
    if (bbox.minLat < overallMinLat) overallMinLat = bbox.minLat;
    if (bbox.maxLat > overallMaxLat) overallMaxLat = bbox.maxLat;
  }
}

export const RIAU_OVERALL_ENVELOPE: BoundingBox = {
  minLon: overallMinLon,
  maxLon: overallMaxLon,
  minLat: overallMinLat,
  maxLat: overallMaxLat,
};

export const RIAU_BOUNDARY_SUMMARY = {
  source: riauBoundaryJson.metadata.source,
  sourceUrl: riauBoundaryJson.metadata.sourceUrl,
  license: riauBoundaryJson.metadata.license,
  sourceVersions: riauBoundaryJson.metadata.sourceVersions,
  featureCount: riauCollection.features.length,
  polygonCount: indexedPolygons.length,
  coastalTolerancePolygonCount: coastalIndexedPolygons.length,
  coastalToleranceRegions: Array.from(COASTAL_ONLY_REGIONS),
  coastalToleranceDeg: RIAU_COASTAL_TOLERANCE_DEG,
} as const;

/**
 * Memeriksa apakah koordinat `(lat, lon)` berada tepat di dalam atau pada garis batas
 * poligon daratan resmi BIG Provinsi Riau (tanpa toleransi pesisir tambahan).
 */
export function isPointStrictlyInRiau(lat: number, lon: number): boolean {
  if (
    !Number.isFinite(lat) ||
    !Number.isFinite(lon) ||
    lat < -90 ||
    lat > 90 ||
    lon < -180 ||
    lon > 180
  ) {
    return false;
  }

  if (
    lon < overallMinLon - DEFAULT_GEOMETRY_EPSILON ||
    lon > overallMaxLon + DEFAULT_GEOMETRY_EPSILON ||
    lat < overallMinLat - DEFAULT_GEOMETRY_EPSILON ||
    lat > overallMaxLat + DEFAULT_GEOMETRY_EPSILON
  ) {
    return false;
  }

  for (const entry of indexedPolygons) {
    if (
      isPointInPolygonCoords(
        lon,
        lat,
        entry.coords,
        DEFAULT_GEOMETRY_EPSILON,
        entry.bbox,
      )
    ) {
      return true;
    }
  }

  return false;
}

/**
 * Mengembalikan nama kabupaten/kota BIG yang memuat koordinat `(lat, lon)`
 * (atau `null` bila berada di luar daratan Riau).
 */
export function findRiauRegionName(
  lat: number,
  lon: number,
  coastalToleranceDeg = RIAU_COASTAL_TOLERANCE_DEG,
): string | null {
  if (
    !Number.isFinite(lat) ||
    !Number.isFinite(lon) ||
    lat < -90 ||
    lat > 90 ||
    lon < -180 ||
    lon > 180
  ) {
    return null;
  }

  const tol = Math.max(0, coastalToleranceDeg);
  if (
    lon < overallMinLon - tol ||
    lon > overallMaxLon + tol ||
    lat < overallMinLat - tol ||
    lat > overallMaxLat + tol
  ) {
    return null;
  }

  // 1. Pemeriksaan eksak Point-in-Polygon terlebih dahulu.
  for (const entry of indexedPolygons) {
    if (
      isPointInPolygonCoords(
        lon,
        lat,
        entry.coords,
        DEFAULT_GEOMETRY_EPSILON,
        entry.bbox,
      )
    ) {
      return entry.regionName;
    }
  }

  if (tol <= 0) return null;

  // 2. Toleransi pesisir sempit (~390 m) HANYA pada poligon wilayah pesisir/pulau
  //    tanpa perbatasan darat antar-provinsi (Bengkalis, Kepulauan Meranti, Kota Dumai).
  //    Batas darat dengan Sumbar, Sumut, dan Jambi tetap 100% eksak (toleransi 0°).
  let closestRegion: string | null = null;
  let closestDist = tol;

  for (const entry of coastalIndexedPolygons) {
    if (
      lon < entry.bbox.minLon - tol ||
      lon > entry.bbox.maxLon + tol ||
      lat < entry.bbox.minLat - tol ||
      lat > entry.bbox.maxLat + tol
    ) {
      continue;
    }
    const exterior = entry.coords[0];
    if (!exterior) continue;
    const d = distanceToRing(lon, lat, exterior);
    if (d <= closestDist) {
      closestDist = d;
      closestRegion = entry.regionName;
    }
  }

  return closestRegion;
}

/**
 * Validasi geografis utama untuk endpoint `/api/weather`:
 * mengembalikan `true` jika `(lat, lon)` berada dalam geometri Provinsi Riau
 * (12 kabupaten/kota & 83 poligon pulau BIG) termasuk toleransi pesisir terbatas.
 */
export function isPointInRiau(
  lat: number,
  lon: number,
  coastalToleranceDeg = RIAU_COASTAL_TOLERANCE_DEG,
): boolean {
  return findRiauRegionName(lat, lon, coastalToleranceDeg) !== null;
}

/**
 * Mengambil satu sampel koordinat vertex pada garis batas resmi Riau (untuk pengujian garis batas).
 */
export function getSampleBoundaryVertex(): readonly [number, number] {
  const firstPoly = indexedPolygons[0];
  const firstVertex = firstPoly?.coords[0]?.[0];
  if (!firstVertex || firstVertex[0] === undefined || firstVertex[1] === undefined) {
    throw new Error('Geometri batas Riau tidak valid.');
  }
  return [firstVertex[0], firstVertex[1]];
}
