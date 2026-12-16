// backend/src/routes/sync.ts
// Endpoint terautentikasi untuk sinkronisasi profil & daftar favorit (ID 1..12) di Cloudflare D1.

import { Hono } from 'hono';

import type { AppBindings, AuthenticatedUser } from '../env';

export type SessionResolver = (
  request: Request,
  env: AppBindings,
) => Promise<AuthenticatedUser | null>;

const MIN_KAB_KOTA_ID = 1;
const MAX_KAB_KOTA_ID = 12;

export function parseAndValidateFavoriteIds(raw: unknown): number[] | null {
  if (!Array.isArray(raw) || raw.length > MAX_KAB_KOTA_ID) {
    return null;
  }
  const unique = new Set<number>();
  for (const item of raw) {
    if (
      typeof item !== 'number' ||
      !Number.isInteger(item) ||
      item < MIN_KAB_KOTA_ID ||
      item > MAX_KAB_KOTA_ID
    ) {
      return null;
    }
    unique.add(item);
  }
  return Array.from(unique).sort((a, b) => a - b);
}

export function createSyncRoutes(resolveSession: SessionResolver) {
  const routes = new Hono<{ Bindings: AppBindings }>();

  // GET /api/profile — membaca profil tersimpan user aktif
  routes.get('/profile', async (c) => {
    const user = await resolveSession(c.req.raw, c.env);
    if (!user) {
      return c.json({ error: 'Sesi tidak valid atau belum masuk.' }, 401);
    }

    const row = await c.env.DB.prepare(
      'SELECT display_name, updated_at FROM user_profiles WHERE user_id = ? LIMIT 1',
    )
      .bind(user.id)
      .first<{ display_name: string; updated_at: number }>();

    return c.json({
      userId: user.id,
      email: user.email,
      displayName: row?.display_name ?? user.name,
      emailVerified: user.emailVerified,
      updatedAt: row?.updated_at ?? null,
    });
  });

  // PUT /api/profile — memperbarui nama tampilan user aktif
  routes.put('/profile', async (c) => {
    const user = await resolveSession(c.req.raw, c.env);
    if (!user) {
      return c.json({ error: 'Sesi tidak valid atau belum masuk.' }, 401);
    }

    let body: { displayName?: unknown };
    try {
      body = await c.req.json();
    } catch {
      return c.json({ error: 'Format JSON tidak valid.' }, 400);
    }

    const displayName =
      typeof body.displayName === 'string' ? body.displayName.trim() : '';
    if (displayName.length < 3 || displayName.length > 80) {
      return c.json(
        { error: 'Nama tampilan harus terdiri dari 3 hingga 80 karakter.' },
        400,
      );
    }

    const now = Date.now();
    await c.env.DB.prepare(
      `INSERT INTO user_profiles (user_id, display_name, updated_at)
       VALUES (?, ?, ?)
       ON CONFLICT(user_id) DO UPDATE SET
         display_name = excluded.display_name,
         updated_at = excluded.updated_at`,
    )
      .bind(user.id, displayName, now)
      .run();

    await c.env.DB.prepare(
      'UPDATE user SET name = ?, updatedAt = ? WHERE id = ?',
    )
      .bind(displayName, new Date(now).toISOString(), user.id)
      .run();

    return c.json({
      userId: user.id,
      email: user.email,
      displayName,
      updatedAt: now,
    });
  });

  // GET /api/favorites — membaca seluruh ID kabupaten/kota favorit user aktif
  routes.get('/favorites', async (c) => {
    const user = await resolveSession(c.req.raw, c.env);
    if (!user) {
      return c.json({ error: 'Sesi tidak valid atau belum masuk.' }, 401);
    }

    const result = await c.env.DB.prepare(
      'SELECT kab_kota_id FROM user_favorites WHERE user_id = ? ORDER BY kab_kota_id ASC',
    )
      .bind(user.id)
      .all<{ kab_kota_id: number }>();

    const favoriteIds = (result.results ?? []).map((row) => row.kab_kota_id);
    return c.json({ favoriteIds });
  });

  // PUT /api/favorites — menyinkronkan daftar favorit (mode: 'merge' | 'replace')
  routes.put('/favorites', async (c) => {
    const user = await resolveSession(c.req.raw, c.env);
    if (!user) {
      return c.json({ error: 'Sesi tidak valid atau belum masuk.' }, 401);
    }

    let body: { favoriteIds?: unknown; mode?: unknown };
    try {
      body = await c.req.json();
    } catch {
      return c.json({ error: 'Format JSON tidak valid.' }, 400);
    }

    const validatedIds = parseAndValidateFavoriteIds(body.favoriteIds);
    if (!validatedIds) {
      return c.json(
        {
          error:
            'Daftar favorit harus berupa array bilangan bulat valid antara 1 hingga 12.',
        },
        400,
      );
    }

    const mode = body.mode === 'merge' ? 'merge' : 'replace';
    const now = Date.now();

    if (mode === 'replace') {
      const statements: D1PreparedStatement[] = [
        c.env.DB.prepare('DELETE FROM user_favorites WHERE user_id = ?').bind(
          user.id,
        ),
        ...validatedIds.map((id) =>
          c.env.DB.prepare(
            'INSERT OR IGNORE INTO user_favorites (user_id, kab_kota_id, created_at) VALUES (?, ?, ?)',
          ).bind(user.id, id, now),
        ),
      ];
      await c.env.DB.batch(statements);
      return c.json({ favoriteIds: validatedIds, mode });
    }

    // Mode 'merge': gabungkan favorit offline dengan favorit server tanpa menghapus data server.
    if (validatedIds.length > 0) {
      const insertStatements = validatedIds.map((id) =>
        c.env.DB.prepare(
          'INSERT OR IGNORE INTO user_favorites (user_id, kab_kota_id, created_at) VALUES (?, ?, ?)',
        ).bind(user.id, id, now),
      );
      await c.env.DB.batch(insertStatements);
    }

    const merged = await c.env.DB.prepare(
      'SELECT kab_kota_id FROM user_favorites WHERE user_id = ? ORDER BY kab_kota_id ASC',
    )
      .bind(user.id)
      .all<{ kab_kota_id: number }>();

    const favoriteIds = (merged.results ?? []).map((row) => row.kab_kota_id);
    return c.json({ favoriteIds, mode });
  });

  return routes;
}
