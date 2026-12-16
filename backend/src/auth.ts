// backend/src/auth.ts
// Konfigurasi Better Auth v1.7.x pada Cloudflare Workers + D1 (Kysely D1 dialect).
// Fitur keamanan wajib:
// - Plugin `bearer({ requireSignature: true })` untuk autentikasi klien mobile Android.
// - Plugin `oneTimeToken({ storeToken: 'hashed', expiresIn: 2 })` untuk pertukaran kode OAuth Android
//   tanpa mengekspos session bearer token pada deep link URL.
// - Cookie `HttpOnly; Secure; SameSite=None` + cross-subdomain `.jelajahriau.web.id` untuk Flutter Web.
// - Account linking hanya untuk email identik & terverifikasi (`requireLocalEmailVerified: true`).

import { betterAuth } from 'better-auth';
import { bearer } from 'better-auth/plugins/bearer';
import { oneTimeToken } from 'better-auth/plugins/one-time-token';
import { Kysely } from 'kysely';
import { D1Dialect } from 'kysely-d1';

import type { AppBindings } from './env';

export const ANDROID_OAUTH_DEEP_LINK_BASE = 'jelajahriau://auth/callback';

export interface VerificationEmailPayload {
  to: string;
  url: string;
  token: string;
}

export interface VerificationEmailDeliveryResult {
  attempted: boolean;
  delivered: boolean;
  failed: boolean;
}

export interface CreateAuthOptions {
  fetchImpl?: typeof fetch;
  onVerificationEmailResult?: (result: VerificationEmailDeliveryResult) => void;
}

function escapeHtmlAttr(raw: string): string {
  return raw
    .replaceAll('&', '&amp;')
    .replaceAll('"', '&quot;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
}

/**
 * Mengembalikan URL origin aplikasi Web yang terstandarisasi dengan trailing slash
 * (mis. `https://jelajahriau.web.id/`).
 */
export function buildDefaultAppCallbackUrl(env: AppBindings): string {
  const origin = new URL(env.APP_ORIGIN).origin;
  return `${origin}/`;
}

/**
 * Memvalidasi dan menormalkan `callbackURL` untuk alur verifikasi email:
 * - Kosong, `undefined`, atau `'/'` → fallback aman ke `env.APP_ORIGIN` (`https://jelajahriau.web.id/`).
 * - Path relatif aman (mis. `'/login'`) → diarahkan ke `${APP_ORIGIN}/login` (bukan host API).
 * - URL absolut pada origin yang diizinkan (`isAllowedCallbackUrl`) → dipertahankan.
 * - URL asing / open redirect / protokol tidak sah → mengembalikan `null` (wajib ditolak 400).
 */
export function resolveSafeVerificationCallbackUrl(
  rawUrl: unknown,
  env: AppBindings,
): string | null {
  const fallback = buildDefaultAppCallbackUrl(env);
  if (rawUrl === undefined || rawUrl === null) {
    return fallback;
  }
  if (typeof rawUrl !== 'string') {
    return null;
  }
  const trimmed = rawUrl.trim();
  if (!trimmed || trimmed === '/') {
    return fallback;
  }
  if (trimmed.startsWith('//') || trimmed.includes('\\')) {
    return null;
  }
  if (trimmed.startsWith('/')) {
    const appOrigin = new URL(env.APP_ORIGIN).origin;
    return `${appOrigin}${trimmed}`;
  }
  if (!isAllowedCallbackUrl(trimmed, env)) {
    return null;
  }
  return trimmed;
}

/**
 * Memastikan query parameter `callbackURL` pada tautan verifikasi yang dihasilkan
 * Better Auth selalu mengarah ke `env.APP_ORIGIN` bila kosong atau `'/'`, sehingga
 * pengguna tidak pernah diarahkan ke `api.jelajahriau.web.id/` (404).
 */
export function normalizeVerificationLinkUrl(
  rawVerificationUrl: string,
  env: AppBindings,
): string {
  try {
    const parsed = new URL(rawVerificationUrl);
    const currentCallback = parsed.searchParams.get('callbackURL');
    const safeCallback =
      resolveSafeVerificationCallbackUrl(currentCallback, env) ??
      buildDefaultAppCallbackUrl(env);
    parsed.searchParams.set('callbackURL', safeCallback);
    return parsed.toString();
  } catch {
    return rawVerificationUrl;
  }
}

/**
 * Mengirim email verifikasi melalui Resend REST API jika `RESEND_API_KEY` dikonfigurasi.
 * Tidak pernah mencatat token verifikasi, API key, atau detail respons sensitif ke log produksi.
 */
async function sendVerificationEmailViaResend(
  env: AppBindings,
  payload: VerificationEmailPayload,
  fetchImpl: typeof fetch = fetch,
): Promise<void> {
  const apiKey = env.RESEND_API_KEY?.trim();
  if (!apiKey) {
    throw new Error('Layanan email verifikasi belum dikonfigurasi.');
  }

  const safeUrl = normalizeVerificationLinkUrl(payload.url, env);
  const from =
    env.EMAIL_FROM?.trim() || 'Jelajah Riau <noreply@jelajahriau.web.id>';
  let response: Response;
  try {
    response = await fetchImpl('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from,
        to: [payload.to],
        subject: 'Verifikasi Email Akun Jelajah Riau',
        html: [
          '<div style="font-family:Lato,Arial,sans-serif;color:#332A25;max-width:520px;margin:0 auto;padding:24px;background:#F4EBDD;">',
          '<div style="background:#FFFCF6;border:1px solid #D4C5B1;border-radius:12px;padding:24px;">',
          '<p style="color:#174C3C;font-weight:700;font-size:12px;letter-spacing:1.4px;margin:0 0 8px;">JELAJAH RIAU · VERIFIKASI AKUN</p>',
          '<h1 style="margin:0 0 12px;font-size:22px;color:#332A25;">Konfirmasi Alamat Email Anda</h1>',
          '<p style="font-size:14px;line-height:1.5;color:#62564D;margin:0 0 20px;">Klik tombol di bawah ini untuk memverifikasi kepemilikan email akun Jelajah Riau Anda.</p>',
          `<a href="${escapeHtmlAttr(safeUrl)}" style="display:inline-block;background:#8B2028;color:#FFFCF6;text-decoration:none;font-weight:700;padding:12px 20px;border-radius:10px;">Verifikasi Email</a>`,
          '<p style="font-size:12px;color:#62564D;margin:20px 0 0;">Abaikan email ini bila Anda tidak merasa mendaftar di Jelajah Riau.</p>',
          '</div></div>',
        ].join(''),
      }),
    });
  } catch {
    throw new Error('Gagal menghubungi layanan pengiriman email verifikasi.');
  }

  if (!response.ok) {
    throw new Error('Gagal mengirim email verifikasi melalui penyedia email.');
  }
}

