/* ISTAK — hero: a product studio.
   One 202 bottle under softbox light; the headline lives inside the scene behind the bottle
   so it genuinely refracts through the glass. Falls back to the 2D knock-out hero if WebGL fails. */
import * as THREE from 'three';
import { buildBottle, radialTexture } from './bottle-model.js';

const hero = document.querySelector('.hero');
const canvas = document.querySelector('.hero__canvas');
const video = document.querySelector('.hero__video');
const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;

if (hero && canvas && !reduced) {
  video.dataset.skip = '1'; // main.js won't start the 2D hero film
  init().catch((e) => {
    console.warn('[hero3d] keeping the 2D hero', e);
    delete video.dataset.skip;
    hero.classList.remove('hero--3d');
    if (window.__istakEntered) video.play().catch(() => {});
  });
}

async function init() {
  const mobile = innerWidth < 820 || matchMedia('(pointer: coarse)').matches;

  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
  // resolution budget: glass refraction is the expensive part, so it renders at a reduced size
  let dpr = Math.min(devicePixelRatio, mobile ? 1.25 : 1.5);
  renderer.setPixelRatio(dpr);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.05;
  if ('transmissionResolutionScale' in renderer) renderer.transmissionResolutionScale = mobile ? 0.5 : 0.6;

  const INK = new THREE.Color('#0e0f10');
  const scene = new THREE.Scene();
  scene.background = INK;
  scene.environment = studioEnvironment(renderer);
  scene.environmentIntensity = 0;

  const camera = new THREE.PerspectiveCamera(22, 1, 0.1, 100);

  const key = new THREE.DirectionalLight(0xfff7ee, 0);
  key.position.set(-3.5, 5, 6);
  scene.add(key);

  /* bottle */
  const model = await buildBottle(renderer, { quality: mobile ? 'low' : 'high' });
  model.glassMat.envMapIntensity = 2.6;
  model.glassMat.thickness = 0.28;
  model.glassMat.attenuationDistance = 9;
  const rig = new THREE.Group();
  rig.add(model.group);
  scene.add(rig);

  /* floor: a faint neutral sheen under the bottle (a live mirror reflection cost a full second render of the glass) */
  const pool = null;
  const sheen = new THREE.Mesh(new THREE.PlaneGeometry(5, 5), new THREE.MeshBasicMaterial({
    map: radialTexture('rgba(220,220,215,.10)', 'rgba(220,220,215,.035)'), transparent: true, depthWrite: false,
    blending: THREE.AdditiveBlending, toneMapped: false,
  }));
  sheen.rotation.x = -Math.PI / 2;
  sheen.position.y = 0.001;
  scene.add(sheen);
  const shadow = new THREE.Mesh(new THREE.PlaneGeometry(2.8, 2.8), new THREE.MeshBasicMaterial({
    map: radialTexture('rgba(0,0,0,.9)', 'rgba(0,0,0,.45)'), transparent: true, depthWrite: false,
  }));
  shadow.rotation.x = -Math.PI / 2;
  shadow.position.y = 0.003;
  scene.add(shadow);

  /* backdrop: seamless graphite paper with a soft softbox spill (opaque, so the glass refracts it) */
  const halo = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.MeshBasicMaterial({ map: haloTexture(), toneMapped: false }));
  halo.position.set(0, 2.3, -3.6);
  scene.add(halo);

  /* headline inside the scene */
  await Promise.all([document.fonts.load('300 200px Zodiak'), document.fonts.load('italic 300 200px Zodiak')]).catch(() => {});
  const BACK_Z = -3.2;
  const lineDefs = (portrait) => (portrait
    ? [['Where', false], ['harmony', false], ['begins.', true]]
    : [['Where harmony', false], ['begins.', true]]);
  const lineGroup = new THREE.Group();
  lineGroup.position.z = BACK_Z;
  scene.add(lineGroup);
  let lines = [];
  let portrait = null;

  function buildLines(isPortrait) {
    lines.forEach((l) => { l.mesh.geometry.dispose(); l.mesh.material.map.dispose(); l.mesh.material.dispose(); lineGroup.remove(l.mesh); });
    lines = lineDefs(isPortrait).map(([text, italic], i) => {
      const { tex, w, h } = lineTexture(text, italic);
      // alpha-tested (opaque) so the glass's transmission pass can see — and bend — the type
      const mesh = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.MeshBasicMaterial({ map: tex, alphaTest: 0.35, toneMapped: false }));
      mesh.material.color.setScalar(0);
      lineGroup.add(mesh);
      return { mesh, w, h, italic, i };
    });
  }

  /* sizing */
  const tanH = () => Math.tan(THREE.MathUtils.degToRad(camera.fov / 2));
  let dist = 14;
  let lookY = 2.05;
  let viewW = 10;
  function resize() {
    const w = canvas.clientWidth, h = canvas.clientHeight;
    if (!w || !h) return;
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    const isPortrait = w / h < 0.85;
    camera.fov = isPortrait ? 30 : 22;
    camera.updateProjectionMatrix();
    const H = model.height;
    dist = H / (isPortrait ? 0.5 : 0.64) / (2 * tanH());
    lookY = isPortrait ? 2.0 : 2.12;
    if (isPortrait !== portrait) { portrait = isPortrait; buildLines(isPortrait); }
    // lay out the headline to ~92% of the visible width at the backdrop depth
    const dBack = dist - BACK_Z;
    const vh = 2 * dBack * tanH();
    viewW = vh * camera.aspect;
    const widest = Math.max(...lines.map((l) => l.w));
    const k = (viewW * (isPortrait ? 0.94 : 0.86)) / widest; // world units per canvas px
    // bottle silhouette projected onto the backdrop plane
    const toBack = (dist - BACK_Z) / dist;
    lines.forEach((l) => l.mesh.scale.set(l.w * k, l.h * k, 1));
    if (isPortrait) {
      // above the cork / behind the clear shoulder / behind the base
      const ys = [4.6, 3.05, 0.55];
      lines.forEach((l, i) => { l.baseX = 0; l.baseY = lookY + (ys[i] - lookY) * toBack; });
    } else {
      // headline runs behind the clear shoulder glass; "begins." sits beside the bottle
      const [l1, l2] = lines;
      l1.baseX = 0;
      l1.baseY = lookY + (3.02 - lookY) * toBack;
      const edge = 1.25 * toBack;
      l2.baseX = edge + (l2.w * k) / 2 - l2.h * k * 0.1;
      l2.baseY = lookY + (1.25 - lookY) * toBack;
    }
    halo.scale.set(viewW * 1.4, viewW * 1.4 / camera.aspect * 1.4, 1);
  }
  new ResizeObserver(resize).observe(canvas);
  resize();

  /* film overlay: a live mask of the bottle lets the film pour in, then the camera dives through */
  const vtex = new THREE.VideoTexture(video);
  vtex.colorSpace = THREE.SRGBColorSpace;
  const maskRT = new THREE.WebGLRenderTarget(2, 2, { depthBuffer: true });
  const maskMat = new THREE.MeshBasicMaterial({ color: 0xffffff, side: THREE.DoubleSide });
  const ortho = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const overlayScene = new THREE.Scene();
  const ou = {
    tMask: { value: maskRT.texture }, tVideo: { value: vtex },
    uFill: { value: -1 }, uT: { value: 0 }, uForce: { value: 0 }, uTime: { value: 0 },
    uCenter: { value: new THREE.Vector2(0.5, 0.5) }, uAspect: { value: 1 }, uVideoAspect: { value: 16 / 9 },
    uTexel: { value: new THREE.Vector2(1, 1) },
  };
  const overlayMat = new THREE.ShaderMaterial({
    uniforms: ou, transparent: true, depthTest: false, depthWrite: false, toneMapped: false,
    vertexShader: 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: /* glsl */ `
      uniform sampler2D tMask; uniform sampler2D tVideo;
      uniform float uFill, uT, uForce, uTime, uAspect, uVideoAspect;
      uniform vec2 uCenter, uTexel;
      varying vec2 vUv;
      vec2 cover(vec2 uv) {
        vec2 s = uAspect > uVideoAspect ? vec2(1.0, uVideoAspect / uAspect) : vec2(uAspect / uVideoAspect, 1.0);
        return (uv - 0.5) * s + 0.5;
      }
      void main() {
        // soft silhouette
        float m = 0.0;
        for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++)
          m += texture2D(tMask, vUv + vec2(float(i), float(j)) * uTexel * 1.5).r;
        m = max(m / 9.0, uForce);
        // the film rises inside the glass with a moving meniscus
        float wave = 0.010 * sin(vUv.x * 22.0 + uTime * 2.4) + 0.005 * sin(vUv.x * 47.0 - uTime * 3.3);
        float surface = uFill + wave;
        float f = 1.0 - smoothstep(surface - 0.004, surface + 0.004, vUv.y);
        // looking through glass: magnified, slightly barrel-warped, relaxing as we come through
        vec2 d = vUv - uCenter;
        float lens = mix(0.62, 1.0, uT);
        vec2 vuv = uCenter + d * lens * (1.0 - 0.18 * (1.0 - uT) * dot(d, d));
        float edge = clamp(m * (1.0 - m) * 4.0, 0.0, 1.0);
        float ca = (0.006 * edge + 0.004 * (1.0 - uT)) * (1.0 - uForce);
        vec3 col;
        col.r = texture2D(tVideo, cover(vuv + d * ca)).r;
        col.g = texture2D(tVideo, cover(vuv)).g;
        col.b = texture2D(tVideo, cover(vuv - d * ca)).b;
        // warm glass tint fades as the film takes the frame
        col *= mix(vec3(0.97, 0.95, 0.9), vec3(1.0), max(uT, uForce));
        float line = (1.0 - smoothstep(0.0, 0.0035, abs(vUv.y - surface))) * m * step(uFill, 1.2);
        col += line * vec3(1.0, 0.86, 0.68) * 0.9;
        // let a whisper of the glass (highlights, label) ride over the film until we're through
        float a = m * f * mix(0.86, 1.0, max(smoothstep(0.0, 0.5, uT), uForce));
        gl_FragColor = vec4(col, clamp(a + line * 0.6, 0.0, 1.0));
        #include <colorspace_fragment>
      }`,
  });
  overlayScene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), overlayMat));
  const proj = (x, y, z) => { const v = new THREE.Vector3(x, y, z).project(camera); return new THREE.Vector2(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5); };
  const sizeOverlay = () => {
    const w = canvas.width, h = canvas.height;
    maskRT.setSize(Math.max(2, Math.round(w * 0.5)), Math.max(2, Math.round(h * 0.5)));
    ou.uTexel.value.set(1 / (w * 0.5), 1 / (h * 0.5));
    ou.uAspect.value = w / h;
  };
  new ResizeObserver(sizeOverlay).observe(canvas);
  sizeOverlay();
  video.addEventListener('loadedmetadata', () => (ou.uVideoAspect.value = video.videoWidth / video.videoHeight));
  if (video.videoWidth) ou.uVideoAspect.value = video.videoWidth / video.videoHeight;
  const hideForMask = [lineGroup, shadow, halo, ...(pool ? [pool] : [])];

  /* scroll, pointer, intro */
  let p = 0;
  let sp = 0;
  ScrollTrigger.create({ trigger: hero, start: 'top top', end: 'bottom bottom', onUpdate: (s) => (p = s.progress) });
  const mouse = { x: 0, y: 0, sx: 0, sy: 0 };
  addEventListener('pointermove', (e) => { mouse.x = (e.clientX / innerWidth) * 2 - 1; mouse.y = (e.clientY / innerHeight) * 2 - 1; });
  const intro = { t: 0 };
  const playIntro = () => gsap.to(intro, { t: 1, duration: 3.4, ease: 'power3.out' });
  if (window.__istakEntered) playIntro(); else addEventListener('istak:enter', playIntro, { once: true });

  let visible = true;
  let ready = false;
  new IntersectionObserver(([e]) => { visible = e.isIntersecting; if (visible) loop(); }).observe(hero);

  const clamp01 = (v) => Math.min(1, Math.max(0, v));
  const smooth = (a, b, v) => { const t = clamp01((v - a) / (b - a)); return t * t * (3 - 2 * t); };
  const inOut = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);
  let raf = 0;
  let last = performance.now();

  function frame(now) {
    const dt = Math.min(0.12, (now - last) / 1000);
    last = now;
    sp += (p - sp) * Math.min(1, dt * 6);
    mouse.sx += (mouse.x - mouse.sx) * Math.min(1, dt * 2.2);
    mouse.sy += (mouse.y - mouse.sy) * Math.min(1, dt * 2.2);
    const t = now / 1000;
    const it = intro.t;

    // light comes up
    scene.environmentIntensity = it * (1 + smooth(0.2, 0.7, sp) * 0.25);
    key.intensity = it * 1.3;
    halo.material.color.setScalar(it * (0.92 + Math.sin(t * 0.7) * 0.08));
    if (pool) pool.material.uniforms.uStrength.value = 0.75 * it;

    // ── act I (0 → .45): the bottle turns half a revolution, camera eases in, headline parts
    const e = inOut(clamp01(sp / 0.45));
    // ── act II (.42 → .6): the film pours into the bottle
    const pour = smooth(0.42, 0.6, sp);
    // ── act III (.58 → .9): the camera dives through the glass into the film
    const dive = inOut(clamp01((sp - 0.58) / 0.32));
    const force = smooth(0.86, 0.92, sp);

    model.group.rotation.y = -0.38 + (1 - it) * -1.3 + e * Math.PI + mouse.sx * 0.22 * (1 - dive) + Math.sin(t * 0.4) * 0.03 * (1 - dive);
    rig.position.y = (1 - it) * -0.25 + Math.sin(t * 0.8) * 0.012 * (1 - dive);
    rig.rotation.z = Math.sin(t * 0.5) * 0.004;
    halo.position.x = mouse.sx * 0.6;

    const zIn = dist * (1 - e * 0.3);
    const camZ = THREE.MathUtils.lerp(zIn, 0.35, Math.pow(dive, 1.35));
    const camY = THREE.MathUtils.lerp(THREE.MathUtils.lerp(lookY, 1.6, e), 1.5, dive);
    camera.position.set(mouse.sx * 0.3 * (1 - e), camY - mouse.sy * 0.15 * (1 - e), camZ);
    camera.lookAt(0, THREE.MathUtils.lerp(THREE.MathUtils.lerp(lookY, 1.55, e), 1.5, dive), -1);

    lines.forEach((l, i) => {
      const dir = i % 2 === 0 ? -1 : 1;
      const rise = 1 - smooth(0.05 + i * 0.12, 0.8 + i * 0.12, it);
      l.mesh.position.set(l.baseX + dir * e * viewW * 0.55, l.baseY - rise * 0.6, 0);
      l.mesh.material.color.setScalar(smooth(0.05 + i * 0.12, 0.9, it) * (1 - smooth(0.25, 0.45, sp)));
    });

    // film playback only when it can be seen
    if (sp > 0.32 && video.paused) video.play().catch(() => {});
    else if (sp < 0.28 && !video.paused) video.pause();

    // overlay uniforms (screen space)
    const base = proj(0, -0.02, 0), top = proj(0, model.height + 0.05, 0);
    ou.uFill.value = pour >= 1 ? 2.0 : THREE.MathUtils.lerp(base.y - 0.01, top.y + 0.02, pour);
    ou.uCenter.value.copy(proj(0, 1.5, 0));
    ou.uT.value = dive;
    ou.uForce.value = force;
    ou.uTime.value = t;

    if (force < 1) {
      if (pour > 0) {
        // mask pass: bottle silhouette only, white on black
        hideForMask.forEach((o) => (o.visible = false));
        scene.overrideMaterial = maskMat;
        scene.background = null;
        renderer.setRenderTarget(maskRT);
        renderer.setClearColor(0x000000, 1);
        renderer.clear();
        renderer.render(scene, camera);
        renderer.setRenderTarget(null);
        scene.overrideMaterial = null;
        scene.background = INK;
        hideForMask.forEach((o) => (o.visible = true));
      }
      renderer.render(scene, camera);
    }
    if (pour > 0) {
      renderer.autoClear = false;
      renderer.render(overlayScene, ortho);
      renderer.autoClear = true;
    }
    // adaptive resolution: if frames run long for a while, render a little smaller
    ema = ema * 0.95 + dt * 0.05;
    if (++frames > 90 && ema > 0.024 && dpr > 1 && document.hasFocus()) {
      dpr = Math.max(1, dpr - 0.25);
      renderer.setPixelRatio(dpr);
      resize();
      sizeOverlay();
      frames = 0;
    }
    if (visible) raf = requestAnimationFrame(frame);
  }
  let ema = 1 / 60, frames = 0;
  function loop() { if (!ready) return; cancelAnimationFrame(raf); last = performance.now(); raf = requestAnimationFrame(frame); }

  // compile every shader and upload every texture up front, while the loader still covers the page,
  // so nothing stalls once the intro starts
  await renderer.compileAsync(scene, camera);
  renderer.compile(overlayScene, ortho);
  renderer.render(scene, camera);
  ready = true;
  hero.classList.add('hero--3d');
  ScrollTrigger.refresh(); // layout change happens now, not mid-intro
  loop();
}

