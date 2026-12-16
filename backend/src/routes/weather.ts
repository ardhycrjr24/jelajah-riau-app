// backend/src/routes/weather.ts
// Proxy server-side OpenWeather Current Weather API pada Cloudflare Workers.
// Menjaga agar `OWM_API_KEY` tetap berada di Cloudflare Secrets dan tidak pernah
// masuk ke bundle JavaScript Flutter Web.

import { Hono } from 'hono';

import type { AppBindings } from '../env';
import { isPointInRiau } from '../geo/riau-boundary';

const NUMERIC_COORD_PATTERN = /^-?\d+(?:\.\d+)?$/;

export function parseCoordinateParam(raw: string | undefined): number | null {
  if (!raw) return null;
  const trimmed = raw.trim();
  if (!NUMERIC_COORD_PATTERN.test(trimmed)) return null;
  const value = Number(trimmed);
  return Number.isFinite(value) ? value : null;
}

/**
 * Memvalidasi bahwa koordinat `(lat, lon)` berada dalam geometri batas administratif
 * Provinsi Riau (BIG 1:50.000, 12 kabupaten/kota & pulau-pulau) menggunakan Point-in-Polygon.
 */
export function isWithinRiauGeometry(lat: number, lon: number): boolean {
  return isPointInRiau(lat, lon);
}

export function createWeatherRoutes(fetchImpl: typeof fetch = fetch) {
  const routes = new Hono<{ Bindings: AppBindings }>();

  routes.get('/weather', async (c) => {
    const apiKey = c.env.OWM_API_KEY?.trim();
    if (!apiKey) {
      return c.json(
        { error: 'Layanan cuaca belum dikonfigurasi pada server.' },
        503,
      );
    }

    const lat = parseCoordinateParam(c.req.query('lat'));
    const lon = parseCoordinateParam(c.req.query('lon'));

    if (
      lat === null ||
      lon === null ||
      lat < -90 ||
      lat > 90 ||
      lon < -180 ||
      lon > 180 ||
      !isWithinRiauGeometry(lat, lon)
    ) {
      return c.json(
        { error: 'Koordinat berada di luar cakupan wilayah Provinsi Riau.' },
        400,
      );
    }

    const upstreamUrl = new URL('https://api.openweathermap.org/data/2.5/weather');
    upstreamUrl.searchParams.set('lat', lat.toFixed(4));
    upstreamUrl.searchParams.set('lon', lon.toFixed(4));
    upstreamUrl.searchParams.set('units', 'metric');
    upstreamUrl.searchParams.set('lang', 'id');
    upstreamUrl.searchParams.set('appid', apiKey);

    try {
      const upstream = await fetchImpl(upstreamUrl.toString(), {
        headers: { Accept: 'application/json' },
      });

      if (!upstream.ok) {
        return c.json(
          { error: `Layanan cuaca mengembalikan kode ${upstream.status}.` },
          upstream.status === 429 ? 429 : 502,
        );
      }

      const payload = await upstream.json();
      c.header('Cache-Control', 'public, max-age=600');
      return c.json(payload, 200);
    } catch {
      return c.json(
        { error: 'Tidak dapat menghubungi layanan cuaca saat ini.' },
        502,
      );
    }
  });

  return routes;
}
