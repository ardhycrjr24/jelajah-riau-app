#!/usr/bin/env bash
# Merakit bundel situs produksi Jelajah Riau di `build/site/`:
#   `/`          -> Public Landing Page (`web/landing/`)
#   `/download/` -> Halaman Download Android APK (`web/download/`)
#   `/app/`      -> Aplikasi Flutter Web (`build/web/`, base-href `/app/`)
#   `/assets/`   -> Aset bersama (font lokal Playfair Display & Lato + foto & crest Riau)
#
# Penggunaan:
#   bash scripts/build_web_site.sh
#   APP_ENV=production API_BASE_URL=https://api.jelajahriau.web.id WEB_APP_ORIGIN=https://jelajahriau.web.id/app bash scripts/build_web_site.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_ENV_VAL="${APP_ENV:-production}"
API_BASE_URL_VAL="${API_BASE_URL:-https://api.jelajahriau.web.id}"
WEB_APP_ORIGIN_VAL="${WEB_APP_ORIGIN:-https://jelajahriau.web.id/app}"
SKIP_FLUTTER_BUILD="${SKIP_FLUTTER_BUILD:-0}"

if [[ "$SKIP_FLUTTER_BUILD" != "1" ]]; then
  echo "=== [1/3] Building Flutter Web (--base-href /app/) ==="
  flutter build web --release \
    --base-href /app/ \
    --dart-define="APP_ENV=${APP_ENV_VAL}" \
    --dart-define="API_BASE_URL=${API_BASE_URL_VAL}" \
    --dart-define="WEB_APP_ORIGIN=${WEB_APP_ORIGIN_VAL}"
else
  echo "=== [1/3] Skipping Flutter build (SKIP_FLUTTER_BUILD=1) ==="
fi

echo "=== [2/3] Assembling unified site bundle in build/site/ ==="
SITE_DIR="$ROOT_DIR/build/site"
rm -rf "$SITE_DIR"
mkdir -p "$SITE_DIR/app" "$SITE_DIR/download" "$SITE_DIR/assets/assets/fonts" "$SITE_DIR/assets/assets/images"

# 1. Public Landing Page at `/`
cp -R "$ROOT_DIR/web/landing/." "$SITE_DIR/"

# 2. Android Download Page at `/download/` (dipertahankan utuh)
cp -R "$ROOT_DIR/web/download/." "$SITE_DIR/download/"

# 3. Flutter Web App at `/app/` (tanpa menduplikasi subdirektori statis landing/download)
cp -R "$ROOT_DIR/build/web/." "$SITE_DIR/app/"
rm -rf "$SITE_DIR/app/download" "$SITE_DIR/app/landing" "$SITE_DIR/app/_headers"

# 4. Shared root icons, favicon, and Cloudflare _headers
cp "$ROOT_DIR/web/favicon.png" "$SITE_DIR/favicon.png"
cp -R "$ROOT_DIR/web/icons" "$SITE_DIR/icons"
cp "$ROOT_DIR/web/_headers" "$SITE_DIR/_headers"

# 5. Shared fonts & curated Riau photography at `/assets/assets/` for `/` and `/download/`
cp "$ROOT_DIR"/assets/fonts/PlayfairDisplay-*.ttf "$SITE_DIR/assets/assets/fonts/"
cp "$ROOT_DIR"/assets/fonts/Lato-*.ttf "$SITE_DIR/assets/assets/fonts/"
cp "$ROOT_DIR"/assets/images/splash-crest.png "$SITE_DIR/assets/assets/images/"
cp "$ROOT_DIR"/assets/images/indragiri-hulu-bukit-tiga-puluh.jpg "$SITE_DIR/assets/assets/images/"
cp "$ROOT_DIR"/assets/images/dumai-bandar-bakau.jpg "$SITE_DIR/assets/assets/images/"
cp "$ROOT_DIR"/assets/images/siak-istana-sri-indrapura.jpg "$SITE_DIR/assets/assets/images/"
cp "$ROOT_DIR"/assets/images/bengkalis-pantai-pesona-rupat.jpg "$SITE_DIR/assets/assets/images/"
cp "$ROOT_DIR"/assets/images/kuantan-singingi-pacu-jalur.jpg "$SITE_DIR/assets/assets/images/"

echo "=== [3/3] Verifying assembled build/site/ layout ==="
for required in \
  "$SITE_DIR/index.html" \
  "$SITE_DIR/landing.css" \
  "$SITE_DIR/landing.js" \
  "$SITE_DIR/download/index.html" \
  "$SITE_DIR/app/index.html" \
  "$SITE_DIR/app/flutter_bootstrap.js" \
  "$SITE_DIR/assets/assets/images/splash-crest.png" \
  "$SITE_DIR/_headers"; do
  if [[ ! -f "$required" ]]; then
    echo "ERROR: Missing required output file: $required" >&2
    exit 1
  fi
done

if ! grep -q '<base href="/app/">' "$SITE_DIR/app/index.html"; then
  echo "ERROR: build/site/app/index.html does not contain <base href=\"/app/\">" >&2
  exit 1
fi

echo "✓ build/site/ assembled cleanly (/ , /app/ , /download/)"
