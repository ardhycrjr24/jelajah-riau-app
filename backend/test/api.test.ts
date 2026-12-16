// backend/test/api.test.ts
// Pengujian keamanan & integrasi Vitest untuk Jelajah Riau Cloudflare Workers API.

import { describe, expect, it } from 'vitest';

import {
  ANDROID_OAUTH_DEEP_LINK_BASE,
  buildAccountLinkingPolicy,
  createAuth,
  isAllowedCallbackUrl,
} from '../src/auth';
import type { AppBindings, AuthenticatedUser } from '../src/env';
import { createApp } from '../src/index';
import { InMemoryRateLimiter } from '../src/middleware/rate-limit';
import { getSampleBoundaryVertex } from '../src/geo/riau-boundary';
import { parseAndValidateFavoriteIds } from '../src/routes/sync';
import {
  isWithinRiauGeometry,
  parseCoordinateParam,
} from '../src/routes/weather';

interface StoredProfile {
  display_name: string;
  updated_at: number;
}

/**
 * Mock ringan D1Database in-memory untuk pengujian endpoint sync & isolasi antar-user.
 */
function createMockD1() {
  const favorites = new Map<string, Set<number>>();
  const profiles = new Map<string, StoredProfile>();
  const users = new Map<string, { name: string; updatedAt: string }>();

  function runStatement(sql: string, bindings: unknown[]) {
    const normalized = sql.replace(/\s+/g, ' ').trim();

    if (normalized.startsWith('SELECT display_name, updated_at FROM user_profiles')) {
      const userId = String(bindings[0]);
      return { firstResult: profiles.get(userId) ?? null, allResults: [] };
    }

    if (normalized.startsWith('INSERT INTO user_profiles')) {
      const [userId, displayName, updatedAt] = bindings;
      profiles.set(String(userId), {
        display_name: String(displayName),
        updated_at: Number(updatedAt),
      });
      return { firstResult: null, allResults: [] };
    }

    if (normalized.startsWith('UPDATE user SET name =')) {
      const [name, updatedAt, userId] = bindings;
      users.set(String(userId), {
        name: String(name),
        updatedAt: String(updatedAt),
      });
      return { firstResult: null, allResults: [] };
    }

    if (normalized.startsWith('SELECT kab_kota_id FROM user_favorites')) {
      const userId = String(bindings[0]);
      const ids = Array.from(favorites.get(userId) ?? []).sort((a, b) => a - b);
      return {
        firstResult: null,
        allResults: ids.map((kab_kota_id) => ({ kab_kota_id })),
      };
    }

    if (normalized.startsWith('DELETE FROM user_favorites')) {
      const userId = String(bindings[0]);
      favorites.set(userId, new Set<number>());
      return { firstResult: null, allResults: [] };
    }

    if (normalized.startsWith('INSERT OR IGNORE INTO user_favorites')) {
      const [userId, kabKotaId] = bindings;
      const key = String(userId);
      const set = favorites.get(key) ?? new Set<number>();
      set.add(Number(kabKotaId));
      favorites.set(key, set);
      return { firstResult: null, allResults: [] };
    }

    if (normalized.startsWith('PRAGMA table_info(')) {
      const schemaColumns: Record<string, string[]> = {
        user: [
          'id',
          'name',
          'email',
          'emailVerified',
          'image',
          'createdAt',
          'updatedAt',
        ],
        session: [
          'id',
          'expiresAt',
          'token',
          'createdAt',
          'updatedAt',
          'ipAddress',
          'userAgent',
          'userId',
        ],
        account: [
          'id',
          'accountId',
          'providerId',
          'userId',
          'accessToken',
          'refreshToken',
          'idToken',
          'accessTokenExpiresAt',
          'refreshTokenExpiresAt',
          'scope',
          'password',
          'createdAt',
          'updatedAt',
        ],
        verification: [
          'id',
          'identifier',
          'value',
          'expiresAt',
          'createdAt',
          'updatedAt',
        ],
      };
      const match = normalized.match(/PRAGMA table_info\("?(\w+)"?\)/i);
      const table = match?.[1] ?? '';
      const cols = schemaColumns[table] ?? [];
      return {
        firstResult: null,
        allResults: cols.map((name, cid) => ({
          cid,
          name,
          type: 'TEXT',
          notnull: 0,
          dflt_value: null,
          pk: name === 'id' ? 1 : 0,
        })),
      };
    }

    if (normalized.toUpperCase().startsWith('SELECT') && normalized.includes('"session"')) {
      return { firstResult: null, allResults: [] };
    }

    throw new Error(`Unsupported SQL in mock D1: ${normalized}`);
  }

  const db = {
    prepare(sql: string) {
      let boundValues: unknown[] = [];
      const stmt = {
        bind(...values: unknown[]) {
          boundValues = values;
          return stmt;
        },
        async first<T>() {
          return runStatement(sql, boundValues).firstResult as T | null;
        },
        async all<T>() {
          return {
            results: runStatement(sql, boundValues).allResults as T[],
            success: true,
            meta: { changes: 0, last_row_id: 0 },
          };
        },
        async run() {
          runStatement(sql, boundValues);
          return {
            success: true,
            meta: { changes: 1, last_row_id: 0 },
          };
        },
      };
      return stmt;
    },
    async batch(statements: Array<{ run: () => Promise<unknown> }>) {
      const out = [];
      for (const s of statements) {
        out.push(await s.run());
      }
      return out;
    },
  };

  return {
    db: db as unknown as D1Database,
    favorites,
    profiles,
    users,
  };
}

