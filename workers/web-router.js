/**
 * Cloudflare Workers Static Assets Router — Jelajah Riau (`jelajahriau.web.id`)
 *
 * Arsitektur rute publik:
 * - `/`            : Landing page statis utama (dilayani langsung dari edge static assets).
 * - `/download`    : Halaman download APK Android statis (dilayani langsung dari edge static assets).
 * - `/app`         : Aplikasi Flutter Web (dilayani langsung dari `/app/index.html`).
 * - `/app/*`       : SPA fallback ke `/app/index.html` saat refresh langsung subroute Flutter
 *                    (kecuali permintaan aset statis berekstensi file yang memang tidak ada -> 404).
 * - `/kecamatan`   : Redirect 302 permanen-kompatibel ke `/app/kecamatan` (menjaga bookmark lama).
 *
 * Catatan: Karena `run_worker_first` tidak diaktifkan (default false), seluruh berkas
 * statis yang ada (`/`, `/download/`, `/app/`, JS, CSS, gambar, font, CanvasKit)
 * langsung dilayani oleh Cloudflare Edge Static Assets tanpa memanggil Worker ini.
 */

const STATIC_ASSET_EXT_RE =
  /\.(?:js|mjs|css|map|json|png|jpe?g|webp|gif|svg|ico|woff2?|ttf|otf|wasm|apk|txt|xml|pdf)$/i;

const SECURITY_HEADERS = {
  'X-Content-Type-Options': 'nosniff',
  'X-Frame-Options': 'DENY',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'Permissions-Policy': 'geolocation=(), camera=(), microphone=()',
};

function withSecurityHeaders(response, extraHeaders = {}) {
  const headers = new Headers(response.headers);
  for (const [k, v] of Object.entries(SECURITY_HEADERS)) {
    headers.set(k, v);
  }
  for (const [k, v] of Object.entries(extraHeaders)) {
    headers.set(k, v);
  }
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

function buildNotFoundHtmlResponse(isHead) {
  const html = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Halaman Tidak Ditemukan — Jelajah Riau</title>
  <style>
    body { margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #F4EBDD; color: #332A25; display: grid; place-items: center; min-height: 100vh; padding: 24px; }
    main { max-width: 480px; background: #FFFCF6; border: 1px solid #D4C5B1; border-top: 5px solid #8B2028; border-radius: 4px 20px 4px 20px; padding: 32px; }
    p.code { margin: 0 0 8px; font-size: 12px; font-weight: 700; letter-spacing: 1.5px; color: #174C3C; }
    h1 { margin: 0 0 12px; font-family: Georgia, serif; font-size: 28px; color: #174C3C; }
    p { margin: 0 0 24px; line-height: 1.6; color: #62564D; font-size: 15px; }
    .actions { display: flex; flex-wrap: wrap; gap: 12px; }
    a { display: inline-block; padding: 11px 18px; border-radius: 2px 12px 2px 12px; font-weight: 700; font-size: 14px; text-decoration: none; }
    a.primary { background: #8B2028; color: #FFFCF6; }
    a.secondary { background: #174C3C; color: #FFFCF6; }
    a.ghost { border: 1px solid #D4C5B1; color: #332A25; }
  </style>
</head>
<body>
  <main>
    <p class="code">404 · HALAMAN TIDAK DITEMUKAN</p>
    <h1>Rute Tidak Tersedia</h1>
    <p>Halaman yang Anda tuju tidak tersedia di Jelajah Riau. Kembali ke beranda atau buka aplikasi Web Jelajah Riau.</p>
    <div class="actions">
      <a class="primary" href="/">Ke Beranda</a>
      <a class="secondary" href="/app/">Jelajahi Web</a>
      <a class="ghost" href="/download">Download Android</a>
    </div>
  </main>
</body>
</html>`;

  return new Response(isHead ? null : html, {
    status: 404,
    headers: {
      'Content-Type': 'text/html; charset=utf-8',
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      ...SECURITY_HEADERS,
    },
  });
}

export default {
  async fetch(request, env) {
    const method = request.method;
    if (method !== 'GET' && method !== 'HEAD') {
      return new Response('Method Not Allowed', {
        status: 405,
        headers: { Allow: 'GET, HEAD', ...SECURITY_HEADERS },
      });
    }

    const url = new URL(request.url);
    const pathname = url.pathname;

    // 1. Kompatibilitas bookmark lama `/kecamatan` -> `/app/kecamatan`
    if (
      pathname === '/kecamatan' ||
      pathname === '/kecamatan/' ||
      pathname === '/kecamatan-explorer' ||
      pathname === '/kecamatan-explorer/'
    ) {
      const normalizedSub = pathname.replace(/\/+$/, '');
      const target = new URL(`/app${normalizedSub}${url.search}`, url.origin);
      return new Response(null, {
        status: 302,
        headers: {
          Location: target.pathname + target.search,
          'Cache-Control': 'no-cache',
          ...SECURITY_HEADERS,
        },
      });
    }

    // 2. Normalisasi `/app` -> `/app/` agar relative base href `/app/` selalu konsisten
    if (pathname === '/app') {
      return new Response(null, {
        status: 307,
        headers: {
          Location: `/app/${url.search}`,
          ...SECURITY_HEADERS,
        },
      });
    }

    // 3. SPA fallback khusus untuk subroute Flutter Web di bawah `/app/*`
    if (pathname.startsWith('/app/')) {
      const lastSegment = pathname.slice(pathname.lastIndexOf('/') + 1);
      if (STATIC_ASSET_EXT_RE.test(lastSegment)) {
        return new Response(method === 'HEAD' ? null : 'Not Found', {
          status: 404,
          headers: {
            'Content-Type': 'text/plain; charset=utf-8',
            ...SECURITY_HEADERS,
          },
        });
      }

      const appIndexUrl = new URL('/app/index.html', url.origin);
      const assetReq = new Request(appIndexUrl.toString(), {
        method,
        headers: request.headers,
      });
      const assetRes = await env.ASSETS.fetch(assetReq);
      return withSecurityHeaders(assetRes, {
        'Content-Type': 'text/html; charset=utf-8',
        'Cache-Control': 'no-cache, no-store, must-revalidate',
      });
    }

    // 4. Rute lain di luar `/`, `/download`, `/app/*` -> 404 jujur
    const accept = request.headers.get('Accept') || '';
    if (accept.includes('text/html') || !STATIC_ASSET_EXT_RE.test(pathname)) {
      return buildNotFoundHtmlResponse(method === 'HEAD');
    }

    return new Response(method === 'HEAD' ? null : 'Not Found', {
      status: 404,
      headers: {
        'Content-Type': 'text/plain; charset=utf-8',
        ...SECURITY_HEADERS,
      },
    });
  },
};