/* A dark photo studio: two tall softboxes, warm strip rims behind, a soft top light. */
function studioEnvironment(renderer) {
  const s = new THREE.Scene();
  s.add(new THREE.Mesh(new THREE.BoxGeometry(30, 30, 30), new THREE.MeshBasicMaterial({ color: 0x050403, side: THREE.BackSide })));
  const panel = (w, h, x, y, z, intensity, color = 0xffffff) => {
    const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ color: new THREE.Color(color).multiplyScalar(intensity), side: THREE.DoubleSide }));
    m.position.set(x, y, z);
    m.lookAt(0, y * 0.3, 0);
    s.add(m);
  };
  panel(1.6, 14, -6.5, 1, 4, 15);             // key softbox, left front
  panel(1.0, 14, 6.5, 1, 3, 8);               // fill strip, right
  panel(0.4, 14, -4, 1, -7, 6, 0xfff1e4);     // rim strips, back — barely warm
  panel(0.4, 14, 4.5, 1, -7, 5, 0xfff1e4);
  panel(10, 2.5, 0, 9, 0, 1.6);               // soft top
  const pm = new THREE.PMREMGenerator(renderer);
  const tex = pm.fromScene(s, 0.015).texture;
  pm.dispose();
  return tex;
}

function floorShader(base) {
  return {
    name: 'IstakFloor',
    uniforms: {
      color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null },
      uBase: { value: base.clone() }, uStrength: { value: 0 },
    },
    vertexShader: /* glsl */ `
      uniform mat4 textureMatrix; varying vec4 vUv; varying vec2 vPos;
      void main() { vUv = textureMatrix * vec4(position, 1.0); vPos = position.xy; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`,
    fragmentShader: /* glsl */ `
      uniform sampler2D tDiffuse; uniform vec3 uBase; uniform float uStrength;
      varying vec4 vUv; varying vec2 vPos;
      void main() {
        vec2 uv = vUv.xy / vUv.w;
        float d = length(vPos);
        float spread = (0.6 + d * 2.2) / 900.0;   // reflection softens with distance
        vec3 r = vec3(0.0); float tot = 0.0;
        for (int i = -2; i <= 2; i++) for (int j = -2; j <= 2; j++) {
          float w = 1.0 / (1.0 + float(i * i + j * j));
          r += texture2D(tDiffuse, uv + vec2(float(i), float(j)) * spread).rgb * w; tot += w;
        }
        r /= tot;
        float fade = exp(-d * 0.75);
        r = r / (1.0 + r);                           // gentle roll-off of hot highlights
        gl_FragColor = vec4(uBase + r * uStrength * fade, 1.0);
        #include <colorspace_fragment>
      }`,
  };
}

