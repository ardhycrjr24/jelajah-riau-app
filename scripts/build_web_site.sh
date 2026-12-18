#!/usr/bin/env bash
# Merakit bundel situs produksi Jelajah Riau di `build/site/`:
#   `/`                 -> Public Landing Page (`web/landing/`)
#   `/download/`        -> Halaman Download Android APK (`web/download/`)
#   `/download/releases`-> Signed Release APK per-ABI (<= 25 MiB) + `release.json` (opsional/produksi)
#   `/app/`             -> Aplikasi Flutter Web (`build/web/`, base-href `/app/`)
#   `/assets/`          -> Aset bersama (font lokal Playfair Display & Lato + foto & crest Riau)
#
# Variabel lingkungan:
#   APP_ENV            (default: production)
#   API_BASE_URL       (default: https://api.jelajahriau.web.id)
#   WEB_APP_ORIGIN     (default: https://jelajahriau.web.id/app)
#   SKIP_FLUTTER_BUILD (default: 0)
#   BUILD_ANDROID_APK  (default: 0; set 1 untuk membangun Signed Release APK split-per-abi)
#   APK_DIST_DIR       (opsional; path direktori berisi app-arm64-v8a-release.apk & app-armeabi-v7a-release.apk)
#   REQUIRE_APK        (default: 0; set 1 untuk gagal bila berkas APK rilis tidak tersedia)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_ENV_VAL="${APP_ENV:-production}"
API_BASE_URL_VAL="${API_BASE_URL:-https://api.jelajahriau.web.id}"
WEB_APP_ORIGIN_VAL="${WEB_APP_ORIGIN:-https://jelajahriau.web.id/app}"
SKIP_FLUTTER_BUILD="${SKIP_FLUTTER_BUILD:-0}"
BUILD_ANDROID_APK="${BUILD_ANDROID_APK:-0}"
APK_DIST_DIR="${APK_DIST_DIR:-}"
REQUIRE_APK="${REQUIRE_APK:-0}"

# Batas berkas Cloudflare Workers Static Assets = 25 MiB (26,214,400 byte)
CF_MAX_ASSET_BYTES=26214400

if [[ "$SKIP_FLUTTER_BUILD" != "1" ]]; then
  echo "=== [1/4] Building Flutter Web (--base-href /app/) ==="
  flutter build web --release \
    --base-href /app/ \
    --dart-define="APP_ENV=${APP_ENV_VAL}" \
    --dart-define="API_BASE_URL=${API_BASE_URL_VAL}" \
    --dart-define="WEB_APP_ORIGIN=${WEB_APP_ORIGIN_VAL}"
else
  echo "=== [1/4] Skipping Flutter Web build (SKIP_FLUTTER_BUILD=1) ==="
fi

if [[ "$BUILD_ANDROID_APK" == "1" ]]; then
  echo "=== [2/4] Building Signed Android Release APK (--split-per-abi) ==="
  flutter build apk --release --split-per-abi \
    --dart-define="APP_ENV=${APP_ENV_VAL}" \
    --dart-define="API_BASE_URL=${API_BASE_URL_VAL}" \
    --dart-define="WEB_APP_ORIGIN=${WEB_APP_ORIGIN_VAL}"
  APK_DIST_DIR="$ROOT_DIR/build/app/outputs/flutter-apk"
else
  echo "=== [2/4] Android APK build step (APK_DIST_DIR=${APK_DIST_DIR:-<none>}) ==="
fi

echo "=== [3/4] Assembling unified site bundle in build/site/ ==="
SITE_DIR="$ROOT_DIR/build/site"
rm -rf "$SITE_DIR"
mkdir -p "$SITE_DIR/app" "$SITE_DIR/download" "$SITE_DIR/assets/assets/fonts" "$SITE_DIR/assets/assets/images"

# 1. Public Landing Page at `/`
cp -R "$ROOT_DIR/web/landing/." "$SITE_DIR/"

# 2. Android Download Page at `/download/`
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

# 6. Bundle Signed Release APKs + generate `/download/release.json` bila APK tersedia
PUBSPEC_VERSION="$(awk '/^version:/ { print $2; exit }' "$ROOT_DIR/pubspec.yaml")"
VERSION_NAME="${PUBSPEC_VERSION%%+*}"
VERSION_CODE="${PUBSPEC_VERSION#*+}"