/**
 * Mengembalikan konfigurasi account linking Better Auth yang mewajibkan
 * verifikasi kepemilikan email sebelum menautkan akun Google ke email/password.
 */
export function buildAccountLinkingPolicy() {
  return {
    enabled: true,
    trustedProviders: ['google'] as string[],
    allowDifferentEmails: false,
    requireLocalEmailVerified: true,
  };
}

/**
 * Daftar origin tepercaya untuk CORS dan Better Auth.
 */
export function buildAllowedOrigins(env: AppBindings): string[] {
  const isProdHttps = env.API_BASE_URL.startsWith('https://');
  const origins = [env.APP_ORIGIN, env.API_BASE_URL].filter(Boolean);
  if (!isProdHttps) {
    origins.push(
      'http://localhost:8080',
      'http://localhost:3000',
      'http://127.0.0.1:8080',
    );
  }
  return Array.from(new Set(origins));
}

/**
 * Validasi ketat `callbackURL` untuk mencegah celah Open Redirect pada alur OAuth.
 * Hanya menerima:
 * - Origin `APP_ORIGIN` (Flutter Web)
 * - Bridge Android resmi `${API_BASE_URL}/api/auth/mobile/complete`
 * - Localhost saat lingkungan non-HTTPS lokal
 */
export function isAllowedCallbackUrl(
  rawUrl: string | undefined | null,
  env: AppBindings,
): boolean {
  if (!rawUrl || typeof rawUrl !== 'string') return false;
  const trimmed = rawUrl.trim();
  if (!trimmed || trimmed.startsWith('//')) return false;

  // Path relatif aman (mis. "/") selalu diarahkan pada origin sendiri.
  if (trimmed.startsWith('/')) {
    return !trimmed.startsWith('//') && !trimmed.includes('\\');
  }

  let parsed: URL;
  try {
    parsed = new URL(trimmed);
  } catch {
    return false;
  }

  // Izinkan exact mobile completion bridge di API host sendiri
  const apiOrigin = new URL(env.API_BASE_URL).origin;
  if (
    parsed.origin === apiOrigin &&
    parsed.pathname === '/api/auth/mobile/complete'
  ) {
    return true;
  }

  // Izinkan origin Flutter Web terdaftar
  const appOrigin = new URL(env.APP_ORIGIN).origin;
  if (parsed.origin === appOrigin) {
    return true;
  }

  // Izinkan localhost hanya saat pengembangan non-HTTPS
  if (!env.API_BASE_URL.startsWith('https://')) {
    const allowedDev = new Set([
      'http://localhost:8080',
      'http://localhost:3000',
      'http://127.0.0.1:8080',
    ]);
    if (allowedDev.has(parsed.origin)) {
      return true;
    }
  }

  return false;
}

