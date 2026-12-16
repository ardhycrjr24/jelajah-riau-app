// backend/src/geo/point-in-polygon.ts
// Implementasi validasi Point-in-Polygon untuk geometri GeoJSON RFC 7946:
// - Urutan koordinat GeoJSON wajib [longitude, latitude].
// - Mendukung Polygon, MultiPolygon, Feature, dan FeatureCollection.
// - Mendukung exterior ring dan interior rings (holes).
// - Menangani titik tepat di garis batas / vertex secara deterministik (inklusif).

export type GeoJsonPosition = readonly [number, number] | readonly number[];
export type GeoJsonLinearRing = readonly GeoJsonPosition[];
export type GeoJsonPolygonCoords = readonly GeoJsonLinearRing[];
export type GeoJsonMultiPolygonCoords = readonly GeoJsonPolygonCoords[];

export interface GeoJsonPolygonGeometry {
  readonly type: 'Polygon';
  readonly coordinates: GeoJsonPolygonCoords;
}

export interface GeoJsonMultiPolygonGeometry {
  readonly type: 'MultiPolygon';
  readonly coordinates: GeoJsonMultiPolygonCoords;
}

export type GeoJsonAreaGeometry =
  | GeoJsonPolygonGeometry
  | GeoJsonMultiPolygonGeometry;

export interface GeoJsonAreaFeature<
  TProps extends Record<string, unknown> = Record<string, unknown>,
> {
  readonly type: 'Feature';
  readonly properties: TProps;
  readonly geometry: GeoJsonAreaGeometry;
}

export interface GeoJsonAreaFeatureCollection<
  TProps extends Record<string, unknown> = Record<string, unknown>,
> {
  readonly type: 'FeatureCollection';
  readonly features: readonly GeoJsonAreaFeature<TProps>[];
}

export interface BoundingBox {
  readonly minLon: number;
  readonly maxLon: number;
  readonly minLat: number;
  readonly maxLat: number;
}

export type RingClassification = 'inside' | 'outside' | 'boundary';

export const DEFAULT_GEOMETRY_EPSILON = 1e-9;

/**
 * Menghitung bounding box dari satu linear ring GeoJSON (`[lon, lat]`).
 */
export function computeRingBBox(ring: GeoJsonLinearRing): BoundingBox {
  let minLon = Infinity;
  let maxLon = -Infinity;
  let minLat = Infinity;
  let maxLat = -Infinity;

  for (const pos of ring) {
    const lon = pos[0];
    const lat = pos[1];
    if (lon === undefined || lat === undefined) continue;
    if (lon < minLon) minLon = lon;
    if (lon > maxLon) maxLon = lon;
    if (lat < minLat) minLat = lat;
    if (lat > maxLat) maxLat = lat;
  }

  return { minLon, maxLon, minLat, maxLat };
}

/**
 * Menghitung jarak terpendek (dalam derajat bidang) dari titik `(px, py)` ke segmen `A->B`.
 * Aman terhadap segmen degeneratif (panjang nol / titik penutup ring yang identik).
 */
export function distancePointToSegment(
  px: number,
  py: number,
  ax: number,
  ay: number,
  bx: number,
  by: number,
): number {
  const dx = bx - ax;
  const dy = by - ay;
  const lenSq = dx * dx + dy * dy;
  if (lenSq === 0) {
    return Math.hypot(px - ax, py - ay);
  }
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / lenSq));
  return Math.hypot(px - (ax + t * dx), py - (ay + t * dy));
}

/**
 * Mengembalikan `true` jika titik `(px, py)` berada tepat pada segmen garis `A->B`
 * (termasuk pada kedua titik ujung/vertex) dalam toleransi numerik [epsilon].
 */
export function isPointOnSegment(
  px: number,
  py: number,
  ax: number,
  ay: number,
  bx: number,
  by: number,
  epsilon = DEFAULT_GEOMETRY_EPSILON,
): boolean {
  if (
    px < Math.min(ax, bx) - epsilon ||
    px > Math.max(ax, bx) + epsilon ||
    py < Math.min(ay, by) - epsilon ||
    py > Math.max(ay, by) + epsilon
  ) {
    return false;
  }

  return distancePointToSegment(px, py, ax, ay, bx, by) <= epsilon;
}

/**
 * Mengklasifikasikan posisi titik GeoJSON `(lon, lat)` terhadap satu linear ring
 * menggunakan metode even-odd Ray-Casting dengan pemeriksaan garis batas terlebih dahulu.
 */
