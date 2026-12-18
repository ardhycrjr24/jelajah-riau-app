/**
 * Jelajah Riau — Download Page Client Logic
 *
 * Responsibilities:
 * 1. Fetch public GitHub Releases API (latest) without any token.
 * 2. Dynamically render version, publish date, APK size, real direct APK URL,
 *    and safely parsed Markdown changelog (zero innerHTML).
 * 3. Handle loading, 404/unavailable, and network/API error states honestly
 *    without fabricating version numbers, sizes, checksums, or changelogs.
 * 4. Operate native <dialog> modals (Download Confirmation + Gallery Lightbox)
 *    with progressive light-dismiss fallback and clean focus restoration.
 * 5. Wire interactive Hero screenshot switcher and lazy Three.js canopy scene.
 */

import { initCanopyScene } from '/download/canopy-scene.js';

const LOCAL_RELEASE_MANIFEST = '/download/release.json';
const GITHUB_RELEASE_API =
  'https://api.github.com/repos/ardhycrjr24/jelajah-riau-app/releases/latest';
const REQUEST_TIMEOUT_MS = 12000;

const HERO_MODES = {
  default: {
    primarySrc: '/download/assets/screenshots/android-home.png',
    primaryAlt:
      'Tangkapan layar Beranda aplikasi Android Jelajah Riau menampilkan sorotan Istana Siak dan daftar wilayah',
    secondarySrc: '/download/assets/screenshots/android-detail-cuaca-peta.png',
    secondaryAlt:
      'Tangkapan layar detail Kabupaten Bengkalis dengan cuaca aktual OpenWeather dan peta OpenStreetMap di Android',
  },
  map: {
    primarySrc: '/download/assets/screenshots/android-explorer-peta-172.png',
    primaryAlt:
      'Tangkapan layar Kecamatan Explorer pada aplikasi Android menampilkan peta interaktif 172 kecamatan Provinsi Riau',
    secondarySrc: '/download/assets/screenshots/android-profil.png',
    secondaryAlt:
      'Tangkapan layar tab Profil akun Penjelajah Riau dengan tombol edit nama dan sesi aman di Android',
  },
};

let activeRelease = null;
let activeFetchController = null;

function formatBytes(bytes) {
  if (typeof bytes !== 'number' || !Number.isFinite(bytes) || bytes <= 0) {
    return '—';
  }
  const mb = bytes / (1024 * 1024);
  if (mb >= 1) {
    return `${new Intl.NumberFormat('id-ID', {
      minimumFractionDigits: 1,
      maximumFractionDigits: 1,
    }).format(mb)} MB`;
  }
  const kb = bytes / 1024;
  return `${new Intl.NumberFormat('id-ID', {
    maximumFractionDigits: 0,
  }).format(kb)} KB`;
}

