/**
 * Jelajah Riau — Public Homepage Landing Page Client Entry
 *
 * Reuses the shared lightweight Three.js Ambient Canopy module from
 * `/download/canopy-scene.js` so `/` and `/download` share the exact same
 * botanical atmosphere, reduced-motion respect, and static SVG fallback.
 */

import { initCanopyScene } from '/download/canopy-scene.js';

function bootstrap() {
  initCanopyScene({
    heroEl: document.getElementById('hero-canopy'),
    canvasEl: document.getElementById('canopyCanvas'),
    toggleBtn: document.getElementById('canopyMotionToggle'),
  });
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', bootstrap, { once: true });
} else {
  bootstrap();
}