export function classifyPointInRing(
  lon: number,
  lat: number,
  ring: GeoJsonLinearRing,
  epsilon = DEFAULT_GEOMETRY_EPSILON,
): RingClassification {
  const n = ring.length;
  if (n < 3) return 'outside';

  let inside = false;
  for (let i = 0, j = n - 1; i < n; j = i++) {
    const pi = ring[i];
    const pj = ring[j];
    if (!pi || !pj) continue;

    const xi = pi[0];
    const yi = pi[1];
    const xj = pj[0];
    const yj = pj[1];
    if (
      xi === undefined ||
      yi === undefined ||
      xj === undefined ||
      yj === undefined
    ) {
      continue;
    }

    if (isPointOnSegment(lon, lat, xi, yi, xj, yj, epsilon)) {
      return 'boundary';
    }

    const crossesLat = (yi > lat) !== (yj > lat);
    if (crossesLat) {
      const intersectLon = ((xj - xi) * (lat - yi)) / (yj - yi) + xi;
      if (lon < intersectLon) {
        inside = !inside;
      }
    }
  }

  return inside ? 'inside' : 'outside';
}

/**
 * Memeriksa apakah titik `(lon, lat)` berada di dalam atau tepat pada batas satu GeoJSON Polygon.
 * - `polygon[0]` adalah exterior ring.
 * - `polygon[1..]` (jika ada) adalah interior rings (lubang/holes).
 *   Titik yang berada di dalam lubang (strictly inside) ditolak (`false`),
 *   sedangkan titik tepat pada garis tepi lubang (boundary) tetap dianggap bagian batas valid (`true`).
 */
export function isPointInPolygonCoords(
  lon: number,
  lat: number,
  polygon: GeoJsonPolygonCoords,
  epsilon = DEFAULT_GEOMETRY_EPSILON,
  precomputedBBox?: BoundingBox,
): boolean {
  const exterior = polygon[0];
  if (!exterior || exterior.length < 3) return false;

  if (precomputedBBox) {
    if (
      lon < precomputedBBox.minLon - epsilon ||
      lon > precomputedBBox.maxLon + epsilon ||
      lat < precomputedBBox.minLat - epsilon ||
      lat > precomputedBBox.maxLat + epsilon
    ) {
      return false;
    }
  }

  const outerStatus = classifyPointInRing(lon, lat, exterior, epsilon);
  if (outerStatus === 'outside') return false;
  if (outerStatus === 'boundary') return true;

  for (let h = 1; h < polygon.length; h++) {
    const hole = polygon[h];
    if (!hole || hole.length < 3) continue;
    const holeStatus = classifyPointInRing(lon, lat, hole, epsilon);
    if (holeStatus === 'inside') {
      return false;
    }
  }

  return true;
}

/**
 * Memeriksa apakah titik GeoJSON `[lon, lat]` berada di dalam atau tepat pada batas
 * geometri `Polygon`, `MultiPolygon`, `Feature`, atau `FeatureCollection`.
 */
export function isPointInGeometry(
  lon: number,
  lat: number,
  target:
    | GeoJsonAreaGeometry
    | GeoJsonAreaFeature
    | GeoJsonAreaFeatureCollection,
  epsilon = DEFAULT_GEOMETRY_EPSILON,
): boolean {
  if (!Number.isFinite(lon) || !Number.isFinite(lat)) return false;

  if (target.type === 'FeatureCollection') {
    return target.features.some((feature) =>
      isPointInGeometry(lon, lat, feature.geometry, epsilon),
    );
  }
  if (target.type === 'Feature') {
    return isPointInGeometry(lon, lat, target.geometry, epsilon);
  }
  if (target.type === 'Polygon') {
    return isPointInPolygonCoords(lon, lat, target.coordinates, epsilon);
  }
  return target.coordinates.some((poly) =>
    isPointInPolygonCoords(lon, lat, poly, epsilon),
  );
}

/**
 * Menghitung jarak minimum (dalam derajat) dari titik `(lon, lat)` ke garis batas
 * exterior ring sebuah poligon GeoJSON.
 */
export function distanceToRing(
  lon: number,
  lat: number,
  ring: GeoJsonLinearRing,
): number {
  const n = ring.length;
  if (n < 2) return Infinity;

  let minDist = Infinity;
  for (let i = 0, j = n - 1; i < n; j = i++) {
    const pi = ring[i];
    const pj = ring[j];
    if (!pi || !pj) continue;
    const xi = pi[0];
    const yi = pi[1];
    const xj = pj[0];
    const yj = pj[1];
    if (
      xi === undefined ||
      yi === undefined ||
      xj === undefined ||
      yj === undefined
    ) {
      continue;
    }
    const d = distancePointToSegment(lon, lat, xi, yi, xj, yj);
    if (d < minDist) minDist = d;
  }
  return minDist;
}