function formatIndonesianDate(isoString) {
  if (typeof isoString !== 'string' || !isoString.trim()) return '—';
  const date = new Date(isoString);
  if (Number.isNaN(date.getTime())) return '—';

  return new Intl.DateTimeFormat('id-ID', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(date);
}

function isValidDownloadUrl(rawUrl) {
  if (typeof rawUrl !== 'string' || !rawUrl.trim()) return false;
  const trimmed = rawUrl.trim();
  // Izinkan path same-origin aman untuk distribusi APK langsung di jelajahriau.web.id/download/releases/
  if (
    trimmed.startsWith('/download/releases/') &&
    !trimmed.startsWith('//') &&
    !trimmed.includes('..') &&
    !trimmed.includes('\\') &&
    trimmed.toLowerCase().endsWith('.apk')
  ) {
    return true;
  }
  try {
    const parsed = new URL(trimmed);
    return parsed.protocol === 'https:';
  } catch {
    return false;
  }
}

function pickApkAssets(assets) {
  if (!Array.isArray(assets)) return { primary: null, secondary: null };

  const validApks = assets.filter(
    (asset) =>
      asset &&
      typeof asset.name === 'string' &&
      asset.name.toLowerCase().endsWith('.apk') &&
      isValidDownloadUrl(asset.browser_download_url)
  );

  if (validApks.length === 0) return { primary: null, secondary: null };

  const releaseOnly = validApks.filter(
    (asset) => !asset.name.toLowerCase().includes('debug')
  );
  const candidates = releaseOnly.length > 0 ? releaseOnly : validApks;

  const arm64 = candidates.find((asset) =>
    asset.name.toLowerCase().includes('arm64')
  );
  const universal = candidates.find(
    (asset) =>
      !asset.name.toLowerCase().includes('armeabi') &&
      !asset.name.toLowerCase().includes('x86')
  );
  const primary = arm64 || universal || candidates[0];

  const secondary =
    candidates.find(
      (asset) =>
        asset !== primary && asset.name.toLowerCase().includes('armeabi-v7a')
    ) || null;

  return { primary, secondary };
}

function setAllText(selector, value) {
  document.querySelectorAll(selector).forEach((el) => {
    el.textContent = value;
  });
}

/**
 * Safely appends inline Markdown tokens (**bold** and `code`) using pure DOM
 * text nodes (never innerHTML), preventing HTML or script injection.
 */
function appendSafeInlineTokens(parent, rawText) {
  const pattern = /(\*\*[^*]+\*\*|`[^`]+`)/g;
  let lastIndex = 0;
  let match = pattern.exec(rawText);

  while (match !== null) {
    if (match.index > lastIndex) {
      parent.appendChild(
        document.createTextNode(rawText.slice(lastIndex, match.index))
      );
    }

    const token = match[0];
    if (token.startsWith('**') && token.endsWith('**') && token.length > 4) {
      const strong = document.createElement('strong');
      strong.textContent = token.slice(2, -2);
      parent.appendChild(strong);
    } else if (token.startsWith('`') && token.endsWith('`') && token.length > 2) {
      const code = document.createElement('code');
      code.textContent = token.slice(1, -1);
      parent.appendChild(code);
    } else {
      parent.appendChild(document.createTextNode(token));
    }

    lastIndex = match.index + token.length;
    match = pattern.exec(rawText);
  }

  if (lastIndex < rawText.length) {
    parent.appendChild(document.createTextNode(rawText.slice(lastIndex)));
  }
}

/**
 * Safely converts GitHub Release Markdown body to semantic DOM nodes.
 * Zero innerHTML usage.
 */
function buildSafeChangelogFragment(markdownBody) {
  const container = document.createElement('div');
  container.className = 'changelog-notes';

  const cleaned = typeof markdownBody === 'string' ? markdownBody.trim() : '';
  if (!cleaned) {
    const emptyNote = document.createElement('p');
    emptyNote.textContent = 'Tidak ada catatan perubahan tambahan pada rilis ini.';
    container.appendChild(emptyNote);
    return container;
  }

  const lines = cleaned.replace(/\r\n/g, '\n').split('\n');
  let activeList = null;

  const flushList = () => {
    if (activeList) {
      container.appendChild(activeList);
      activeList = null;
    }
  };

  for (const rawLine of lines) {
    const line = rawLine.trim();
    if (!line) {
      flushList();
      continue;
    }

    const headingMatch = line.match(/^#{1,6}\s+(.+)$/);
    if (headingMatch) {
      flushList();
      const heading = document.createElement('h3');
      heading.textContent = headingMatch[1].trim();
      container.appendChild(heading);
      continue;
    }

    const bulletMatch = line.match(/^(?:[-*•]|\d+\.)\s+(.+)$/);
    if (bulletMatch) {
      if (!activeList) {
        activeList = document.createElement('ul');
      }
      const li = document.createElement('li');
      appendSafeInlineTokens(li, bulletMatch[1].trim());
      activeList.appendChild(li);
      continue;
    }

    flushList();
    const paragraph = document.createElement('p');
    appendSafeInlineTokens(paragraph, line);
    container.appendChild(paragraph);
  }

  flushList();
  return container;
}

function buildChangelogStateBox({ title, description, isError = false, showRetry = false }) {
  const box = document.createElement('div');
  box.className = isError ? 'changelog-state-box is-error' : 'changelog-state-box';

  const heading = document.createElement('p');
  heading.className = 'changelog-state-title';
  heading.textContent = title;
  box.appendChild(heading);

  const desc = document.createElement('p');
  desc.className = 'changelog-state-desc';
  desc.textContent = description;
  box.appendChild(desc);

  if (showRetry) {
    const retryBtn = document.createElement('button');
    retryBtn.type = 'button';
    retryBtn.className = 'btn-changelog-retry';
    retryBtn.textContent = isError ? 'Coba Muat Ulang' : 'Periksa Ulang Rilis';
    retryBtn.addEventListener('click', () => {
      fetchLatestRelease();
    });
    box.appendChild(retryBtn);
  }

  return box;
}

function setDownloadTriggersState({ enabled, busy, primaryLabel, navLabel }) {
  document.querySelectorAll('[data-download-trigger]').forEach((btn) => {
    btn.disabled = !enabled;
    btn.setAttribute('aria-disabled', enabled ? 'false' : 'true');
    btn.setAttribute('aria-busy', busy ? 'true' : 'false');

    const labelEl = btn.querySelector('[data-download-label]');
    if (labelEl) {
      labelEl.textContent = primaryLabel;
    } else {
      btn.textContent = navLabel;
    }
  });
}

function renderReleaseLoading() {
  activeRelease = null;
  setDownloadTriggersState({
    enabled: false,
    busy: true,
    primaryLabel: 'Memeriksa Rilis APK…',
    navLabel: 'Memeriksa…',
  });

  setAllText('[data-release-version]', 'Memuat…');
  setAllText('[data-release-size]', '—');
  setAllText('[data-release-date]', '—');
  setAllText('[data-release-status]', 'Memeriksa…');
  setAllText('[data-release-name]', 'Memeriksa rilis terbaru…');
  setAllText('[data-release-filename]', 'Menunggu data rilis');
  setAllText('[data-release-digest]', 'Halaman resmi jelajahriau.web.id/download');

  const heroAlert = document.getElementById('heroReleaseAlert');
  if (heroAlert) {
    heroAlert.hidden = true;
    heroAlert.classList.remove('is-error');
    heroAlert.textContent = '';
  }

  const retryBtn = document.getElementById('retryReleaseBtn');
  if (retryBtn) retryBtn.hidden = true;

  const integrityNote = document.getElementById('releaseIntegrityNote');
  if (integrityNote) {
    integrityNote.textContent =
      'Memeriksa ketersediaan paket APK resmi dari server rilis…';
  }

  const changelogEl = document.getElementById('changelogContent');
  if (changelogEl) {
    changelogEl.replaceChildren(
      buildChangelogStateBox({
        title: 'Memuat catatan rilis…',
        description:
          'Mengambil versi terbaru dan daftar pembaruan dari rilis resmi Jelajah Riau.',
      })
    );
  }
}

function renderReleaseAvailable(release) {
  activeRelease = release;

  setDownloadTriggersState({
    enabled: true,
    busy: false,
    primaryLabel: 'Download APK Android',
    navLabel: 'Unduh APK',
  });

  setAllText('[data-release-version]', release.version);
  setAllText('[data-release-size]', release.sizeFormatted);
  setAllText('[data-release-date]', release.publishedDate);
  setAllText('[data-release-status]', 'Tersedia untuk diunduh');
  setAllText(
    '[data-release-name]',
    release.releaseName || 'Rilis resmi Android Jelajah Riau'
  );
  setAllText('[data-release-filename]', release.assetName);

  const digestLabel = release.digest
    ? `Digest: ${release.digest.slice(0, 24)}…`
    : 'Unduhan langsung APK resmi Jelajah Riau';
  setAllText('[data-release-digest]', digestLabel);

  const heroAlert = document.getElementById('heroReleaseAlert');
  if (heroAlert) {
    heroAlert.hidden = true;
    heroAlert.classList.remove('is-error');
    heroAlert.textContent = '';
  }

  const retryBtn = document.getElementById('retryReleaseBtn');
  if (retryBtn) retryBtn.hidden = true;

  const integrityNote = document.getElementById('releaseIntegrityNote');
  if (integrityNote) {
    integrityNote.textContent = release.digest
      ? `Berkas ${release.assetName} (${release.digest}) siap diunduh langsung dari jelajahriau.web.id/download.`
      : `Berkas ${release.assetName} (${release.sizeFormatted}) siap diunduh langsung tanpa membuka repositori kode.`;
  }

  const changelogEl = document.getElementById('changelogContent');
  if (changelogEl) {
    const head = document.createElement('div');
    head.className = 'changelog-release-head';

    const versionSpan = document.createElement('span');
    versionSpan.className = 'changelog-version';
    versionSpan.textContent = release.version;
    head.appendChild(versionSpan);

    const datePill = document.createElement('span');
    datePill.className = 'changelog-date-pill';
    datePill.textContent = release.publishedDate;
    head.appendChild(datePill);

    const notesFragment = buildSafeChangelogFragment(release.body);
    changelogEl.replaceChildren(head, notesFragment);
  }
}

function renderReleaseUnavailable(detailMessage) {
  activeRelease = null;

  setDownloadTriggersState({
    enabled: false,
    busy: false,
    primaryLabel: 'Aplikasi Belum Tersedia',
    navLabel: 'Belum Tersedia',
  });

  setAllText('[data-release-version]', 'Belum tersedia');
  setAllText('[data-release-size]', '—');
  setAllText('[data-release-date]', '—');
  setAllText('[data-release-status]', 'Belum dipublikasikan');
  setAllText('[data-release-name]', 'Menunggu publikasi rilis APK resmi');
  setAllText('[data-release-filename]', 'Belum ada berkas .apk');
  setAllText('[data-release-digest]', 'Halaman resmi jelajahriau.web.id/download');

  const heroAlert = document.getElementById('heroReleaseAlert');
  if (heroAlert) {
    heroAlert.hidden = false;
    heroAlert.classList.remove('is-error');
    heroAlert.textContent =
      detailMessage ||
      'Aplikasi belum tersedia untuk diunduh saat ini. Rilis resmi APK Android Jelajah Riau belum dipublikasikan.';
  }

  const retryBtn = document.getElementById('retryReleaseBtn');
  if (retryBtn) retryBtn.hidden = false;

  const integrityNote = document.getElementById('releaseIntegrityNote');
  if (integrityNote) {
    integrityNote.textContent =
      'Belum ada berkas APK resmi yang dipublikasikan. Silakan periksa kembali nanti atau gunakan versi Web Jelajah Riau.';
  }

  const changelogEl = document.getElementById('changelogContent');
  if (changelogEl) {
    changelogEl.replaceChildren(
      buildChangelogStateBox({
        title: 'Aplikasi belum tersedia untuk diunduh',
        description:
          detailMessage ||
          'Belum ada rilis APK Android resmi yang dipublikasikan untuk saat ini. Catatan pembaruan dan tautan unduhan akan muncul otomatis segera setelah rilis tersedia.',
        isError: false,
        showRetry: true,
      })
    );
  }
}

function renderReleaseError(detailMessage) {
  activeRelease = null;

  setDownloadTriggersState({
    enabled: false,
    busy: false,
    primaryLabel: 'Gagal Memuat Rilis',
    navLabel: 'Gagal Memuat',
  });

  setAllText('[data-release-version]', 'Gagal memuat');
  setAllText('[data-release-size]', '—');
  setAllText('[data-release-date]', '—');
  setAllText('[data-release-status]', 'Gangguan koneksi API');
  setAllText('[data-release-name]', 'Tidak dapat menghubungi server rilis');
  setAllText('[data-release-filename]', 'Silakan coba muat ulang');
  setAllText('[data-release-digest]', 'Halaman resmi jelajahriau.web.id/download');

  const heroAlert = document.getElementById('heroReleaseAlert');
  if (heroAlert) {
    heroAlert.hidden = false;
    heroAlert.classList.add('is-error');
    heroAlert.textContent =
      detailMessage ||
      'Gagal memuat informasi rilis terbaru. Periksa koneksi internet Anda lalu tekan Muat Ulang Status Rilis.';
  }

  const retryBtn = document.getElementById('retryReleaseBtn');
  if (retryBtn) retryBtn.hidden = false;

  const integrityNote = document.getElementById('releaseIntegrityNote');
  if (integrityNote) {
    integrityNote.textContent =
      'Layanan informasi rilis tidak merespons saat ini. Anda dapat mencoba memeriksa ulang.';
  }

  const changelogEl = document.getElementById('changelogContent');
  if (changelogEl) {
    changelogEl.replaceChildren(
      buildChangelogStateBox({
        title: 'Gagal memuat informasi rilis',
        description:
          detailMessage ||
          'Terjadi kendala saat mengambil data rilis terbaru dari server. Silakan coba kembali beberapa saat lagi.',
        isError: true,
        showRetry: true,
      })
    );
  }
}

function parseReleasePayload(payload) {
  const { primary: apkAsset, secondary: secondaryAsset } = pickApkAssets(
    payload?.assets
  );
  if (!apkAsset) return null;

  const version =
    (typeof payload.tag_name === 'string' && payload.tag_name.trim()) ||
    (typeof payload.name === 'string' && payload.name.trim()) ||
    'Rilis Terbaru';

  const releaseName =
    typeof payload.name === 'string' && payload.name.trim()
      ? payload.name.trim()
      : '';

  const publishedDate = formatIndonesianDate(
    payload.published_at || payload.created_at
  );

  const digest =
    typeof apkAsset.digest === 'string' && apkAsset.digest.trim()
      ? apkAsset.digest.trim()
      : '';

  return {
    version,
    releaseName,
    publishedDate,
    assetName: apkAsset.name,
    sizeBytes: apkAsset.size,
    sizeFormatted: formatBytes(apkAsset.size),
    downloadUrl: apkAsset.browser_download_url,
    digest,
    secondaryAsset: secondaryAsset
      ? {
          name: secondaryAsset.name,
          sizeFormatted: formatBytes(secondaryAsset.size),
          downloadUrl: secondaryAsset.browser_download_url,
        }
      : null,
    body: typeof payload.body === 'string' ? payload.body : '',
  };
}

async function fetchLatestRelease() {
  if (activeFetchController) {
    activeFetchController.abort();
  }

  const controller = new AbortController();
  activeFetchController = controller;
  const timeoutId = window.setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS);

  renderReleaseLoading();

  try {
    // 1. Cek manifest rilis resmi same-origin (`/download/release.json`) terlebih dahulu
    //    agar unduhan langsung dari Cloudflare Edge aktif tanpa perlu membuka repo privat.
    try {
      const localRes = await fetch(LOCAL_RELEASE_MANIFEST, {
        method: 'GET',
        headers: { Accept: 'application/json' },
        cache: 'no-store',
        credentials: 'same-origin',
        signal: controller.signal,
      });
      if (localRes.ok) {
        const localPayload = await localRes.json();
        const parsedLocal = parseReleasePayload(localPayload);
        if (parsedLocal) {
          renderReleaseAvailable(parsedLocal);
          return;
        }
      }
    } catch (localErr) {
      if (localErr && localErr.name === 'AbortError') {
        throw localErr;
      }
      // Lanjut ke fallback GitHub Releases publik bila manifest lokal belum tersedia.
    }

    // 2. Fallback: cek GitHub Releases API publik (tanpa token)
    const response = await fetch(GITHUB_RELEASE_API, {
      method: 'GET',
      headers: {
        Accept: 'application/vnd.github+json',
      },
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
      signal: controller.signal,
    });

    if (response.status === 404) {
      renderReleaseUnavailable(
        'Aplikasi belum tersedia untuk diunduh. Rilis APK Android resmi Jelajah Riau belum dipublikasikan.'
      );
      return;
    }

    if (response.status === 403 || response.status === 429) {
      renderReleaseError(
        'Batas permintaan informasi rilis sedang penuh. Silakan tunggu beberapa saat lalu coba muat ulang.'
      );
      return;
    }

    if (!response.ok) {
      renderReleaseError(
        `Gagal memuat informasi rilis (HTTP ${response.status}). Silakan coba muat ulang beberapa saat lagi.`
      );
      return;
    }

    const payload = await response.json();
    const parsedRelease = parseReleasePayload(payload);

    if (!parsedRelease) {
      renderReleaseUnavailable(
        'Rilis ditemukan, namun berkas instalasi Android (.apk) belum tersedia untuk diunduh saat ini.'
      );
      return;
    }

    renderReleaseAvailable(parsedRelease);
  } catch (err) {
    if (err && err.name === 'AbortError') {
      // Only surface timeout error if this controller is still the active request
      if (activeFetchController === controller) {
        renderReleaseError(
          'Permintaan informasi rilis melebihi batas waktu. Periksa koneksi internet Anda lalu coba lagi.'
        );
      }
      return;
    }

    renderReleaseError(
      'Tidak dapat terhubung ke layanan rilis APK. Periksa koneksi internet Anda lalu coba muat ulang.'
    );
  } finally {
    window.clearTimeout(timeoutId);
    if (activeFetchController === controller) {
      activeFetchController = null;
    }
  }
}

/**
 * Configures native <dialog> close buttons, returnValue reset, and progressive
 * light-dismiss fallback for browsers without closedby="any" support.
 */
function setupNativeDialog(dialogEl, closeSelector) {
  if (!dialogEl) return;

  dialogEl.querySelectorAll(closeSelector).forEach((btn) => {
    btn.addEventListener('click', () => {
      if (dialogEl.open) dialogEl.close();
    });
  });

  dialogEl.addEventListener('close', () => {
    dialogEl.returnValue = '';
  });

  // Progressive fallback for browsers that do not yet support closedby="any"
  if (!('closedBy' in HTMLDialogElement.prototype)) {
    let pointerDownOutside = false;

    const isOutsideDialog = (event) => {
      const rect = dialogEl.getBoundingClientRect();
      return (
        event.clientX < rect.left ||
        event.clientX > rect.right ||
        event.clientY < rect.top ||
        event.clientY > rect.bottom
      );
    };

    dialogEl.addEventListener('pointerdown', (event) => {
      pointerDownOutside = event.target === dialogEl && isOutsideDialog(event);
    });

    dialogEl.addEventListener('pointerup', (event) => {
      if (pointerDownOutside && event.target === dialogEl && isOutsideDialog(event)) {
        dialogEl.close();
      }
      pointerDownOutside = false;
    });
  }
}

function initDownloadModal() {
  const modal = document.getElementById('downloadModal');
  const filenameEl = document.getElementById('modalApkFilename');
  const metaEl = document.getElementById('modalApkMeta');
  const statusEl = document.getElementById('modalDownloadStatus');
  const realLink = document.getElementById('modalRealDownloadLink');
  const altAbiEl = document.getElementById('modalAltAbi');

  if (!modal || !filenameEl || !metaEl || !statusEl || !realLink) return;

  setupNativeDialog(modal, '[data-close-modal]');

  const defaultReminder =
    'Setelah unduhan selesai di browser, buka berkas APK dari folder Unduhan lalu izinkan pemasangan dari sumber browser Anda jika diminta Android.';

  realLink.addEventListener('click', (event) => {
    if (!activeRelease || !isValidDownloadUrl(activeRelease.downloadUrl)) {
      event.preventDefault();
      return;
    }
    statusEl.textContent =
      'Unduhan berkas APK sedang dimulai melalui browser Anda. Setelah selesai, buka berkas dari folder Unduhan untuk memasang Jelajah Riau.';
  });

  document.querySelectorAll('[data-download-trigger]').forEach((trigger) => {
    trigger.addEventListener('click', () => {
      if (!activeRelease) return;

      filenameEl.textContent = activeRelease.assetName;

      const metaLines = [
        `Versi ${activeRelease.version} · Ukuran ${activeRelease.sizeFormatted}`,
        `Dipublikasikan ${activeRelease.publishedDate}`,
      ];
      if (activeRelease.digest) {
        const cleanDigest = activeRelease.digest.replace(/^sha256:/i, '');
        metaLines.push(`SHA-256: ${cleanDigest}`);
      }
      metaEl.textContent = metaLines.join('\n');

      statusEl.textContent = defaultReminder;
      realLink.href = activeRelease.downloadUrl;
      realLink.setAttribute('download', activeRelease.assetName);

      if (altAbiEl) {
        if (activeRelease.secondaryAsset) {
          altAbiEl.hidden = false;
          const prefix = document.createTextNode(
            'Menggunakan ponsel Android 32-bit lama? Unduh varian '
          );
          const altLink = document.createElement('a');
          altLink.href = activeRelease.secondaryAsset.downloadUrl;
          altLink.setAttribute('download', activeRelease.secondaryAsset.name);
          altLink.textContent = `armeabi-v7a (${activeRelease.secondaryAsset.sizeFormatted})`;
          altAbiEl.replaceChildren(prefix, altLink, document.createTextNode('.'));
        } else {
          altAbiEl.hidden = true;
          altAbiEl.replaceChildren();
        }
      }

      if (typeof modal.showModal === 'function') {
        modal.showModal();
      } else {
        window.location.assign(activeRelease.downloadUrl);
      }
    });
  });
}

function initGalleryLightbox() {
  const lightbox = document.getElementById('lightboxModal');
  const imgEl = document.getElementById('lightboxImg');
  const titleEl = document.getElementById('lightboxTitle');
  const captionEl = document.getElementById('lightboxCaption');

  if (!lightbox || !imgEl || !titleEl || !captionEl) return;

  setupNativeDialog(lightbox, '[data-close-lightbox]');

  document.querySelectorAll('[data-lightbox-src]').forEach((trigger) => {
    trigger.addEventListener('click', () => {
      const src = trigger.getAttribute('data-lightbox-src');
      const title = trigger.getAttribute('data-lightbox-title') || 'Pratinjau Aplikasi';
      const caption = trigger.getAttribute('data-lightbox-caption') || '';
      const thumbImg = trigger.querySelector('img');
      const alt = thumbImg ? thumbImg.alt : title;

      if (!src) return;

      imgEl.src = src;
      imgEl.alt = alt;
      titleEl.textContent = title;
      captionEl.textContent = caption;

      if (typeof lightbox.showModal === 'function') {
        lightbox.showModal();
      }
    });
  });
}

function initHeroModeSwitcher() {
  const heroEl = document.getElementById('hero-canopy');
  const stageEl = document.querySelector('.hero-stage');
  const primaryImg = document.getElementById('heroPhonePrimaryImg');
  const secondaryImg = document.getElementById('heroPhoneSecondaryImg');
  const defaultBtn = document.getElementById('heroModeDefaultBtn');
  const mapBtn = document.getElementById('heroModeMapBtn');

  if (!stageEl || !primaryImg || !secondaryImg || !defaultBtn || !mapBtn) return;

  const setMode = (modeKey, scrollToHeroIfOffscreen = false) => {
    const mode = HERO_MODES[modeKey] || HERO_MODES.default;
    stageEl.setAttribute('data-hero-mode', modeKey);

    primaryImg.src = mode.primarySrc;
    primaryImg.alt = mode.primaryAlt;
    secondaryImg.src = mode.secondarySrc;
    secondaryImg.alt = mode.secondaryAlt;

    const isDefault = modeKey === 'default';
    defaultBtn.classList.toggle('is-active', isDefault);
    defaultBtn.setAttribute('aria-pressed', isDefault ? 'true' : 'false');
    mapBtn.classList.toggle('is-active', !isDefault);
    mapBtn.setAttribute('aria-pressed', !isDefault ? 'true' : 'false');

    if (scrollToHeroIfOffscreen && heroEl) {
      const rect = heroEl.getBoundingClientRect();
      if (rect.bottom < 220) {
        const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        heroEl.scrollIntoView({
          behavior: prefersReduced ? 'auto' : 'smooth',
          block: 'start',
        });
      }
    }
  };

  defaultBtn.addEventListener('click', () => setMode('default', false));
  mapBtn.addEventListener('click', () => setMode('map', true));
}

function bootstrap() {
  initDownloadModal();
  initGalleryLightbox();
  initHeroModeSwitcher();

  const retryBtn = document.getElementById('retryReleaseBtn');
  if (retryBtn) {
    retryBtn.addEventListener('click', () => {
      fetchLatestRelease();
    });
  }

  initCanopyScene({
    heroEl: document.getElementById('hero-canopy'),
    canvasEl: document.getElementById('canopyCanvas'),
    toggleBtn: document.getElementById('canopyMotionToggle'),
  });

  fetchLatestRelease();
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', bootstrap, { once: true });
} else {
  bootstrap();
}
