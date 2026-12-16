// backend/src/index.ts
// Entry point Cloudflare Worker untuk Jelajah Riau API (`api.jelajahriau.web.id`).

import { Hono } from 'hono';
import { cors } from 'hono/cors';

import {
  ANDROID_OAUTH_DEEP_LINK_BASE,
  buildAllowedOrigins,
  createAuth,
  isAllowedCallbackUrl,
  resolveSafeVerificationCallbackUrl,
  type VerificationEmailDeliveryResult,
} from './auth';
import type { AppBindings, AuthenticatedUser } from './env';
import {
  createRateLimitMiddleware,
  InMemoryRateLimiter,
} from './middleware/rate-limit';
import { createSyncRoutes, type SessionResolver } from './routes/sync';
import { createWeatherRoutes } from './routes/weather';

const EMAIL_FORMAT_REGEX = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;

function getClientIp(headers: Headers): string {
  return (
    headers.get('cf-connecting-ip') ||
    headers.get('x-forwarded-for')?.split(',')[0]?.trim() ||
    'unknown'
  );
}

function extractSetCookieHeaders(headers: Headers): string[] {
  const withGetSetCookie = headers as Headers & {
    getSetCookie?: () => string[];
  };
  if (typeof withGetSetCookie.getSetCookie === 'function') {
    return withGetSetCookie.getSetCookie().filter(Boolean);
  }
  const single = headers.get('set-cookie');
  return single ? [single] : [];
}

function buildJsonPostRequest(
  original: Request,
  bodyObj: Record<string, unknown>,
): Request {
  const headers = new Headers(original.headers);
  headers.set('content-type', 'application/json');
  headers.delete('content-length');
  return new Request(original.url, {
    method: 'POST',
    headers,
    body: JSON.stringify(bodyObj),
  });
}

async function defaultResolveSession(
  request: Request,
  env: AppBindings,
): Promise<AuthenticatedUser | null> {
  if (!env.BETTER_AUTH_SECRET?.trim()) {
    return null;
  }
  const auth = createAuth(env);
  const sessionResult = await auth.api.getSession({
    headers: request.headers,
  });

  if (!sessionResult?.user) {
    return null;
  }

  return {
    id: sessionResult.user.id,
    email: sessionResult.user.email,
    name: sessionResult.user.name,
    emailVerified: Boolean(sessionResult.user.emailVerified),
  };
}

export interface CreateAppOptions {
  resolveSession?: SessionResolver;
  fetchImpl?: typeof fetch;
  rateLimiter?: InMemoryRateLimiter;
  generateMobileOtt?: (
    request: Request,
    env: AppBindings,
  ) => Promise<string | null>;
}