function buildTestEnv(
  db: D1Database,
  overrides: Partial<AppBindings> = {},
): AppBindings {
  return {
    DB: db,
    APP_ORIGIN: 'https://jelajahriau.web.id',
    API_BASE_URL: 'https://api.jelajahriau.web.id',
    BETTER_AUTH_SECRET: 'test-secret-minimum-32-characters-long-1234',
    OWM_API_KEY: 'super-secret-owm-key-never-leak',
    ...overrides,
  };
}

const userA: AuthenticatedUser = {
  id: 'usr_riau_01',
  email: 'usera@jelajahriau.web.id',
  name: 'Penjelajah A',
  emailVerified: true,
};

const userB: AuthenticatedUser = {
  id: 'usr_riau_02',
  email: 'userb@jelajahriau.web.id',
  name: 'Penjelajah B',
  emailVerified: true,
};

describe('Jelajah Riau Cloudflare Workers API — Security & Integration Audit', () => {
  it('GET /api/health mengonfirmasi bearer & oneTimeToken aktif tanpa membocorkan secret', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp();

    const res = await app.request(
      'https://api.jelajahriau.web.id/api/health',
      {},
      env,
    );
    expect(res.status).toBe(200);
    const text = await res.text();
    expect(text).not.toContain('super-secret-owm-key');
    expect(text).not.toContain('test-secret-minimum');

    const json = JSON.parse(text);
    expect(json.status).toBe('ok');
    expect(json.authProviders.bearerPluginEnabled).toBe(true);
    expect(json.authProviders.oneTimeTokenEnabled).toBe(true);
    expect(json.weatherProxyConfigured).toBe(true);
  });

  it('Konfigurasi Better Auth mengaktifkan plugin bearer (requireSignature), oneTimeToken (hashed), dan account linking aman', () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const auth = createAuth(env);

    const pluginIds = (auth.options.plugins ?? []).map((p) => p.id);
    expect(pluginIds).toContain('bearer');
    expect(pluginIds).toContain('one-time-token');

    const policy = buildAccountLinkingPolicy();
    expect(policy.enabled).toBe(true);
    expect(policy.allowDifferentEmails).toBe(false);
    expect(policy.requireLocalEmailVerified).toBe(true);
    expect(policy.trustedProviders).toEqual(['google']);

    expect(auth.options.advanced?.crossSubDomainCookies?.enabled).toBe(true);
    expect(auth.options.advanced?.crossSubDomainCookies?.domain).toBe(
      '.jelajahriau.web.id',
    );
    expect(auth.options.advanced?.defaultCookieAttributes?.httpOnly).toBe(true);
    expect(auth.options.advanced?.defaultCookieAttributes?.secure).toBe(true);
  });

  it('Validasi callbackURL mencegah Open Redirect pada OAuth', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp();

    expect(isAllowedCallbackUrl('https://jelajahriau.web.id/', env)).toBe(true);
    expect(
      isAllowedCallbackUrl(
        'https://api.jelajahriau.web.id/api/auth/mobile/complete',
        env,
      ),
    ).toBe(true);
    expect(isAllowedCallbackUrl('https://evil.example.com/steal', env)).toBe(
      false,
    );
    expect(isAllowedCallbackUrl('//evil.example.com', env)).toBe(false);
    expect(isAllowedCallbackUrl('javascript:alert(1)', env)).toBe(false);
    expect(isAllowedCallbackUrl('http://localhost:8080', env)).toBe(false);

    // Request POST /api/auth/sign-in/social dengan callbackURL jahat wajib ditolak (400)
    const maliciousRes = await app.request(
      'https://api.jelajahriau.web.id/api/auth/sign-in/social',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          provider: 'google',
          callbackURL: 'https://evil.example.com/phish',
        }),
      },
      env,
    );
    expect(maliciousRes.status).toBe(400);
    expect(await maliciousRes.text()).toContain('open redirect');
  });

  it('Android OAuth Bridge GET /api/auth/mobile/complete mengarahkan ke deep link jelajahriau:// dengan OTT (bukan session token)', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp({
      generateMobileOtt: async () => 'ott_short_lived_single_use_xyz',
    });

    const res = await app.request(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
      {},
      env,
    );
    expect(res.status).toBe(302);
    const location = res.headers.get('location') ?? '';
    expect(location).toBe(
      `${ANDROID_OAUTH_DEEP_LINK_BASE}?ott=ott_short_lived_single_use_xyz`,
    );
    expect(location).not.toContain('Bearer');
    expect(res.headers.get('cache-control')).toBe('no-store');
  });

  it('CORS mengizinkan origin https://jelajahriau.web.id dengan credentials & set-auth-token, tetapi menolak origin asing', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp();

    const okRes = await app.request(
      'https://api.jelajahriau.web.id/api/health',
      {
        headers: { Origin: 'https://jelajahriau.web.id' },
      },
      env,
    );
    expect(okRes.headers.get('access-control-allow-origin')).toBe(
      'https://jelajahriau.web.id',
    );
    expect(okRes.headers.get('access-control-allow-credentials')).toBe('true');
    expect(okRes.headers.get('access-control-expose-headers')).toContain(
      'set-auth-token',
    );

    const evilRes = await app.request(
      'https://api.jelajahriau.web.id/api/health',
      {
        headers: { Origin: 'https://evil.example.com' },
      },
      env,
    );
    expect(evilRes.headers.get('access-control-allow-origin')).toBeNull();

    // Uji preflight OPTIONS lintas-origin (jelajahriau.web.id -> api.jelajahriau.web.id)
    const preflightOk = await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      {
        method: 'OPTIONS',
        headers: {
          Origin: 'https://jelajahriau.web.id',
          'Access-Control-Request-Method': 'PUT',
          'Access-Control-Request-Headers': 'Authorization, Content-Type',
        },
      },
      env,
    );
    expect(preflightOk.status).toBe(204);
    expect(preflightOk.headers.get('access-control-allow-origin')).toBe(
      'https://jelajahriau.web.id',
    );
    expect(preflightOk.headers.get('access-control-allow-credentials')).toBe(
      'true',
    );
  });

  it('Plugin Better Auth bearer() aktif pada hook request dan menolak unsigned Bearer token', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const auth = createAuth(env);

    // Pastikan plugin bearer memiliki before-hook untuk menerjemahkan Authorization: Bearer -> Cookie
    const bearerPlugin = (auth.options.plugins ?? []).find(
      (p) => p.id === 'bearer',
    );
    expect(bearerPlugin).toBeDefined();
    expect(bearerPlugin?.hooks?.before?.length).toBeGreaterThan(0);
    expect(bearerPlugin?.hooks?.after?.length).toBeGreaterThan(0);

    // Kirim Bearer token palsu tanpa tanda tangan HMAC -> harus ditolak / tidak menghasilkan sesi
    const unsignedReq = new Request(
      'https://api.jelajahriau.web.id/api/auth/get-session',
      {
        headers: { Authorization: 'Bearer unsigned_fake_token_without_dot' },
      },
    );
    const res = await auth.handler(unsignedReq);
    const body = await res.text();
    expect(body === 'null' || !body.includes('"user"')).toBe(true);
  });

  it('Isolasi data antar-user: favorit & profil User A tidak pernah bocor ke User B', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const tokenMap = new Map<string, AuthenticatedUser>([
      ['Bearer signed_token_user_a', userA],
      ['Bearer signed_token_user_b', userB],
    ]);

    const app = createApp({
      resolveSession: async (req) => {
        const authHeader = req.headers.get('authorization') ?? '';
        return tokenMap.get(authHeader) ?? null;
      },
    });

    // User A menyimpan favorit [1, 4] dan nama "Ardhy A"
    await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      {
        method: 'PUT',
        headers: {
          Authorization: 'Bearer signed_token_user_a',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ favoriteIds: [1, 4], mode: 'replace' }),
      },
      env,
    );
    await app.request(
      'https://api.jelajahriau.web.id/api/profile',
      {
        method: 'PUT',
        headers: {
          Authorization: 'Bearer signed_token_user_a',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ displayName: 'Ardhy A' }),
      },
      env,
    );

    // User B melihat favorit kosong & nama miliknya sendiri (bukan milik User A)
    const favBInitial = await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      { headers: { Authorization: 'Bearer signed_token_user_b' } },
      env,
    );
    expect(await favBInitial.json()).toEqual({ favoriteIds: [] });

    const profB = await app.request(
      'https://api.jelajahriau.web.id/api/profile',
      { headers: { Authorization: 'Bearer signed_token_user_b' } },
      env,
    );
    expect(((await profB.json()) as { displayName: string }).displayName).toBe(
      'Penjelajah B',
    );

    // User B menyimpan [9, 12] -> data User A tetap [1, 4]
    await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      {
        method: 'PUT',
        headers: {
          Authorization: 'Bearer signed_token_user_b',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ favoriteIds: [9, 12], mode: 'replace' }),
      },
      env,
    );

    const favAAfter = await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      { headers: { Authorization: 'Bearer signed_token_user_a' } },
      env,
    );
    expect(await favAAfter.json()).toEqual({ favoriteIds: [1, 4] });

    // Token yang sudah dicabut / logout langsung ditolak 401
    tokenMap.delete('Bearer signed_token_user_a');
    const revokedRes = await app.request(
      'https://api.jelajahriau.web.id/api/favorites',
      { headers: { Authorization: 'Bearer signed_token_user_a' } },
      env,
    );
    expect(revokedRes.status).toBe(401);
  });

  it('Rate limiting menolak lonjakan permintaan pada endpoint auth dengan HTTP 429 & Retry-After', async () => {
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const limiter = new InMemoryRateLimiter();
    const app = createApp({
      rateLimiter: limiter,
      generateMobileOtt: async () => 'ott_test',
    });

    for (let i = 0; i < 25; i++) {
      const r = await app.request(
        'https://api.jelajahriau.web.id/api/auth/mobile/complete',
        { headers: { 'cf-connecting-ip': '203.0.113.10' } },
        env,
      );
      expect(r.status).toBe(302);
    }

    const blocked = await app.request(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
      { headers: { 'cf-connecting-ip': '203.0.113.10' } },
      env,
    );
    expect(blocked.status).toBe(429);
    expect(blocked.headers.get('retry-after')).toBeTruthy();
  });

  it('parseAndValidateFavoriteIds & /api/weather tetap ketat', async () => {
    expect(parseAndValidateFavoriteIds([4, 1, 4, 12])).toEqual([1, 4, 12]);
    expect(parseAndValidateFavoriteIds([0])).toBeNull();
    expect(parseAndValidateFavoriteIds([13])).toBeNull();

    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp({
      fetchImpl: (async () =>
        new Response(
          JSON.stringify({
            main: { temp: 31.2, humidity: 72 },
            weather: [{ description: 'cerah', icon: '01d' }],
            wind: { speed: 2.3 },
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        )) as typeof fetch,
    });

    const outOfBounds = await app.request(
      'https://api.jelajahriau.web.id/api/weather?lat=35.6762&lon=139.6503',
      {},
      env,
    );
    expect(outOfBounds.status).toBe(400);

    const siakRes = await app.request(
      'https://api.jelajahriau.web.id/api/weather?lat=0.8000&lon=102.0500',
      {},
      env,
    );
    expect(siakRes.status).toBe(200);
    expect(siakRes.headers.get('cache-control')).toContain('max-age=600');
    expect(await siakRes.text()).not.toContain('super-secret-owm-key');
  });

  it('Validasi /api/weather menerima seluruh 12 kabupaten/kota Provinsi Riau dan menolak koordinat di luar Riau serta parameter kosong', async () => {
    // 12 koordinat resmi dari lib/data/kab_kota_data.dart
    const riau12 = [
      { id: 1, nama: 'Pekanbaru', lat: 0.5071, lon: 101.4478 },
      { id: 2, nama: 'Dumai', lat: 1.6667, lon: 101.45 },
      { id: 3, nama: 'Bengkalis', lat: 1.47, lon: 102.1 },
      { id: 4, nama: 'Siak', lat: 0.8, lon: 102.05 },
      { id: 5, nama: 'Kampar', lat: 0.35, lon: 101.03 },
      { id: 6, nama: 'Pelalawan', lat: 0.4, lon: 101.85 },
      { id: 7, nama: 'Rokan Hilir', lat: 2.15, lon: 100.81 },
      { id: 8, nama: 'Rokan Hulu', lat: 0.87, lon: 100.26 },
      { id: 9, nama: 'Kuantan Singingi', lat: -0.53, lon: 101.55 },
      { id: 10, nama: 'Indragiri Hulu', lat: -0.38, lon: 102.55 },
      { id: 11, nama: 'Indragiri Hilir', lat: -0.33, lon: 103.15 },
      { id: 12, nama: 'Kepulauan Meranti', lat: 1.01, lon: 102.71 },
    ];

    const forwardedCoords: Array<{ lat: string | null; lon: string | null }> = [];
    const mock = createMockD1();
    const env = buildTestEnv(mock.db);
    const app = createApp({
      fetchImpl: (async (input) => {
        const u = new URL(String(input));
        forwardedCoords.push({
          lat: u.searchParams.get('lat'),
          lon: u.searchParams.get('lon'),
        });
        return new Response(
          JSON.stringify({
            coord: {
              lat: Number(u.searchParams.get('lat')),
              lon: Number(u.searchParams.get('lon')),
            },
            main: { temp: 30.0, humidity: 78 },
            weather: [{ description: 'cerah berawan', icon: '02d' }],
            wind: { speed: 2.1 },
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        );
      }) as typeof fetch,
    });

    // Pastikan seluruh 12 kab/kota diterima & diteruskan dengan koordinat eksak (toFixed(4))
    for (const region of riau12) {
      expect(isWithinRiauGeometry(region.lat, region.lon)).toBe(true);
      const res = await app.request(
        `https://api.jelajahriau.web.id/api/weather?lat=${region.lat}&lon=${region.lon}`,
        {},
        env,
      );
      expect(res.status, `Gagal pada ${region.nama}`).toBe(200);
    }

    expect(forwardedCoords).toHaveLength(12);
    for (let i = 0; i < riau12.length; i++) {
      const forwarded = forwardedCoords[i];
      const expected = riau12[i];
      expect(forwarded).toBeDefined();
      expect(expected).toBeDefined();
      expect(forwarded?.lat).toBe(expected?.lat.toFixed(4));
      expect(forwarded?.lon).toBe(expected?.lon.toFixed(4));
    }

    // Pastikan koordinat uji Bengkalis (1.4748, 102.1043) & titik tepat di garis batas diterima
    const bengkalisProbe = await app.request(
      'https://api.jelajahriau.web.id/api/weather?lat=1.4748&lon=102.1043',
      {},
      env,
    );
    expect(bengkalisProbe.status).toBe(200);

    const [boundaryLon, boundaryLat] = getSampleBoundaryVertex();
    const onBoundaryRes = await app.request(
      `https://api.jelajahriau.web.id/api/weather?lat=${boundaryLat}&lon=${boundaryLon}`,
      {},
      env,
    );
    expect(onBoundaryRes.status).toBe(200);

    // Koordinat di luar poligon Provinsi Riau (termasuk yang dulu lolos bounding box) WAJIB ditolak 400
    const outsideTargets = [
      { label: 'Batam (Kepri)', lat: '1.0456', lon: '104.0305' },
      { label: 'Singapura', lat: '1.3521', lon: '103.8198' },
      { label: 'Jambi', lat: '-1.6101', lon: '103.6131' },
      { label: 'Medan', lat: '3.5952', lon: '98.6722' },
      { label: 'Jakarta', lat: '-6.2088', lon: '106.8456' },
      { label: 'Tokyo', lat: '35.6762', lon: '139.6503' },
      { label: 'Padang (Sumbar — di dalam bbox lama)', lat: '-0.9471', lon: '100.4172' },
      { label: 'Bukittinggi (Sumbar — di dalam bbox lama)', lat: '-0.3056', lon: '100.3692' },
      { label: 'Selat Malaka (laut lepas — di dalam bbox lama)', lat: '2.2000', lon: '102.2000' },
      { label: 'Koordinat lat di luar rentang bumi', lat: '95.0', lon: '101.4' },
    ];
    for (const target of outsideTargets) {
      const res = await app.request(
        `https://api.jelajahriau.web.id/api/weather?lat=${target.lat}&lon=${target.lon}`,
        {},
        env,
      );
      expect(res.status, `Seharusnya menolak ${target.label}`).toBe(400);
    }

    // Parameter kosong atau non-numerik WAJIB ditolak 400 (mencegah bug Number("") === 0)
    expect(parseCoordinateParam('')).toBeNull();
    expect(parseCoordinateParam('   ')).toBeNull();
    expect(parseCoordinateParam('abc')).toBeNull();

    const emptyLat = await app.request(
      'https://api.jelajahriau.web.id/api/weather?lat=&lon=101.4478',
      {},
      env,
    );
    expect(emptyLat.status).toBe(400);

    const missingParams = await app.request(
      'https://api.jelajahriau.web.id/api/weather',
      {},
      env,
    );
    expect(missingParams.status).toBe(400);
  });
});