/**
 * Membangun instance Better Auth per-request untuk Cloudflare Workers + D1.
 */
export function createAuth(env: AppBindings, options: CreateAuthOptions = {}) {
  const db = new Kysely({
    dialect: new D1Dialect({ database: env.DB }),
  });

  const fetchImpl = options.fetchImpl ?? fetch;
  const googleClientId = env.GOOGLE_CLIENT_ID?.trim();
  const googleClientSecret = env.GOOGLE_CLIENT_SECRET?.trim();
  const hasGoogleOAuth = Boolean(googleClientId && googleClientSecret);
  const hasEmailProvider = Boolean(env.RESEND_API_KEY?.trim());
  const isHttps = env.API_BASE_URL.startsWith('https://');
  const isProdRiauDomain =
    isHttps &&
    new URL(env.API_BASE_URL).hostname.endsWith('jelajahriau.web.id') &&
    new URL(env.APP_ORIGIN).hostname.endsWith('jelajahriau.web.id');

  const trustedOrigins = [
    ...buildAllowedOrigins(env),
    ANDROID_OAUTH_DEEP_LINK_BASE,
  ];

  return betterAuth({
    secret: env.BETTER_AUTH_SECRET,
    baseURL: env.API_BASE_URL,
    basePath: '/api/auth',
    trustedOrigins,
    database: {
      db,
      type: 'sqlite',
    },
    plugins: [
      // Wajib untuk klien Android yang memakai Authorization: Bearer <signed-token>.
      bearer({
        requireSignature: true,
      }),
      // Dipakai untuk menukar one-time token (2 menit, hashed, single-use) pada deep link Android OAuth.
      oneTimeToken({
        storeToken: 'hashed',
        expiresIn: 2,
      }),
    ],
    emailAndPassword: {
      enabled: true,
      minPasswordLength: 6,
      maxPasswordLength: 128,
      requireEmailVerification: hasEmailProvider,
    },
    emailVerification: {
      sendOnSignUp: hasEmailProvider,
      autoSignInAfterVerification: true,
      sendVerificationEmail: async ({ user, url, token }) => {
        try {
          await sendVerificationEmailViaResend(
            env,
            {
              to: user.email,
              url,
              token,
            },
            fetchImpl,
          );
          options.onVerificationEmailResult?.({
            attempted: true,
            delivered: true,
            failed: false,
          });
        } catch (error) {
          options.onVerificationEmailResult?.({
            attempted: true,
            delivered: false,
            failed: true,
          });
          throw error;
        }
      },
    },
    socialProviders: hasGoogleOAuth
      ? {
          google: {
            clientId: googleClientId!,
            clientSecret: googleClientSecret!,
          },
        }
      : {},
    account: {
      accountLinking: buildAccountLinkingPolicy(),
    },
    session: {
      expiresIn: 60 * 60 * 24 * 14, // 14 hari
      updateAge: 60 * 60 * 24, // refresh sliding setiap 24 jam
      cookieCache: {
        enabled: true,
        maxAge: 5 * 60,
      },
    },
    advanced: {
      useSecureCookies: isHttps,
      defaultCookieAttributes: {
        httpOnly: true,
        secure: isHttps,
        sameSite: isHttps ? 'none' : 'lax',
      },
      crossSubDomainCookies: isProdRiauDomain
        ? {
            enabled: true,
            domain: '.jelajahriau.web.id',
          }
        : {
            enabled: false,
          },
    },
  });
}
