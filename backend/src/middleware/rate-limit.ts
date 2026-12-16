// backend/src/middleware/rate-limit.ts
// Sliding-window rate limiter ringan untuk Cloudflare Workers (proteksi dasar
// per isolate untuk endpoint Auth, Weather Proxy, dan Sync; di produksi dipadukan
// dengan Cloudflare WAF Rate Limiting Rules).

import type { MiddlewareHandler } from 'hono';

export interface RateLimitConfig {
  bucket: string;
  maxRequests: number;
  windowMs: number;
}

interface CounterEntry {
  timestamps: number[];
}

export class InMemoryRateLimiter {
  private readonly store = new Map<string, CounterEntry>();

  check(key: string, maxRequests: number, windowMs: number, now = Date.now()) {
    const cutoff = now - windowMs;
    const entry = this.store.get(key) ?? { timestamps: [] };
    entry.timestamps = entry.timestamps.filter((ts) => ts > cutoff);

    if (entry.timestamps.length >= maxRequests) {
      const oldest = entry.timestamps[0] ?? now;
      const retryAfterSeconds = Math.max(
        1,
        Math.ceil((oldest + windowMs - now) / 1000),
      );
      this.store.set(key, entry);
      return { allowed: false, remaining: 0, retryAfterSeconds };
    }

    entry.timestamps.push(now);
    this.store.set(key, entry);
    return {
      allowed: true,
      remaining: Math.max(0, maxRequests - entry.timestamps.length),
      retryAfterSeconds: 0,
    };
  }

  reset() {
    this.store.clear();
  }
}

export function createRateLimitMiddleware(
  limiter: InMemoryRateLimiter,
  config: RateLimitConfig,
): MiddlewareHandler {
  return async (c, next) => {
    const clientIp =
      c.req.header('cf-connecting-ip') ||
      c.req.header('x-forwarded-for')?.split(',')[0]?.trim() ||
      'unknown';
    const key = `${config.bucket}:${clientIp}`;
    const result = limiter.check(key, config.maxRequests, config.windowMs);

    c.header('X-RateLimit-Limit', String(config.maxRequests));
    c.header('X-RateLimit-Remaining', String(result.remaining));

    if (!result.allowed) {
      c.header('Retry-After', String(result.retryAfterSeconds));
      return c.json(
        {
          error: 'Terlalu banyak permintaan. Silakan coba lagi beberapa saat lagi.',
        },
        429,
      );
    }

    await next();
  };
}
