/**
 * Ambient Canopy Parallax & Sway (Lightweight Three.js Scene)
 *
 * Renders soft swaying tropical rainforest frond silhouettes, drifting mist
 * ribbons, and subtle golden-ivory dew particles behind the Hero content.
 *
 * Guardrails:
 * - Lazy-loads pinned Three.js module via importmap + SRI after initial paint.
 * - Keeps crisp static SVG canopy fallback visible if WebGL/CDN is unavailable
 *   or when prefers-reduced-motion is active.
 * - Caps DPR <= 1.5, pauses automatically when tab is hidden or hero leaves
 *   the viewport, and exposes a clean Pause/Play control.
 */

function supportsWebGL() {
  try {
    const probe = document.createElement('canvas');
    const gl =
      probe.getContext('webgl2', { powerPreference: 'low-power' }) ||
      probe.getContext('webgl', { powerPreference: 'low-power' });
    if (!gl) return false;
    const loseExt = gl.getExtension('WEBGL_lose_context');
    if (loseExt) loseExt.loseContext();
    return true;
  } catch {
    return false;
  }
}

function createSoftRadialTexture(THREE, innerRgba, outerRgba) {
  const size = 64;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d');
  if (!ctx) return null;

  const half = size / 2;
  const gradient = ctx.createRadialGradient(half, half, 1, half, half, half);
  gradient.addColorStop(0, innerRgba);
  gradient.addColorStop(0.45, outerRgba);
  gradient.addColorStop(1, 'rgba(0, 0, 0, 0)');

  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, size, size);

  const texture = new THREE.CanvasTexture(canvas);
  texture.needsUpdate = true;
  return texture;
}

function createLeafletGeometry(THREE, length, width, curve) {
  const shape = new THREE.Shape();
  shape.moveTo(0, 0);
  shape.quadraticCurveTo(
    length * 0.45,
    width + curve,
    length,
    curve * 0.6
  );
  shape.quadraticCurveTo(
    length * 0.45,
    -width * 0.72 + curve * 0.5,
    0,
    0
  );
  return new THREE.ShapeGeometry(shape, 10);
}

function createFrondCluster(THREE, options) {
  const {
    leafCount,
    baseColor,
    accentColor,
    opacity,
    direction,
    scale,
    spreadAngle,
  } = options;

  const group = new THREE.Group();
  const baseMaterial = new THREE.MeshBasicMaterial({
    color: baseColor,
    transparent: true,
    opacity,
    depthWrite: false,
    side: THREE.DoubleSide,
  });

  const accentMaterial = new THREE.MeshBasicMaterial({
    color: accentColor,
    transparent: true,
    opacity: opacity * 0.32,
    depthWrite: false,
    side: THREE.DoubleSide,
  });

  for (let i = 0; i < leafCount; i += 1) {
    const t = leafCount === 1 ? 0.5 : i / (leafCount - 1);
    const length = (0.34 + Math.sin(t * Math.PI) * 0.28) * scale;
    const width = (0.048 + Math.sin(t * Math.PI) * 0.032) * scale;
    const curve = (0.06 + t * 0.08) * scale * (direction < 0 ? -1 : 1);

    const geom = createLeafletGeometry(THREE, length * direction, width, curve);
    const leaf = new THREE.Mesh(geom, i % 3 === 1 ? accentMaterial : baseMaterial);

    const angle = (t - 0.5) * spreadAngle;
    leaf.rotation.z = angle;
    leaf.position.set(0, (t - 0.5) * 0.08 * scale, i * 0.002);
    leaf.userData = {
      baseRot: angle,
      phase: i * 0.75,
      amp: 0.018 + (i % 3) * 0.006,
    };

    group.add(leaf);
  }

  return group;
}