if [[ -n "$APK_DIST_DIR" && -f "$APK_DIST_DIR/app-arm64-v8a-release.apk" ]]; then
  ARM64_SRC="$APK_DIST_DIR/app-arm64-v8a-release.apk"
  ARM32_SRC="$APK_DIST_DIR/app-armeabi-v7a-release.apk"

  ARM64_BYTES="$(wc -c < "$ARM64_SRC" | tr -d ' ')"
  if (( ARM64_BYTES > CF_MAX_ASSET_BYTES )); then
    echo "ERROR: arm64-v8a APK (${ARM64_BYTES} bytes) exceeds Cloudflare 25 MiB limit (${CF_MAX_ASSET_BYTES} bytes)." >&2
    exit 1
  fi

  mkdir -p "$SITE_DIR/download/releases"
  ARM64_NAME="jelajah-riau-v${VERSION_NAME}-arm64-v8a.apk"
  cp "$ARM64_SRC" "$SITE_DIR/download/releases/$ARM64_NAME"
  ARM64_SHA256="$(shasum -a 256 "$ARM64_SRC" | awk '{ print $1 }')"

  ARM32_NAME=""
  ARM32_BYTES="0"
  ARM32_SHA256=""
  if [[ -f "$ARM32_SRC" ]]; then
    ARM32_BYTES="$(wc -c < "$ARM32_SRC" | tr -d ' ')"
    if (( ARM32_BYTES <= CF_MAX_ASSET_BYTES )); then
      ARM32_NAME="jelajah-riau-v${VERSION_NAME}-armeabi-v7a.apk"
      cp "$ARM32_SRC" "$SITE_DIR/download/releases/$ARM32_NAME"
      ARM32_SHA256="$(shasum -a 256 "$ARM32_SRC" | awk '{ print $1 }')"
    fi
  fi

  PUBLISHED_AT="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  VERSION_NAME="$VERSION_NAME" \
  VERSION_CODE="$VERSION_CODE" \
  PUBLISHED_AT="$PUBLISHED_AT" \
  ARM64_NAME="$ARM64_NAME" \
  ARM64_BYTES="$ARM64_BYTES" \
  ARM64_SHA256="$ARM64_SHA256" \
  ARM32_NAME="$ARM32_NAME" \
  ARM32_BYTES="$ARM32_BYTES" \
  ARM32_SHA256="$ARM32_SHA256" \
  OUT_MANIFEST="$SITE_DIR/download/release.json" \
  node -e '
    const fs = require("node:fs");
    const assets = [
      {
        name: process.env.ARM64_NAME,
        abi: "arm64-v8a",
        size: Number(process.env.ARM64_BYTES),
        digest: "sha256:" + process.env.ARM64_SHA256,
        browser_download_url: "/download/releases/" + process.env.ARM64_NAME,
      },
    ];
    if (process.env.ARM32_NAME) {
      assets.push({
        name: process.env.ARM32_NAME,
        abi: "armeabi-v7a",
        size: Number(process.env.ARM32_BYTES),
        digest: "sha256:" + process.env.ARM32_SHA256,
        browser_download_url: "/download/releases/" + process.env.ARM32_NAME,
      });
    }
    const manifest = {
      tag_name: "v" + process.env.VERSION_NAME,
      name: "Jelajah Riau Android v" + process.env.VERSION_NAME + " (Build " + process.env.VERSION_CODE + ")",
      application_id: "id.ac.jelajahriau.jelajah_riau",
      min_sdk: 24,
      target_sdk: 36,
      published_at: process.env.PUBLISHED_AT,
      distribution: "cloudflare-static-assets",
      body: [
        "### Rilis Resmi Android v" + process.env.VERSION_NAME,
        "- Direktori lengkap **12 Kabupaten/Kota** Provinsi Riau dalam 3 koridor geografis (Pesisir, Sungai, Hulu).",
        "- **Kecamatan Explorer** mencakup **172 Kecamatan** resmi Badan Informasi Geospasial (BIG) beserta kode Kemendagri dan peta terklaster.",
        "- Peta interaktif **OpenStreetMap**, pintasan navigasi Google Maps, dan prakiraan cuaca aktual **OpenWeather** tervalidasi poligon batas Provinsi Riau.",
        "- Koleksi **Favorit offline-first** berbasis SQLite lokal dengan sinkronisasi lintas perangkat ke Jelajah Riau Web.",
        "- Autentikasi produksi menggunakan Email terverifikasi maupun **Google Sign-In**, ikon adaptif resmi Lancang Kuning, serta penandatanganan keystore rilis resmi (APK Signature Scheme v2).",
      ].join("\n"),
      assets,
    };
    fs.writeFileSync(process.env.OUT_MANIFEST, JSON.stringify(manifest, null, 2) + "\n", "utf8");
  '
  echo "✓ Bundled Signed Release APK(s) + generated build/site/download/release.json (v${VERSION_NAME})"
elif [[ "$REQUIRE_APK" == "1" ]]; then
  echo "ERROR: REQUIRE_APK=1 but signed release APK not found in APK_DIST_DIR='${APK_DIST_DIR}'." >&2
  exit 1
fi

echo "=== [4/4] Verifying assembled build/site/ layout ==="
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