export function createApp(options: CreateAppOptions = {}) {
  const app = new Hono<{ Bindings: AppBindings }>();
  const limiter = options.rateLimiter ?? new InMemoryRateLimiter();

  // Header keamanan dasar & CORS ketat untuk seluruh rute `/api/*`
  app.use('/api/*', async (c, next) => {
    const allowedOrigins = new Set(buildAllowedOrigins(c.env));

    const corsMiddleware = cors({
      origin: (origin) => (allowedOrigins.has(origin) ? origin : null),
      allowHeaders: ['Content-Type', 'Authorization'],
      exposeHeaders: ['set-auth-token'],
      allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
      credentials: true,
      maxAge: 86400,
    });

    const response = await corsMiddleware(c, next);
    c.header('X-Content-Type-Options', 'nosniff');
    c.header('X-Frame-Options', 'DENY');
    c.header('Referrer-Policy', 'strict-origin-when-cross-origin');
    c.header('Vary', 'Origin');
    return response;
  });

  // Rate limiting per kelompok endpoint
  app.use(
    '/api/auth/*',
    createRateLimitMiddleware(limiter, {
      bucket: 'auth',
      maxRequests: 25,
      windowMs: 60_000,
    }),
  );
  app.use(
    '/api/weather',
    createRateLimitMiddleware(limiter, {
      bucket: 'weather',
      maxRequests: 60,
      windowMs: 60_000,
    }),
  );
  app.use(
    '/api/profile',
    createRateLimitMiddleware(limiter, {
      bucket: 'sync',
      maxRequests: 60,
      windowMs: 60_000,
    }),
  );
  app.use(
    '/api/favorites',
    createRateLimitMiddleware(limiter, {
      bucket: 'sync',
      maxRequests: 60,
      windowMs: 60_000,
    }),
  );

  // Healthcheck publik (tanpa membocorkan secret/env sensitif)
  app.get('/api/health', (c) => {
    return c.json({
      service: 'jelajah-riau-api',
      status: 'ok',
      authProviders: {
        emailPassword: true,
        authSecretConfigured: Boolean(c.env.BETTER_AUTH_SECRET?.trim()),
        googleOAuthConfigured: Boolean(
          c.env.GOOGLE_CLIENT_ID?.trim() && c.env.GOOGLE_CLIENT_SECRET?.trim(),
        ),
        emailVerificationConfigured: Boolean(c.env.RESEND_API_KEY?.trim()),
        bearerPluginEnabled: true,
        oneTimeTokenEnabled: true,
      },
      weatherProxyConfigured: Boolean(c.env.OWM_API_KEY?.trim()),
    });
  });

  // Bridge inisiasi Google OAuth untuk Android:
  // Dibuka langsung di Android Chrome (bukan melalui Dart IOClient) agar cookie
  // `__Secure-better-auth.state` tersimpan di cookie jar browser sebelum redirect
  // ke Google. Saat Google redirect kembali ke `/api/auth/callback/google`, Chrome
  // mengirim cookie state tersebut sehingga proteksi CSRF Better Auth lulus penuh
  // tanpa perlu menonaktifkan `skipStateCookieCheck`.
  app.get('/api/auth/mobile/start/google', async (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }

    const hasGoogle = Boolean(
      c.env.GOOGLE_CLIENT_ID?.trim() && c.env.GOOGLE_CLIENT_SECRET?.trim(),
    );
    if (!hasGoogle) {
      return c.redirect(
        `${ANDROID_OAUTH_DEEP_LINK_BASE}?error=oauth_not_configured`,
        302,
      );
    }

    const apiOrigin = new URL(c.env.API_BASE_URL).origin;
    const callbackUrl = `${apiOrigin}/api/auth/mobile/complete`;
    const internalHeaders = new Headers({
      'Content-Type': 'application/json',
      Accept: 'application/json',
      Origin: apiOrigin,
    });
    const ua = c.req.header('user-agent');
    if (ua) internalHeaders.set('User-Agent', ua);
    const cfIp = c.req.header('cf-connecting-ip');
    if (cfIp) internalHeaders.set('cf-connecting-ip', cfIp);
    const xff = c.req.header('x-forwarded-for');
    if (xff) internalHeaders.set('x-forwarded-for', xff);

    const internalRequest = new Request(`${apiOrigin}/api/auth/sign-in/social`, {
      method: 'POST',
      headers: internalHeaders,
      body: JSON.stringify({
        provider: 'google',
        callbackURL: callbackUrl,
        disableRedirect: true,
      }),
    });

    const auth = createAuth(c.env, { fetchImpl: options.fetchImpl });
    let initResponse: Response;
    try {
      initResponse = await auth.handler(internalRequest);
    } catch {
      return c.redirect(
        `${ANDROID_OAUTH_DEEP_LINK_BASE}?error=oauth_init_failed`,
        302,
      );
    }

    let targetUrl: URL | null = null;
    if (initResponse.ok) {
      try {
        const payload = (await initResponse.json()) as { url?: unknown };
        if (typeof payload.url === 'string' && payload.url.trim()) {
          const parsed = new URL(payload.url.trim());
          if (parsed.protocol === 'https:') {
            targetUrl = parsed;
          }
        }
      } catch {
        targetUrl = null;
      }
    }

    if (!targetUrl) {
      return c.redirect(
        `${ANDROID_OAUTH_DEEP_LINK_BASE}?error=oauth_init_failed`,
        302,
      );
    }

    const redirectHeaders = new Headers({
      Location: targetUrl.toString(),
      'Cache-Control': 'no-store',
      'X-Content-Type-Options': 'nosniff',
      'X-Frame-Options': 'DENY',
      'Referrer-Policy': 'strict-origin-when-cross-origin',
    });

    // Teruskan seluruh header Set-Cookie (termasuk __Secure-better-auth.state)
    // ke browser Android tanpa menggabungkan atau menghilangkan atribut/domainnya.
    for (const cookie of extractSetCookieHeaders(initResponse.headers)) {
      redirectHeaders.append('Set-Cookie', cookie);
    }

    return new Response(null, {
      status: 302,
      headers: redirectHeaders,
    });
  });

  // Bridge penyelesaian Google OAuth untuk Android:
  // Menukar cookie sesi browser (setelah Google callback) menjadi short-lived hashed OTT
  // lalu mengarahkan ke custom deep link `jelajahriau://auth/callback?ott=...`
  // sehingga session bearer token asli tidak pernah muncul di URL deep link.
  app.get('/api/auth/mobile/complete', async (c) => {
    c.header('Cache-Control', 'no-store');
    let ott: string | null = null;

    if (options.generateMobileOtt) {
      ott = await options.generateMobileOtt(c.req.raw, c.env);
    } else {
      const auth = createAuth(c.env);
      const session = await auth.api.getSession({ headers: c.req.raw.headers });
      if (!session?.user) {
        return c.redirect(
          `${ANDROID_OAUTH_DEEP_LINK_BASE}?error=session_missing`,
          302,
        );
      }
      const generated = await auth.api.generateOneTimeToken({
        headers: c.req.raw.headers,
      });
      ott = generated?.token ?? null;
    }

    if (!ott) {
      return c.redirect(
        `${ANDROID_OAUTH_DEEP_LINK_BASE}?error=token_generation_failed`,
        302,
      );
    }

    const redirectUrl = `${ANDROID_OAUTH_DEEP_LINK_BASE}?ott=${encodeURIComponent(ott)}`;
    return c.redirect(redirectUrl, 302);
  });

  // Validasi anti-open-redirect sebelum meneruskan POST /api/auth/sign-in/social ke Better Auth
  app.post('/api/auth/sign-in/social', async (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }
    let parsed: Record<string, unknown>;
    try {
      parsed = (await c.req.raw.clone().json()) as Record<string, unknown>;
    } catch {
      return c.json({ error: 'Format JSON tidak valid.' }, 400);
    }

    const callbackUrl = parsed.callbackURL;
    if (
      callbackUrl !== undefined &&
      !isAllowedCallbackUrl(
        typeof callbackUrl === 'string' ? callbackUrl : null,
        c.env,
      )
    ) {
      return c.json(
        { error: 'callbackURL tidak diizinkan (ditolak demi mencegah open redirect).' },
        400,
      );
    }

    const auth = createAuth(c.env);
    return auth.handler(c.req.raw);
  });

  // Hardening pendaftaran email/password:
  // 1) Normalisasi fallback `callbackURL` aman ke `env.APP_ORIGIN` bila kosong atau `'/'`
  //    dan tolak URL open-redirect sebelum masuk ke Better Auth.
  // 2) Pantau status pengiriman email verifikasi Resend secara sinkron agar kegagalan
  //    pengiriman email di background hook Better Auth tidak pernah dikembalikan sebagai
  //    HTTP 200 yang menyesatkan pengguna.
  app.post('/api/auth/sign-up/email', async (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }

    let parsed: Record<string, unknown>;
    try {
      parsed = (await c.req.raw.clone().json()) as Record<string, unknown>;
    } catch {
      return c.json({ message: 'Format JSON tidak valid.' }, 400);
    }

    const safeCallbackUrl = resolveSafeVerificationCallbackUrl(
      parsed.callbackURL,
      c.env,
    );
    if (!safeCallbackUrl) {
      return c.json(
        {
          code: 'INVALID_CALLBACK_URL',
          message: 'callbackURL tidak diizinkan (ditolak demi mencegah open redirect).',
        },
        400,
      );
    }

    const normalizedRequest = buildJsonPostRequest(c.req.raw, {
      ...parsed,
      callbackURL: safeCallbackUrl,
    });

    let delivery: VerificationEmailDeliveryResult = {
      attempted: false,
      delivered: false,
      failed: false,
    };
    const auth = createAuth(c.env, {
      fetchImpl: options.fetchImpl,
      onVerificationEmailResult: (result) => {
        delivery = result;
      },
    });

    const response = await auth.handler(normalizedRequest);

    if (response.ok && delivery.failed) {
      return c.json(
        {
          code: 'EMAIL_DELIVERY_FAILED',
          message:
            'Pendaftaran tercatat, tetapi email verifikasi gagal dikirim saat ini. Silakan coba kirim ulang verifikasi beberapa saat lagi.',
        },
        503,
      );
    }

    return response;
  });

  // Hardening endpoint kirim ulang email verifikasi:
  // - Validasi JSON, format email, dan `callbackURL` (fallback aman ke `env.APP_ORIGIN`).
  // - Rate limiting ketat khusus resend per-IP (5 / 5 menit) dan per-email (3 / 5 menit).
  // - Respons aman tanpa enumerasi akun dan tanpa membocorkan detail penyedia email/secret.
  app.post('/api/auth/send-verification-email', async (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }

    const clientIp = getClientIp(c.req.raw.headers);
    const ipLimit = limiter.check(
      `resend-verification-ip:${clientIp}`,
      5,
      5 * 60_000,
    );
    c.header('X-RateLimit-Limit', '5');
    c.header('X-RateLimit-Remaining', String(ipLimit.remaining));
    if (!ipLimit.allowed) {
      c.header('Retry-After', String(ipLimit.retryAfterSeconds));
      return c.json(
        {
          code: 'RATE_LIMITED',
          message:
            'Terlalu banyak permintaan pengiriman ulang verifikasi. Silakan coba lagi beberapa saat lagi.',
        },
        429,
      );
    }

    let parsed: Record<string, unknown>;
    try {
      parsed = (await c.req.raw.clone().json()) as Record<string, unknown>;
    } catch {
      return c.json({ message: 'Format JSON tidak valid.' }, 400);
    }

    const rawEmail = typeof parsed.email === 'string' ? parsed.email.trim().toLowerCase() : '';
    if (!rawEmail || !EMAIL_FORMAT_REGEX.test(rawEmail)) {
      return c.json(
        {
          code: 'INVALID_EMAIL',
          message: 'Format alamat email tidak valid.',
        },
        400,
      );
    }

    const emailLimit = limiter.check(
      `resend-verification-email:${rawEmail}`,
      3,
      5 * 60_000,
    );
    if (!emailLimit.allowed) {
      c.header('Retry-After', String(emailLimit.retryAfterSeconds));
      return c.json(
        {
          code: 'RATE_LIMITED',
          message:
            'Terlalu banyak permintaan verifikasi untuk email ini. Tunggu beberapa saat lalu coba lagi.',
        },
        429,
      );
    }

    const safeCallbackUrl = resolveSafeVerificationCallbackUrl(
      parsed.callbackURL,
      c.env,
    );
    if (!safeCallbackUrl) {
      return c.json(
        {
          code: 'INVALID_CALLBACK_URL',
          message: 'callbackURL tidak diizinkan (ditolak demi mencegah open redirect).',
        },
        400,
      );
    }

    if (!c.env.RESEND_API_KEY?.trim()) {
      return c.json(
        {
          code: 'EMAIL_SERVICE_UNAVAILABLE',
          message: 'Layanan pengiriman email verifikasi belum aktif saat ini.',
        },
        503,
      );
    }

    const normalizedRequest = buildJsonPostRequest(c.req.raw, {
      email: rawEmail,
      callbackURL: safeCallbackUrl,
    });

    let delivery: VerificationEmailDeliveryResult = {
      attempted: false,
      delivered: false,
      failed: false,
    };
    const auth = createAuth(c.env, {
      fetchImpl: options.fetchImpl,
      onVerificationEmailResult: (result) => {
        delivery = result;
      },
    });

    let response: Response;
    try {
      response = await auth.handler(normalizedRequest);
    } catch {
      return c.json(
        {
          code: 'EMAIL_DELIVERY_FAILED',
          message:
            'Gagal mengirim ulang email verifikasi saat ini. Silakan coba lagi beberapa saat lagi.',
        },
        503,
      );
    }

    if (delivery.failed || response.status >= 500) {
      return c.json(
        {
          code: 'EMAIL_DELIVERY_FAILED',
          message:
            'Gagal mengirim ulang email verifikasi saat ini. Silakan coba lagi beberapa saat lagi.',
        },
        503,
      );
    }

    if (response.ok) {
      return c.json(
        {
          status: true,
          message:
            'Jika email terdaftar dan belum terverifikasi, tautan verifikasi baru telah dikirim.',
        },
        200,
      );
    }

    return c.json(
      {
        code: 'RESEND_VERIFICATION_FAILED',
        message: 'Permintaan kirim ulang email verifikasi tidak dapat diproses.',
      },
      response.status === 400 ? 400 : 503,
    );
  });

  // Hardening tautan klik verifikasi email (`GET /api/auth/verify-email`):
  // Memastikan `callbackURL` kosong atau `'/'` selalu diarahkan aman ke `env.APP_ORIGIN`
  // (mencegah redirect 404 pada host API) serta menolak open redirect.
  app.get('/api/auth/verify-email', async (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }

    const reqUrl = new URL(c.req.raw.url);
    const rawCallback = reqUrl.searchParams.get('callbackURL');
    const safeCallback = resolveSafeVerificationCallbackUrl(rawCallback, c.env);
    if (!safeCallback) {
      return c.json(
        {
          code: 'INVALID_CALLBACK_URL',
          message: 'callbackURL tidak diizinkan (ditolak demi mencegah open redirect).',
        },
        400,
      );
    }

    reqUrl.searchParams.set('callbackURL', safeCallback);
    const normalizedRequest = new Request(reqUrl.toString(), {
      method: 'GET',
      headers: c.req.raw.headers,
    });

    const auth = createAuth(c.env, { fetchImpl: options.fetchImpl });
    return auth.handler(normalizedRequest);
  });

  // Better Auth handler (`/api/auth/*`)
  app.on(['GET', 'POST'], '/api/auth/*', (c) => {
    c.header('Cache-Control', 'no-store');
    if (!c.env.BETTER_AUTH_SECRET?.trim()) {
      return c.json(
        { error: 'Konfigurasi autentikasi server belum lengkap (BETTER_AUTH_SECRET).' },
        503,
      );
    }
    const auth = createAuth(c.env, { fetchImpl: options.fetchImpl });
    return auth.handler(c.req.raw);
  });

  // Sync profil & favorit (terautentikasi)
  const syncRoutes = createSyncRoutes(
    options.resolveSession ?? defaultResolveSession,
  );
  app.use('/api/profile', async (c, next) => {
    c.header('Cache-Control', 'no-store');
    await next();
  });
  app.use('/api/favorites', async (c, next) => {
    c.header('Cache-Control', 'no-store');
    await next();
  });
  app.route('/api', syncRoutes);

  // Proxy OpenWeather server-side (melindungi OWM_API_KEY)
  const weatherRoutes = createWeatherRoutes(options.fetchImpl ?? fetch);
  app.route('/api', weatherRoutes);

  return app;
}

export default createApp();