export function initCanopyScene({ heroEl, canvasEl, toggleBtn }) {
  if (!heroEl || !canvasEl) return;

  const motionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
  let userPaused = motionQuery.matches;
  let isHeroVisible = true;
  let isTabVisible = !document.hidden;
  let threeReady = false;
  let threeLoading = false;
  let threeUnavailable = false;
  let rafId = null;

  let renderer = null;
  let scene = null;
  let camera = null;
  let aspect = 16 / 9;

  const frondClusters = [];
  const mistLayers = [];
  let dewPoints = null;
  let dewBasePositions = null;

  const pointerTarget = { x: 0, y: 0 };
  const pointerCurrent = { x: 0, y: 0 };
  let scrollOffset = 0;
  let elapsedSeconds = 0;
  let lastFrameTime = 0;

  function updateMotionUi() {
    heroEl.classList.toggle('is-motion-paused', userPaused);
    if (!toggleBtn) return;

    if (userPaused) {
      toggleBtn.textContent = 'Putar';
      toggleBtn.setAttribute('aria-label', 'Putar animasi kanopi latar belakang');
    } else {
      toggleBtn.textContent = 'Jeda';
      toggleBtn.setAttribute('aria-label', 'Jeda animasi kanopi latar belakang');
    }
  }

  function shouldAnimate() {
    return threeReady && !userPaused && isHeroVisible && isTabVisible;
  }

  function stopLoop() {
    if (rafId !== null) {
      cancelAnimationFrame(rafId);
      rafId = null;
    }
    lastFrameTime = 0;
  }

  function renderSingleFrame(deltaSeconds) {
    if (!renderer || !scene || !camera) return;

    elapsedSeconds += Math.min(deltaSeconds, 0.05);

    // Smoothly damp pointer parallax
    pointerCurrent.x += (pointerTarget.x - pointerCurrent.x) * 0.055;
    pointerCurrent.y += (pointerTarget.y - pointerCurrent.y) * 0.055;

    for (const cluster of frondClusters) {
      const { baseX, baseY, baseRot, swaySpeed, swayAmp, parallaxDepth } = cluster.userData;
      const sway = Math.sin(elapsedSeconds * swaySpeed + cluster.userData.phase) * swayAmp;
      cluster.rotation.z = baseRot + sway;
      cluster.position.x = baseX + pointerCurrent.x * parallaxDepth;
      cluster.position.y = baseY + pointerCurrent.y * (parallaxDepth * 0.65) + scrollOffset * (parallaxDepth * 0.85);

      for (const child of cluster.children) {
        if (child.userData && typeof child.userData.baseRot === 'number') {
          child.rotation.z =
            child.userData.baseRot +
            Math.sin(elapsedSeconds * (swaySpeed * 1.25) + child.userData.phase) * child.userData.amp;
        }
      }
    }

    for (const mist of mistLayers) {
      const { baseX, baseY, speed, ampX, parallaxDepth } = mist.userData;
      mist.position.x =
        baseX +
        Math.sin(elapsedSeconds * speed + mist.userData.phase) * ampX +
        pointerCurrent.x * parallaxDepth;
      mist.position.y = baseY + scrollOffset * (parallaxDepth * 0.5);
    }

    if (dewPoints && dewBasePositions) {
      const attr = dewPoints.geometry.getAttribute('position');
      const arr = attr.array;
      const count = arr.length / 3;
      for (let i = 0; i < count; i += 1) {
        const idx = i * 3;
        const bx = dewBasePositions[idx];
        const by = dewBasePositions[idx + 1];
        const driftX = Math.sin(elapsedSeconds * 0.35 + i * 1.3) * 0.035;
        const driftY = ((elapsedSeconds * 0.028 + i * 0.17) % 0.42) - 0.21;
        arr[idx] = bx + driftX + pointerCurrent.x * 0.03;
        arr[idx + 1] = by + driftY + pointerCurrent.y * 0.02;
      }
      attr.needsUpdate = true;
    }

    renderer.render(scene, camera);
  }

  function frameLoop(now) {
    if (!shouldAnimate()) {
      stopLoop();
      return;
    }

    const delta = lastFrameTime ? (now - lastFrameTime) / 1000 : 0.016;
    lastFrameTime = now;
    renderSingleFrame(delta);
    rafId = requestAnimationFrame(frameLoop);
  }

  function startLoop() {
    if (!shouldAnimate() || rafId !== null) return;
    lastFrameTime = performance.now();
    rafId = requestAnimationFrame(frameLoop);
  }

  function updateLayoutPositions() {
    if (!renderer || !camera) return;
    const rect = heroEl.getBoundingClientRect();
    const width = Math.max(1, Math.round(rect.width));
    const height = Math.max(1, Math.round(rect.height));

    aspect = width / height;
    camera.left = -aspect;
    camera.right = aspect;
    camera.top = 1;
    camera.bottom = -1;
    camera.updateProjectionMatrix();

    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.5));
    renderer.setSize(width, height, false);

    // Anchor peripheral canopy clusters proportionally to viewport aspect
    if (frondClusters.length >= 4) {
      frondClusters[0].userData.baseX = aspect + 0.08;
      frondClusters[0].userData.baseY = 0.88;

      frondClusters[1].userData.baseX = aspect + 0.04;
      frondClusters[1].userData.baseY = -0.84;

      frondClusters[2].userData.baseX = -aspect - 0.06;
      frondClusters[2].userData.baseY = -0.86;

      frondClusters[3].userData.baseX = aspect * 0.56;
      frondClusters[3].userData.baseY = 1.02;
    }

    renderSingleFrame(0);
  }

  async function loadAndBootThree() {
    if (threeReady || threeLoading || threeUnavailable) return;
    if (!supportsWebGL()) {
      threeUnavailable = true;
      return;
    }

    threeLoading = true;
    try {
      const THREE = await import('three');

      renderer = new THREE.WebGLRenderer({
        canvas: canvasEl,
        alpha: true,
        antialias: false,
        powerPreference: 'low-power',
        depth: false,
        stencil: false,
      });
      renderer.setClearColor(0x000000, 0);

      scene = new THREE.Scene();
      camera = new THREE.OrthographicCamera(-aspect, aspect, 1, -1, 0.1, 10);
      camera.position.z = 5;

      // 1. Overhanging top-right tropical canopy fronds
      const topRightCluster = createFrondCluster(THREE, {
        leafCount: 6,
        baseColor: 0x1d5c47,
        accentColor: 0xd6a84b,
        opacity: 0.56,
        direction: -1,
        scale: 1.42,
        spreadAngle: 1.15,
      });
      topRightCluster.userData = {
        baseX: aspect + 0.08,
        baseY: 0.88,
        baseRot: 0.36,
        swaySpeed: 0.52,
        swayAmp: 0.032,
        phase: 0.2,
        parallaxDepth: 0.065,
      };
      scene.add(topRightCluster);
      frondClusters.push(topRightCluster);

      // 2. Bottom-right deep foreground rainforest fronds
      const bottomRightCluster = createFrondCluster(THREE, {
        leafCount: 7,
        baseColor: 0x0a291f,
        accentColor: 0x2a6c55,
        opacity: 0.72,
        direction: -1,
        scale: 1.35,
        spreadAngle: 1.25,
      });
      bottomRightCluster.userData = {
        baseX: aspect + 0.04,
        baseY: -0.84,
        baseRot: -0.42,
        swaySpeed: 0.44,
        swayAmp: 0.028,
        phase: 1.8,
        parallaxDepth: 0.082,
      };
      scene.add(bottomRightCluster);
      frondClusters.push(bottomRightCluster);

      // 3. Quiet bottom-left forest silhouette (stays below hero copy)
      const bottomLeftCluster = createFrondCluster(THREE, {
        leafCount: 5,
        baseColor: 0x071d16,
        accentColor: 0x1c5340,
        opacity: 0.54,
        direction: 1,
        scale: 0.95,
        spreadAngle: 0.95,
      });
      bottomLeftCluster.userData = {
        baseX: -aspect - 0.06,
        baseY: -0.86,
        baseRot: 0.34,
        swaySpeed: 0.38,
        swayAmp: 0.024,
        phase: 3.1,
        parallaxDepth: 0.055,
      };
      scene.add(bottomLeftCluster);
      frondClusters.push(bottomLeftCluster);

      // 4. Upper mid-right soft distant canopy depth behind Malay Arch
      const distantArchCluster = createFrondCluster(THREE, {
        leafCount: 5,
        baseColor: 0x144435,
        accentColor: 0xd6a84b,
        opacity: 0.34,
        direction: -1,
        scale: 1.05,
        spreadAngle: 0.85,
      });
      distantArchCluster.userData = {
        baseX: aspect * 0.56,
        baseY: 1.02,
        baseRot: 1.08,
        swaySpeed: 0.34,
        swayAmp: 0.022,
        phase: 4.5,
        parallaxDepth: 0.038,
      };
      scene.add(distantArchCluster);
      frondClusters.push(distantArchCluster);

      // 5. Soft drifting rainforest mist bands
      const mistTexture = createSoftRadialTexture(
        THREE,
        'rgba(220, 236, 229, 0.16)',
        'rgba(43, 110, 87, 0.07)'
      );
      if (mistTexture) {
        const mistSpecs = [
          { x: 0.55, y: -0.58, w: 2.3, h: 0.72, speed: 0.22, ampX: 0.16, phase: 0.4, depth: 0.032 },
          { x: -0.35, y: -0.74, w: 2.6, h: 0.65, speed: 0.18, ampX: 0.18, phase: 2.3, depth: 0.024 },
          { x: 0.92, y: 0.22, w: 1.7, h: 0.62, speed: 0.26, ampX: 0.12, phase: 4.1, depth: 0.04 },
        ];

        for (const spec of mistSpecs) {
          const mesh = new THREE.Mesh(
            new THREE.PlaneGeometry(spec.w, spec.h),
            new THREE.MeshBasicMaterial({
              map: mistTexture,
              transparent: true,
              opacity: 0.85,
              depthWrite: false,
            })
          );
          mesh.userData = {
            baseX: spec.x,
            baseY: spec.y,
            speed: spec.speed,
            ampX: spec.ampX,
            phase: spec.phase,
            parallaxDepth: spec.depth,
          };
          mesh.position.set(spec.x, spec.y, -0.5);
          scene.add(mesh);
          mistLayers.push(mesh);
        }
      }

      // 6. Subtle sunlit golden-ivory dew motes
      const dewTexture = createSoftRadialTexture(
        THREE,
        'rgba(232, 196, 114, 0.95)',
        'rgba(214, 168, 75, 0.32)'
      );
      const dewCount = 22;
      const positions = new Float32Array(dewCount * 3);
      dewBasePositions = new Float32Array(dewCount * 3);

      for (let i = 0; i < dewCount; i += 1) {
        // Keep most motes framed around center-right stage & upper foliage
        const rx = -0.15 + ((i * 0.37) % 1.85);
        const ry = -0.75 + ((i * 0.29) % 1.55);
        positions[i * 3] = rx;
        positions[i * 3 + 1] = ry;
        positions[i * 3 + 2] = 0.25;

        dewBasePositions[i * 3] = rx;
        dewBasePositions[i * 3 + 1] = ry;
        dewBasePositions[i * 3 + 2] = 0.25;
      }

      const dewGeom = new THREE.BufferGeometry();
      dewGeom.setAttribute('position', new THREE.BufferAttribute(positions, 3));
      const dewMat = new THREE.PointsMaterial({
        size: 13,
        sizeAttenuation: false,
        map: dewTexture || undefined,
        color: 0xe8c472,
        transparent: true,
        opacity: 0.58,
        depthWrite: false,
      });

      dewPoints = new THREE.Points(dewGeom, dewMat);
      scene.add(dewPoints);

      canvasEl.addEventListener(
        'webglcontextlost',
        (event) => {
          event.preventDefault();
          stopLoop();
          threeReady = false;
          heroEl.classList.remove('has-three-active');
        },
        false
      );

      threeReady = true;
      updateLayoutPositions();
      heroEl.classList.add('has-three-active');

      if (shouldAnimate()) {
        startLoop();
      }
    } catch {
      // Static SVG canopy fallback remains gracefully active without console errors.
      threeUnavailable = true;
    } finally {
      threeLoading = false;
    }
  }

  function scheduleLazyInit() {
    if (userPaused || threeReady || threeLoading || threeUnavailable) return;

    const trigger = () => {
      if (!userPaused && isHeroVisible && isTabVisible) {
        loadAndBootThree();
      }
    };

    if (typeof window.requestIdleCallback === 'function') {
      window.requestIdleCallback(trigger, { timeout: 1200 });
    } else {
      window.setTimeout(trigger, 220);
    }
  }

  // Pointer parallax (subtle, hero-scoped)
  heroEl.addEventListener(
    'pointermove',
    (event) => {
      if (userPaused || !threeReady) return;
      const rect = heroEl.getBoundingClientRect();
      if (!rect.width || !rect.height) return;
      const nx = ((event.clientX - rect.left) / rect.width) * 2 - 1;
      const ny = -(((event.clientY - rect.top) / rect.height) * 2 - 1);
      pointerTarget.x = Math.max(-1, Math.min(1, nx));
      pointerTarget.y = Math.max(-1, Math.min(1, ny));
    },
    { passive: true }
  );

  heroEl.addEventListener(
    'pointerleave',
    () => {
      pointerTarget.x = 0;
      pointerTarget.y = 0;
    },
    { passive: true }
  );

  // Subtle vertical scroll parallax while hero is visible
  window.addEventListener(
    'scroll',
    () => {
      if (!isHeroVisible || userPaused) return;
      const rect = heroEl.getBoundingClientRect();
      const progress = Math.max(-1, Math.min(1, -rect.top / Math.max(1, rect.height)));
      scrollOffset = progress * 0.45;
    },
    { passive: true }
  );

  // Pause when hero leaves viewport
  if (typeof window.IntersectionObserver === 'function') {
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          isHeroVisible = entry.isIntersecting;
        }
        if (shouldAnimate()) {
          startLoop();
        } else {
          stopLoop();
        }
      },
      { threshold: 0.02 }
    );
    observer.observe(heroEl);
  }

  // Pause when tab is hidden
  document.addEventListener('visibilitychange', () => {
    isTabVisible = !document.hidden;
    if (shouldAnimate()) {
      startLoop();
    } else {
      stopLoop();
    }
  });

  // Resize tracking
  if (typeof window.ResizeObserver === 'function') {
    const resizeObserver = new ResizeObserver(() => {
      if (threeReady) updateLayoutPositions();
    });
    resizeObserver.observe(heroEl);
  } else {
    window.addEventListener('resize', () => {
      if (threeReady) updateLayoutPositions();
    });
  }

  // Respond to OS reduced-motion preference changes
  const handleMotionChange = (event) => {
    if (event.matches) {
      userPaused = true;
      stopLoop();
    } else {
      userPaused = false;
      if (threeReady) {
        startLoop();
      } else {
        scheduleLazyInit();
      }
    }
    updateMotionUi();
  };

  if (typeof motionQuery.addEventListener === 'function') {
    motionQuery.addEventListener('change', handleMotionChange);
  }

  // Manual Pause/Play button control
  if (toggleBtn) {
    toggleBtn.addEventListener('click', () => {
      userPaused = !userPaused;
      updateMotionUi();
      if (userPaused) {
        stopLoop();
      } else if (threeReady) {
        startLoop();
      } else {
        loadAndBootThree();
      }
    });
  }

  updateMotionUi();
  scheduleLazyInit();
}
