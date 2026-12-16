// backend/test/auth-hardening.test.ts
// Pengujian hardening Better Auth untuk alur verifikasi email, fallback callbackURL,
// penanganan kegagalan Resend (mock), rate limiting resend, dan anti-enumerasi akun.

import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync, type SQLInputValue } from 'node:sqlite';
import { describe, expect, it, vi } from 'vitest';

import {
  buildDefaultAppCallbackUrl,
  normalizeVerificationLinkUrl,
  resolveSafeVerificationCallbackUrl,
} from '../src/auth';
import type { AppBindings } from '../src/env';
import { createApp } from '../src/index';
import { InMemoryRateLimiter } from '../src/middleware/rate-limit';

const MIGRATION_PATH = path.resolve(__dirname, '../migrations/0001_init.sql');

function createSqliteD1() {
  const sqlite = new DatabaseSync(':memory:');
  sqlite.exec(fs.readFileSync(MIGRATION_PATH, 'utf8'));

  const db = {
    sqlite,
    prepare(sql: string) {
      let bindings: SQLInputValue[] = [];
      const stmt = {
        bind(...vals: unknown[]) {
          bindings = vals.map((v) =>
            typeof v === 'boolean' ? (v ? 1 : 0) : ((v ?? null) as SQLInputValue),
          );
          return stmt;
        },
        async first<T = unknown>() {
          const row = sqlite.prepare(sql).get(...bindings);
          return (row ?? null) as T | null;
        },
        async all<T = unknown>() {
          const rows = sqlite.prepare(sql).all(...bindings);
          return { results: rows as T[], success: true, meta: {} };
        },
        async run() {
          const info = sqlite.prepare(sql).run(...bindings);
          return { success: true, meta: { changes: Number(info.changes) } };
        },
        async raw() {
          return [];
        },
      };
      return stmt;
    },
    async batch(stmts: Array<{ all: () => Promise<unknown> }>) {
      const results = [];
      for (const s of stmts) {
        results.push(await s.all());
      }
      return results;
    },
    async exec(sql: string) {
      sqlite.exec(sql);
      return { count: 1, duration: 0 };
    },
  };
  return db;
}

interface CapturedEmail {
  from: string;
  to: string[];
  subject: string;
  html: string;
  verifyUrl: string | null;
}