function haloTexture() {
  const c = document.createElement('canvas');
  c.width = c.height = 1024;
  const g = c.getContext('2d');
  // seamless graphite: a faint neutral spill high behind the bottle, falling to black at the floor
  g.fillStyle = '#0e0f10';
  g.fillRect(0, 0, 1024, 1024);
  const r = g.createRadialGradient(512, 380, 0, 512, 430, 560);
  r.addColorStop(0, 'rgba(232,232,228,.22)');
  r.addColorStop(0.3, 'rgba(200,200,196,.1)');
  r.addColorStop(1, 'rgba(14,15,16,0)');
  g.fillStyle = r;
  g.fillRect(0, 0, 1024, 1024);
  const fall = g.createLinearGradient(0, 560, 0, 1024);
  fall.addColorStop(0, 'rgba(14,15,16,0)');
  fall.addColorStop(1, 'rgba(14,15,16,1)');
  g.fillStyle = fall;
  g.fillRect(0, 0, 1024, 1024);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

function lineTexture(text, italic) {
  const px = 360;
  const c = document.createElement('canvas');
  const g = c.getContext('2d');
  const font = `${italic ? 'italic ' : ''}300 ${px}px Zodiak, serif`;
  g.font = font;
  const w = Math.ceil(g.measureText(text).width + px * 0.3);
  const h = Math.ceil(px * 1.25);
  c.width = w; c.height = h;
  g.font = font;
  g.textBaseline = 'alphabetic';
  g.fillStyle = italic ? '#d08a5a' : '#ece6db';
  g.letterSpacing = '-8px';
  g.fillText(text, px * 0.15, px * 0.98);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.anisotropy = 8;
  return { tex, w, h };
}