function createHarness(options: {
  resendStatus?: number;
  resendNetworkError?: boolean;
  resendApiKey?: string;
  googleClientId?: string;
  googleClientSecret?: string;
} = {}) {
  const d1 = createSqliteD1();
  const capturedEmails: CapturedEmail[] = [];
  let resendStatus = options.resendStatus ?? 200;
  let resendNetworkError = options.resendNetworkError ?? false;

  const mockFetch: typeof fetch = async (input, init) => {
    const url =
      typeof input === 'string'
        ? input
        : input instanceof URL
          ? input.toString()
          : input.url;

    if (url === 'https://oauth2.googleapis.com/token') {
      return new Response(
        JSON.stringify({
          access_token: 'mock_google_access_token',
          token_type: 'Bearer',
          expires_in: 3600,
          scope: 'openid email profile',
        }),
        { status: 200, headers: { 'Content-Type': 'application/json' } },
      );
    }

    if (url.startsWith('https://openidconnect.googleapis.com/v1/userinfo') ||
        url.startsWith('https://www.googleapis.com/oauth2/')) {
      return new Response(
        JSON.stringify({
          sub: 'google_uid_android_123',
          email: 'android.oauth@example.com',
          email_verified: true,
          name: 'Penjelajah Android',
          picture: 'https://example.com/avatar.png',
        }),
        { status: 200, headers: { 'Content-Type': 'application/json' } },
      );
    }

    if (url === 'https://api.resend.com/emails') {
      const parsed = JSON.parse(String(init?.body ?? '{}')) as {
        from: string;
        to: string[];
        subject: string;
        html: string;
      };
      const match = parsed.html.match(/href="([^"]+)"/);
      const decodedUrl = match?.[1] ? match[1].replaceAll('&amp;', '&') : null;
      capturedEmails.push({
        from: parsed.from,
        to: parsed.to,
        subject: parsed.subject,
        html: parsed.html,
        verifyUrl: decodedUrl,
      });

      if (resendNetworkError) {
        throw new TypeError('fetch failed: upstream unreachable');
      }
      if (resendStatus >= 400) {
        return new Response(
          JSON.stringify({
            statusCode: resendStatus,
            message: 'The jelajahriau.web.id domain is not verified.',
          }),
          { status: resendStatus, headers: { 'Content-Type': 'application/json' } },
        );
      }
      return new Response(JSON.stringify({ id: 'mock_email_001' }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    throw new Error(`Unexpected external fetch in test: ${url}`);
  };

  const limiter = new InMemoryRateLimiter();
  const app = createApp({ fetchImpl: mockFetch, rateLimiter: limiter });
  const env: AppBindings = {
    DB: d1 as unknown as D1Database,
    APP_ORIGIN: 'https://jelajahriau.web.id',
    API_BASE_URL: 'https://api.jelajahriau.web.id',
    EMAIL_FROM: 'Jelajah Riau <noreply@jelajahriau.web.id>',
    BETTER_AUTH_SECRET: 'hardening-test-secret-minimum-32-chars-ok',
    RESEND_API_KEY:
      options.resendApiKey !== undefined
        ? options.resendApiKey
        : 're_test_mock_secret_never_leak',
    GOOGLE_CLIENT_ID: options.googleClientId,
    GOOGLE_CLIENT_SECRET: options.googleClientSecret,
  };

  async function request(
    method: string,
    reqPath: string,
    body?: unknown,
    extraHeaders: Record<string, string> = {},
  ) {
    const headers: Record<string, string> = {
      Origin: 'https://jelajahriau.web.id',
      Accept: 'application/json',
      'cf-connecting-ip': '203.0.113.10',
      ...extraHeaders,
    };
    if (body !== undefined) {
      headers['Content-Type'] = 'application/json';
    }
    const res = await app.fetch(
      new Request(`https://api.jelajahriau.web.id${reqPath}`, {
        method,
        headers,
        body:
          body === undefined
            ? undefined
            : typeof body === 'string'
              ? body
              : JSON.stringify(body),
      }),
      env,
    );
    const text = await res.text();
    let json: Record<string, unknown> | null = null;
    try {
      json = JSON.parse(text) as Record<string, unknown>;
    } catch {
      json = null;
    }
    return {
      status: res.status,
      headers: res.headers,
      text,
      json,
    };
  }

  return {
    d1,
    env,
    limiter,
    capturedEmails,
    request,
    setResendStatus(status: number) {
      resendStatus = status;
      resendNetworkError = false;
    },
    setResendNetworkError(enabled: boolean) {
      resendNetworkError = enabled;
    },
  };
}

function readSetCookies(headers: Headers): string[] {
  const h = headers as Headers & { getSetCookie?: () => string[] };
  if (typeof h.getSetCookie === 'function') {
    return h.getSetCookie().filter(Boolean);
  }
  const single = headers.get('set-cookie');
  return single ? [single] : [];
}

describe('Hardening Better Auth — Callback URL, Kegagalan Resend & Resend Verification', () => {
  it('1. Helper callbackURL: fallback aman ke env.APP_ORIGIN untuk kosong/undefined/"/" dan tolak open redirect', () => {
    const env = createHarness().env;

    expect(buildDefaultAppCallbackUrl(env)).toBe('https://jelajahriau.web.id/');
    expect(resolveSafeVerificationCallbackUrl(undefined, env)).toBe(
      'https://jelajahriau.web.id/',
    );
    expect(resolveSafeVerificationCallbackUrl('', env)).toBe(
      'https://jelajahriau.web.id/',
    );
    expect(resolveSafeVerificationCallbackUrl('/', env)).toBe(
      'https://jelajahriau.web.id/',
    );
    expect(resolveSafeVerificationCallbackUrl('/login', env)).toBe(
      'https://jelajahriau.web.id/login',
    );
    expect(
      resolveSafeVerificationCallbackUrl('https://jelajahriau.web.id/', env),
    ).toBe('https://jelajahriau.web.id/');

    // Tolak open redirect / skema berbahaya
    expect(
      resolveSafeVerificationCallbackUrl('https://evil.example.com/phish', env),
    ).toBeNull();
    expect(resolveSafeVerificationCallbackUrl('//evil.example.com', env)).toBeNull();
    expect(resolveSafeVerificationCallbackUrl('javascript:alert(1)', env)).toBeNull();

    // Normalisasi URL verifikasi yang berisi callbackURL=/
    const normalized = normalizeVerificationLinkUrl(
      'https://api.jelajahriau.web.id/api/auth/verify-email?token=abc123&callbackURL=%2F',
      env,
    );
    const parsed = new URL(normalized);
    expect(parsed.searchParams.get('callbackURL')).toBe(
      'https://jelajahriau.web.id/',
    );
    expect(parsed.searchParams.get('token')).toBe('abc123');
  });

  it('2. Sign-up tanpa callbackURL dan dengan callbackURL "/" otomatis fallback ke APP_ORIGIN, serta klik verifikasi redirect ke APP_ORIGIN (bukan 404 API)', async () => {
    const h = createHarness();

    // A. Tanpa callbackURL
    const r1 = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Penjelajah Satu',
      email: 'satu@example.com',
      password: 'PasswordAman123!',
    });
    expect(r1.status).toBe(200);
    expect(h.capturedEmails).toHaveLength(1);
    const verify1 = new URL(h.capturedEmails[0]!.verifyUrl!);
    expect(verify1.pathname).toBe('/api/auth/verify-email');
    expect(verify1.searchParams.get('callbackURL')).toBe(
      'https://jelajahriau.web.id/',
    );

    // B. Dengan callbackURL "/"
    const r2 = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Penjelajah Dua',
      email: 'dua@example.com',
      password: 'PasswordAman123!',
      callbackURL: '/',
    });
    expect(r2.status).toBe(200);
    expect(h.capturedEmails).toHaveLength(2);
    const verify2 = new URL(h.capturedEmails[1]!.verifyUrl!);
    expect(verify2.searchParams.get('callbackURL')).toBe(
      'https://jelajahriau.web.id/',
    );

    // C. Klik tautan verifikasi -> 302 ke https://jelajahriau.web.id/ + Set-Cookie aktif
    const clickRes = await h.request('GET', `${verify1.pathname}${verify1.search}`);
    expect(clickRes.status).toBe(302);
    expect(clickRes.headers.get('location')).toBe('https://jelajahriau.web.id/');
    expect(clickRes.headers.get('set-cookie')).toBeTruthy();

    // D. Login setelah terverifikasi berhasil 200
    const loginRes = await h.request('POST', '/api/auth/sign-in/email', {
      email: 'satu@example.com',
      password: 'PasswordAman123!',
    });
    expect(loginRes.status).toBe(200);
  });

  it('3. Sign-up dan verify-email menolak open redirect callbackURL asing (HTTP 400) serta legacy verify-email callbackURL="/" fallback aman', async () => {
    const h = createHarness();

    const evilSignUp = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Evil Redirect',
      email: 'evil@example.com',
      password: 'PasswordAman123!',
      callbackURL: 'https://evil.example.com/steal',
    });
    expect(evilSignUp.status).toBe(400);
    expect(evilSignUp.json?.code).toBe('INVALID_CALLBACK_URL');
    expect(h.capturedEmails).toHaveLength(0);

    const evilVerify = await h.request(
      'GET',
      '/api/auth/verify-email?token=bad_token&callbackURL=https://evil.example.com/',
    );
    expect(evilVerify.status).toBe(400);
    expect(evilVerify.json?.code).toBe('INVALID_CALLBACK_URL');

    // Legacy link dengan callbackURL=/ & token tidak valid diarahkan ke APP_ORIGIN?error=INVALID_TOKEN
    const legacyInvalid = await h.request(
      'GET',
      '/api/auth/verify-email?token=expired_token_xyz&callbackURL=/',
    );
    expect(legacyInvalid.status).toBe(302);
    expect(legacyInvalid.headers.get('location')).toBe(
      'https://jelajahriau.web.id/?error=INVALID_TOKEN',
    );
  });

  it('4. Kegagalan Resend (HTTP 403 domain belum diverifikasi atau network error) saat sign-up TIDAK mengembalikan HTTP 200 diam-diam dan tidak membocorkan secret', async () => {
    const h = createHarness({ resendStatus: 403 });

    const r403 = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Gagal Resend 403',
      email: 'gagal403@example.com',
      password: 'PasswordAman123!',
    });
    expect(r403.status).toBe(503);
    expect(r403.json?.code).toBe('EMAIL_DELIVERY_FAILED');
    expect(r403.text).not.toContain('re_test_mock_secret');
    expect(r403.text).not.toContain('domain is not verified');
    expect(r403.text).not.toContain('resend.com');

    // Uji kegagalan jaringan (network exception)
    h.setResendNetworkError(true);
    const rNet = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Gagal Jaringan',
      email: 'gagalnet@example.com',
      password: 'PasswordAman123!',
    });
    expect(rNet.status).toBe(503);
    expect(rNet.json?.code).toBe('EMAIL_DELIVERY_FAILED');
    expect(rNet.text).not.toContain('upstream unreachable');
  });

  it('5. Endpoint /api/auth/send-verification-email: validasi input, anti-enumerasi, fallback callbackURL, dan penanganan gagal Resend', async () => {
    const h = createHarness();

    // Validasi JSON rusak
    const badJson = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      '{not-json',
    );
    expect(badJson.status).toBe(400);

    // Validasi format email
    const badEmail = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'bukan-email' },
    );
    expect(badEmail.status).toBe(400);
    expect(badEmail.json?.code).toBe('INVALID_EMAIL');

    // Validasi open redirect callbackURL
    const badCb = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      {
        email: 'uji@example.com',
        callbackURL: 'https://evil.example.com',
      },
    );
    expect(badCb.status).toBe(400);
    expect(badCb.json?.code).toBe('INVALID_CALLBACK_URL');

    // Email tidak terdaftar -> respons 200 generik (anti-enumerasi), 0 email terkirim
    const unknownRes = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'tidak.terdaftar@example.com' },
      { 'cf-connecting-ip': '203.0.113.21' },
    );
    expect(unknownRes.status).toBe(200);
    expect(unknownRes.json?.status).toBe(true);
    expect(h.capturedEmails).toHaveLength(0);

    // Daftarkan pengguna unverified, lalu kirim ulang dengan callbackURL "/"
    await h.request(
      'POST',
      '/api/auth/sign-up/email',
      {
        name: 'Resend User',
        email: 'resend.user@example.com',
        password: 'PasswordAman123!',
      },
      { 'cf-connecting-ip': '203.0.113.22' },
    );
    expect(h.capturedEmails).toHaveLength(1);

    const resendOk = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'resend.user@example.com', callbackURL: '/' },
      { 'cf-connecting-ip': '203.0.113.22' },
    );
    expect(resendOk.status).toBe(200);
    expect(resendOk.json?.status).toBe(true);
    expect(resendOk.json?.message).toBe(unknownRes.json?.message);
    expect(h.capturedEmails).toHaveLength(2);
    const resendUrl = new URL(h.capturedEmails[1]!.verifyUrl!);
    expect(resendUrl.searchParams.get('callbackURL')).toBe(
      'https://jelajahriau.web.id/',
    );

    // Simulasi Resend gagal (HTTP 500) saat resend -> HTTP 503 aman tanpa bocor detail
    h.setResendStatus(500);
    const resendFail = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      {
        email: 'resend.user@example.com',
        callbackURL: 'https://jelajahriau.web.id/',
      },
      { 'cf-connecting-ip': '203.0.113.23' },
    );
    expect(resendFail.status).toBe(503);
    expect(resendFail.json?.code).toBe('EMAIL_DELIVERY_FAILED');
    expect(resendFail.text).not.toContain('re_test_mock_secret');
    expect(resendFail.text).not.toContain('domain is not verified');
  });

  it('6. Rate limiting ketat pada /api/auth/send-verification-email (per-email maks 3 & per-IP maks 5 per 5 menit) serta guard layanan email nonaktif', async () => {
    // A. Rate limit per-email (3 diizinkan lintas IP, ke-4 ditolak 429)
    const h = createHarness();
    for (let i = 1; i <= 3; i++) {
      const res = await h.request(
        'POST',
        '/api/auth/send-verification-email',
        { email: 'limit.email@example.com' },
        { 'cf-connecting-ip': `198.51.100.${i}` },
      );
      expect(res.status).toBe(200);
    }
    const fourthEmail = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'limit.email@example.com' },
      { 'cf-connecting-ip': '198.51.100.99' },
    );
    expect(fourthEmail.status).toBe(429);
    expect(fourthEmail.json?.code).toBe('RATE_LIMITED');
    expect(fourthEmail.headers.get('retry-after')).toBeTruthy();

    // B. Rate limit per-IP (5 diizinkan lintas email, ke-6 ditolak 429)
    for (let i = 1; i <= 5; i++) {
      const res = await h.request(
        'POST',
        '/api/auth/send-verification-email',
        { email: `ip.user.${i}@example.com` },
        { 'cf-connecting-ip': '198.51.100.200' },
      );
      expect(res.status).toBe(200);
    }
    const sixthIp = await h.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'ip.user.6@example.com' },
      { 'cf-connecting-ip': '198.51.100.200' },
    );
    expect(sixthIp.status).toBe(429);
    expect(sixthIp.json?.code).toBe('RATE_LIMITED');

    // C. Jika RESEND_API_KEY kosong -> HTTP 503 EMAIL_SERVICE_UNAVAILABLE
    const hNoMail = createHarness({ resendApiKey: '' });
    const noMailRes = await hNoMail.request(
      'POST',
      '/api/auth/send-verification-email',
      { email: 'uji@example.com' },
    );
    expect(noMailRes.status).toBe(503);
    expect(noMailRes.json?.code).toBe('EMAIL_SERVICE_UNAVAILABLE');
  });

  it('7. Android Mobile OAuth Bridge: GET /api/auth/mobile/start/google meneruskan Set-Cookie state, mencegah state_mismatch, menghasilkan OTT deep link, sesi Bearer, dan logout', async () => {
    // A. Jika Google OAuth belum dikonfigurasi -> redirect aman ke deep link error
    const hNoGoogle = createHarness();
    const noGoogleRes = await hNoGoogle.request(
      'GET',
      '/api/auth/mobile/start/google',
    );
    expect(noGoogleRes.status).toBe(302);
    expect(noGoogleRes.headers.get('location')).toBe(
      'jelajahriau://auth/callback?error=oauth_not_configured',
    );

    // B. Dengan Google OAuth aktif -> 302 ke accounts.google.com + Set-Cookie __Secure-better-auth.state
    const h = createHarness({
      googleClientId: '1234567890-mock.apps.googleusercontent.com',
      googleClientSecret: 'GOCSPX-mock-client-secret',
    });

    const startRes = await h.request('GET', '/api/auth/mobile/start/google');
    expect(startRes.status).toBe(302);
    expect(startRes.headers.get('cache-control')).toBe('no-store');

    const googleAuthLocation = startRes.headers.get('location');
    expect(googleAuthLocation).toBeTruthy();
    const googleAuthUrl = new URL(googleAuthLocation!);
    expect(googleAuthUrl.origin).toBe('https://accounts.google.com');
    expect(googleAuthUrl.searchParams.get('redirect_uri')).toBe(
      'https://api.jelajahriau.web.id/api/auth/callback/google',
    );
    const oauthState = googleAuthUrl.searchParams.get('state');
    expect(oauthState).toBeTruthy();

    const startSetCookies = readSetCookies(startRes.headers);
    expect(startSetCookies.length).toBeGreaterThanOrEqual(1);
    const stateCookieRaw = startSetCookies.find((c: string) =>
      c.includes('better-auth.state='),
    );
    expect(stateCookieRaw).toBeTruthy();
    expect(stateCookieRaw).toContain('HttpOnly');
    expect(stateCookieRaw).toContain('Secure');
    expect(stateCookieRaw).toContain('Domain=.jelajahriau.web.id');

    // C. Tanpa state cookie (simulasi alur lama yang rusak) -> tetap ditolak state_mismatch (CSRF tetap aktif!)
    const noCookieCallback = await h.request(
      'GET',
      `/api/auth/callback/google?code=mock_code&state=${encodeURIComponent(oauthState!)}`,
    );
    expect(noCookieCallback.status).toBe(302);
    expect(noCookieCallback.headers.get('location')).toContain(
      'error=state_mismatch',
    );

    // D. Dengan state cookie dari /api/auth/mobile/start/google (browser Chrome Android) ->
    //    lulus validasi CSRF state, tukar token ke Google mock, buat sesi, dan redirect ke /api/auth/mobile/complete!
    const fakeIdPayload = Buffer.from(
      JSON.stringify({
        sub: 'google_uid_android_123',
        email: 'android.oauth@example.com',
        email_verified: true,
        name: 'Penjelajah Android',
        picture: 'https://example.com/avatar.png',
      }),
    ).toString('base64url');
    const fakeIdToken = `eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.${fakeIdPayload}.sig`;

    const origFetch = globalThis.fetch;
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockImplementation(async (input, init) => {
        const url =
          typeof input === 'string'
            ? input
            : input instanceof URL
              ? input.toString()
              : input.url;
        if (url === 'https://oauth2.googleapis.com/token') {
          return new Response(
            JSON.stringify({
              access_token: 'mock_google_access_token',
              id_token: fakeIdToken,
              token_type: 'Bearer',
              expires_in: 3600,
              scope: 'openid email profile',
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } },
          );
        }
        if (
          url.startsWith('https://openidconnect.googleapis.com/v1/userinfo') ||
          url.startsWith('https://www.googleapis.com/oauth2/')
        ) {
          return new Response(
            JSON.stringify({
              sub: 'google_uid_android_123',
              email: 'android.oauth@example.com',
              email_verified: true,
              name: 'Penjelajah Android',
              picture: 'https://example.com/avatar.png',
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } },
          );
        }
        return origFetch(input, init);
      });

    let cbRes: Awaited<ReturnType<typeof h.request>>;
    try {
      const stateCookiePair = stateCookieRaw!.split(';')[0]!;
      cbRes = await h.request(
        'GET',
        `/api/auth/callback/google?code=mock_code_ok&state=${encodeURIComponent(oauthState!)}`,
        undefined,
        { Cookie: stateCookiePair },
      );
    } finally {
      fetchSpy.mockRestore();
    }
    expect(cbRes.status).toBe(302);
    expect(cbRes.headers.get('location')).toBe(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
    );

    const sessionCookies = readSetCookies(cbRes.headers)
      .map((c: string) => c.split(';')[0]!)
      .filter((c: string) => !c.endsWith('='));
    expect(sessionCookies.length).toBeGreaterThanOrEqual(1);
    const cookieHeader = sessionCookies.join('; ');

    // E. Chrome mengikuti redirect ke /api/auth/mobile/complete -> 302 jelajahriau://auth/callback?ott=...
    const completeRes = await h.request(
      'GET',
      '/api/auth/mobile/complete',
      undefined,
      { Cookie: cookieHeader },
    );
    expect(completeRes.status).toBe(302);
    const deepLink = completeRes.headers.get('location');
    expect(deepLink).toBeTruthy();
    expect(deepLink!.startsWith('jelajahriau://auth/callback?ott=')).toBe(true);
    const ott = new URL(deepLink!).searchParams.get('ott')!;
    expect(ott.length).toBeGreaterThan(10);

    // F. Flutter Android menukar OTT -> HTTP 200 + header set-auth-token (signed bearer token)
    const verifyOttRes = await h.request(
      'POST',
      '/api/auth/one-time-token/verify',
      { token: ott },
    );
    expect(verifyOttRes.status).toBe(200);
    const signedBearer = verifyOttRes.headers.get('set-auth-token');
    expect(signedBearer).toBeTruthy();

    // G. Verifikasi persistensi sesi via GET /api/auth/get-session dengan Bearer token
    const getSessionRes = await h.request('GET', '/api/auth/get-session', undefined, {
      Authorization: `Bearer ${signedBearer}`,
    });
    expect(getSessionRes.status).toBe(200);
    const sessionUser = getSessionRes.json?.user as Record<string, unknown> | undefined;
    expect(sessionUser?.email).toBe('android.oauth@example.com');

    // H. Logout mencabut sesi Bearer sehingga get-session kembali null
    const signOutRes = await h.request('POST', '/api/auth/sign-out', {}, {
      Authorization: `Bearer ${signedBearer}`,
    });
    expect(signOutRes.status).toBe(200);
    const afterLogout = await h.request('GET', '/api/auth/get-session', undefined, {
      Authorization: `Bearer ${signedBearer}`,
    });
    expect(afterLogout.status).toBe(200);
    expect(afterLogout.text).toBe('null');
  });

  it('8. Web Google OAuth tetap berfungsi utuh (POST /api/auth/sign-in/social -> callback -> cookie sesi -> get-session -> sign-out) tanpa terpengaruh bridge Android', async () => {
    const h = createHarness({
      googleClientId: '1234567890-web.apps.googleusercontent.com',
      googleClientSecret: 'GOCSPX-mock-web-secret',
    });

    const initRes = await h.request('POST', '/api/auth/sign-in/social', {
      provider: 'google',
      callbackURL: 'https://jelajahriau.web.id/',
      disableRedirect: true,
    });
    expect(initRes.status).toBe(200);
    const authUrl = new URL(String(initRes.json?.url));
    expect(authUrl.origin).toBe('https://accounts.google.com');
    const oauthState = authUrl.searchParams.get('state')!;
    const stateCookieRaw = readSetCookies(initRes.headers).find((c) =>
      c.includes('better-auth.state='),
    )!;
    const stateCookiePair = stateCookieRaw.split(';')[0]!;

    const fakeIdPayload = Buffer.from(
      JSON.stringify({
        sub: 'google_uid_web_456',
        email: 'web.google@example.com',
        email_verified: true,
        name: 'Penjelajah Web',
      }),
    ).toString('base64url');
    const fakeIdToken = `eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.${fakeIdPayload}.sig`;

    const origFetch = globalThis.fetch;
    const fetchSpy = vi
      .spyOn(globalThis, 'fetch')
      .mockImplementation(async (input, init) => {
        const url =
          typeof input === 'string'
            ? input
            : input instanceof URL
              ? input.toString()
              : input.url;
        if (url === 'https://oauth2.googleapis.com/token') {
          return new Response(
            JSON.stringify({
              access_token: 'mock_web_google_access',
              id_token: fakeIdToken,
              token_type: 'Bearer',
              expires_in: 3600,
              scope: 'openid email profile',
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } },
          );
        }
        return origFetch(input, init);
      });

    let cbRes: Awaited<ReturnType<typeof h.request>>;
    try {
      cbRes = await h.request(
        'GET',
        `/api/auth/callback/google?code=mock_web_code&state=${encodeURIComponent(oauthState)}`,
        undefined,
        { Cookie: stateCookiePair },
      );
    } finally {
      fetchSpy.mockRestore();
    }

    expect(cbRes.status).toBe(302);
    expect(cbRes.headers.get('location')).toBe('https://jelajahriau.web.id/');

    const webCookies = readSetCookies(cbRes.headers)
      .map((c) => c.split(';')[0]!)
      .filter((c) => !c.endsWith('='))
      .join('; ');

    const sessRes = await h.request('GET', '/api/auth/get-session', undefined, {
      Cookie: webCookies,
    });
    expect(sessRes.status).toBe(200);
    expect((sessRes.json?.user as Record<string, unknown>)?.email).toBe(
      'web.google@example.com',
    );

    const outRes = await h.request('POST', '/api/auth/sign-out', {}, {
      Cookie: webCookies,
    });
    expect(outRes.status).toBe(200);
    const outCookies = readSetCookies(outRes.headers);
    expect(
      outCookies.some(
        (c) => c.includes('better-auth.session_token=') && c.includes('Max-Age=0'),
      ),
    ).toBe(true);
    expect(
      outCookies.some(
        (c) => c.includes('better-auth.session_data=') && c.includes('Max-Age=0'),
      ),
    ).toBe(true);

    // Verifikasi baris session di D1 benar-benar dihapus (memakai session_token tanpa cookieCache)
    const tokenOnlyCookie = readSetCookies(cbRes.headers)
      .map((c) => c.split(';')[0]!)
      .find((c) => c.includes('better-auth.session_token='))!;
    const afterOut = await h.request('GET', '/api/auth/get-session', undefined, {
      Cookie: tokenOnlyCookie,
    });
    expect(afterOut.status).toBe(200);
    expect(afterOut.text).toBe('null');
  });

  it('9. Akun lama & account linking: tanpa duplikasi email, akun terverifikasi tertaut ke Google, akun unverified dilindungi dari pre-hijacking, & akun Google tidak dapat diduplikasi via sign-up manual', async () => {
    const h = createHarness({
      googleClientId: '1234567890-link.apps.googleusercontent.com',
      googleClientSecret: 'GOCSPX-mock-link-secret',
    });

    async function completeGoogleSignIn(sub: string, email: string, name: string) {
      const startRes = await h.request('GET', '/api/auth/mobile/start/google');
      const authUrl = new URL(startRes.headers.get('location')!);
      const state = authUrl.searchParams.get('state')!;
      const cookiePair = readSetCookies(startRes.headers)
        .find((c) => c.includes('better-auth.state='))!
        .split(';')[0]!;
      const fakeIdPayload = Buffer.from(
        JSON.stringify({ sub, email, email_verified: true, name }),
      ).toString('base64url');
      const fakeIdToken = `eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.${fakeIdPayload}.sig`;

      const origFetch = globalThis.fetch;
      const spy = vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
        const url =
          typeof input === 'string'
            ? input
            : input instanceof URL
              ? input.toString()
              : input.url;
        if (url === 'https://oauth2.googleapis.com/token') {
          return new Response(
            JSON.stringify({
              access_token: 'mock_link_token',
              id_token: fakeIdToken,
              token_type: 'Bearer',
              expires_in: 3600,
              scope: 'openid email profile',
            }),
            { status: 200, headers: { 'Content-Type': 'application/json' } },
          );
        }
        return origFetch(input, init);
      });
      try {
        return await h.request(
          'GET',
          `/api/auth/callback/google?code=mock_link_code&state=${encodeURIComponent(state)}`,
          undefined,
          { Cookie: cookiePair },
        );
      } finally {
        spy.mockRestore();
      }
    }

    // A. Akun manual terverifikasi -> login Google dengan email sama menautkan ke user yang sama (0 duplikasi)
    await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Pengguna Lama',
      email: 'lama.verified@example.com',
      password: 'PasswordLama123!',
    });
    const verifyUrl = new URL(h.capturedEmails[0]!.verifyUrl!);
    await h.request('GET', `${verifyUrl.pathname}${verifyUrl.search}`);

    const linkRes = await completeGoogleSignIn(
      'google_sub_lama',
      'lama.verified@example.com',
      'Pengguna Lama Google',
    );
    expect(linkRes.status).toBe(302);
    expect(linkRes.headers.get('location')).toBe(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
    );
    const verifiedUsers = h.d1.sqlite
      .prepare('SELECT id FROM user WHERE email = ?')
      .all('lama.verified@example.com');
    expect(verifiedUsers).toHaveLength(1);

    // Login ulang dengan password lama masih tetap berfungsi
    const oldPwdLogin = await h.request('POST', '/api/auth/sign-in/email', {
      email: 'lama.verified@example.com',
      password: 'PasswordLama123!',
    });
    expect(oldPwdLogin.status).toBe(200);

    // B. Akun manual BELUM terverifikasi -> Google OAuth ditolak account_not_linked (mencegah pre-hijacking, 0 duplikasi)
    await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Belum Verifikasi',
      email: 'belum.verified@example.com',
      password: 'PasswordBelum123!',
    });
    const unverifiedLink = await completeGoogleSignIn(
      'google_sub_unverified',
      'belum.verified@example.com',
      'Belum Verifikasi',
    );
    expect(unverifiedLink.status).toBe(302);
    expect(unverifiedLink.headers.get('location')).toContain('account_not_linked');
    const unverifiedUsers = h.d1.sqlite
      .prepare('SELECT id FROM user WHERE email = ?')
      .all('belum.verified@example.com');
    expect(unverifiedUsers).toHaveLength(1);

    // C. Akun baru via Google -> login Google kedua kali tetap 1 user, dan sign-up manual ditolak 422
    const g1 = await completeGoogleSignIn(
      'google_sub_only',
      'hanya.google@example.com',
      'Hanya Google',
    );
    expect(g1.headers.get('location')).toBe(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
    );
    const g2 = await completeGoogleSignIn(
      'google_sub_only',
      'hanya.google@example.com',
      'Hanya Google',
    );
    expect(g2.headers.get('location')).toBe(
      'https://api.jelajahriau.web.id/api/auth/mobile/complete',
    );
    const googleUsers = h.d1.sqlite
      .prepare('SELECT id FROM user WHERE email = ?')
      .all('hanya.google@example.com');
    expect(googleUsers).toHaveLength(1);

    const dupManual = await h.request('POST', '/api/auth/sign-up/email', {
      name: 'Duplikat Manual',
      email: 'hanya.google@example.com',
      password: 'PasswordBaru123!',
    });
    // Dengan requireEmailVerification=true, Better Auth v1.7 mengembalikan respons generik
    // (token: null) untuk mencegah enumerasi akun TANPA membuat user/credential duplikat di D1.
    expect([200, 422]).toContain(dupManual.status);
    expect(dupManual.json?.token ?? null).toBeNull();
    const stillOne = h.d1.sqlite
      .prepare('SELECT id FROM user WHERE email = ?')
      .all('hanya.google@example.com');
    expect(stillOne).toHaveLength(1);
    const credentialAccounts = h.d1.sqlite
      .prepare(
        "SELECT a.id FROM account a JOIN user u ON u.id = a.userId WHERE u.email = ? AND a.providerId = 'credential'",
      )
      .all('hanya.google@example.com');
    expect(credentialAccounts).toHaveLength(0);
  });
});
