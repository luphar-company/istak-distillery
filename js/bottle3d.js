/* ISTAK — bottle hall: one 202 bottle, four labels, driven by scroll.
   Scroll progress comes from main.js through window.__bottle = { p }. */
import * as THREE from 'three';
import { RoomEnvironment } from '../vendor/RoomEnvironment.js';
import { buildBottle, radialTexture } from './bottle-model.js';
import { motifCanvas } from './motifs.js';

const section = document.querySelector('.bottle');
const canvas = document.querySelector('.bottle__canvas');
// build the scene only when the visitor is getting close, so it never competes with the hero intro
if (section && canvas) {
  const io = new IntersectionObserver(([e]) => {
    if (!e.isIntersecting) return;
    io.disconnect();
    init().catch((err) => {
      console.warn('[bottle3d] falling back to stills', err);
      section.classList.add('no-webgl');
    });
  }, { rootMargin: '150% 0px' });
  io.observe(section);
}

async function init() {
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const mobile = innerWidth < 820 || matchMedia('(pointer: coarse)').matches;

  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5));
  if ('transmissionResolutionScale' in renderer) renderer.transmissionResolutionScale = 0.75;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.toneMappingExposure = 1.05;

  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#f2f2f0');
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.035).texture;
  scene.environmentIntensity = 1.15;

  const camera = new THREE.PerspectiveCamera(24, 1, 0.1, 100);
  camera.position.set(0, 2.1, 15);

  const key = new THREE.DirectionalLight(0xfff2e0, 1.6);
  key.position.set(-4, 6, 6);
  scene.add(key);
  const rim = new THREE.DirectionalLight(0xffffff, 1.2);
  rim.position.set(5, 3, -4);
  scene.add(rim);

  const model = await buildBottle(renderer, { quality: mobile ? 'low' : 'high' });
  const rig = new THREE.Group();
  const bottle = model.group;
  rig.add(bottle);
  scene.add(rig);

  const shadow = new THREE.Mesh(
    new THREE.PlaneGeometry(4.2, 4.2),
    new THREE.MeshBasicMaterial({ map: radialTexture(), transparent: true, depthWrite: false, opacity: 0.55 })
  );
  shadow.rotation.x = -Math.PI / 2;
  shadow.position.y = 0.002;
  rig.add(shadow);

  try { await document.fonts.load('300 200px Oswald'); } catch (e) { /* ignore */ }
  // themed backdrop: each expression has its own paper, rule and numeral colour; changes with the label's wipe
  const THEMES = [
    { kind: 'botanical', bg: '#d8dcc3', acc: '#55682a', rule: 0.06, num: 0.55 },  // sage paper, olive juniper & leaves
    { kind: 'mandarin', bg: '#f0d7bd', acc: '#c8551c', rule: 0.05, num: 0.52 },   // apricot cream, mandarins & blossom
    { kind: 'bar', bg: '#e6e6e4', acc: '#141414', rule: 0.045, num: 0.26 },       // cool stone, handwritten notes
    { kind: 'christmas', bg: '#6d1a1c', acc: '#e6e6e2', rule: 0.08, num: 0.6 },   // festive red, gold pine & ornaments
  ].map((t) => ({ ...t, bgC: new THREE.Color(t.bg), accC: new THREE.Color(t.acc), tex: null }));
  let motifAspect = 0;
  const buildMotifs = (aspect) => {
    motifAspect = aspect;
    THEMES.forEach((t) => {
      t.tex?.dispose();
      t.tex = new THREE.CanvasTexture(motifCanvas(t.kind, aspect));
      t.tex.anisotropy = 4;
    });
  };
  buildMotifs(innerWidth / innerHeight);
  const bu = {
    uA: { value: THEMES[0].bgC.clone() }, uB: { value: THEMES[1].bgC.clone() },
    uAccA: { value: THEMES[0].accC.clone() }, uAccB: { value: THEMES[1].accC.clone() },
    uRule: { value: new THREE.Vector2(THEMES[0].rule, THEMES[1].rule) },
    uNum: { value: new THREE.Vector2(THEMES[0].num, THEMES[1].num) },
    uMix: { value: 0 }, uAspect: { value: 1.6 }, tMA: { value: THEMES[0].tex }, tMB: { value: THEMES[1].tex }, uMouse: { value: new THREE.Vector2() },
  };
  const backdrop = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.ShaderMaterial({
    uniforms: bu, toneMapped: false,
    vertexShader: 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: /* glsl */ `
      uniform vec3 uA, uB, uAccA, uAccB; uniform vec2 uRule, uNum; uniform float uMix, uAspect; uniform vec2 uMouse;
      uniform sampler2D tMA, tMB; varying vec2 vUv;
      void main() {
        // same liquid wipe as the label, top to bottom
        float wave = 0.03 * sin(vUv.x * 6.2831 * 3.0 + uMix * 9.0) + 0.012 * sin(vUv.x * 6.2831 * 11.0);
        float front = mix(-0.15, 1.15, uMix);
        float y = (1.0 - vUv.y) + wave;
        float k = smoothstep(front - 0.035, front + 0.035, y);   // 1 = old theme
        vec3 bg = mix(uB, uA, k);
        vec3 acc = mix(uAccB, uAccA, k);
        float rule = mix(uRule.y, uRule.x, k);
        float num = mix(uNum.y, uNum.x, k);
        // fine vertical rules (anti-aliased)
        float n = 46.0 * uAspect;
        float g = abs(fract(vUv.x * n + 0.5) - 0.5) / fwidth(vUv.x * n);
        float line = 1.0 - min(g, 1.0);
        vec3 col = mix(bg, acc, line * rule);
        // line-art motifs: both the outgoing and incoming sets sit at the same offset, which follows only the mouse
        vec2 shift = uMouse * vec2(-0.022, 0.016);
        float motif = mix(texture2D(tMB, vUv + shift).a, texture2D(tMA, vUv + shift).a, k);
        col = mix(col, acc, motif * num);
        // a thin bright meniscus on the wipe front
        float edge = 1.0 - smoothstep(0.0, 0.006, abs(y - front));
        col += edge * 0.18 * step(0.001, uMix) * step(uMix, 0.999);
        gl_FragColor = vec4(col, 1.0);
        #include <colorspace_fragment>
      }`,
  }));
  backdrop.position.set(0, 2.1, -5);
  scene.add(backdrop);
  const bgNow = new THREE.Color();

  let lookY = 2.05;
  function resize() {
    const w = canvas.clientWidth, h = canvas.clientHeight;
    if (!w || !h) return;
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    camera.fov = w / h < 0.8 ? 36 : 24;
    lookY = w / h < 0.8 ? 1.15 : 2.05; // portrait: lift the bottle above the copy
    camera.updateProjectionMatrix();
    const dist = camera.position.z - backdrop.position.z;
    const vh = 2 * Math.tan(THREE.MathUtils.degToRad(camera.fov / 2)) * dist;
    backdrop.scale.set(vh * camera.aspect * 1.3, vh * 1.3, 1);
    bu.uAspect.value = camera.aspect;
    const ratio = camera.aspect / motifAspect;
    if (ratio > 1.2 || ratio < 0.83) buildMotifs(camera.aspect); // redraw for a new screen shape
  }
  new ResizeObserver(resize).observe(canvas);
  resize();

  const state = (window.__bottle = window.__bottle || { p: 0 });
  const mouse = { x: 0, y: 0, sx: 0, sy: 0 };
  section.addEventListener('pointermove', (e) => {
    const r = section.getBoundingClientRect();
    mouse.x = ((e.clientX - r.left) / r.width) * 2 - 1;
    mouse.y = ((e.clientY - r.top) / r.height) * 2 - 1;
  });
  section.addEventListener('pointerleave', () => { mouse.x = 0; mouse.y = 0; });

  let visible = false;
  new IntersectionObserver(([e]) => { visible = e.isIntersecting; if (visible) tick(); }, { rootMargin: '100px' }).observe(section);

  let sp = 0;
  const bgMouse = { x: 0, y: 0 };
  let t0 = performance.now();
  let raf = 0;
  const ease = (x) => 1 - Math.pow(1 - x, 3);
  const clamp01 = (x) => Math.min(1, Math.max(0, x));

  function frame(now) {
    const dt = Math.min(0.12, (now - t0) / 1000);
    t0 = now;
    sp += ((state.p || 0) - sp) * Math.min(1, dt * 6);
    mouse.sx += (mouse.x - mouse.sx) * Math.min(1, dt * 3);
    mouse.sy += (mouse.y - mouse.sy) * Math.min(1, dt * 3);

    const k = Math.min(3, Math.max(1, Math.round(sp * 4)));
    const wipe = clamp01((sp - k * 0.25 + 0.05) / 0.1);
    model.setLabels(k - 1, k, wipe);
    // backdrop follows the same wipe
    const A = THEMES[k - 1], B = THEMES[k];
    bu.uA.value.copy(A.bgC); bu.uB.value.copy(B.bgC);
    bu.uAccA.value.copy(A.accC); bu.uAccB.value.copy(B.accC);
    bu.uRule.value.set(A.rule, B.rule); bu.uNum.value.set(A.num, B.num);
    bu.uMix.value = wipe;
    bu.tMA.value = A.tex; bu.tMB.value = B.tex;
    bgMouse.x += (mouse.x - bgMouse.x) * Math.min(1, dt * 2.2);
    bgMouse.y += (mouse.y - bgMouse.y) * Math.min(1, dt * 2.2);
    bu.uMouse.value.set(bgMouse.x, bgMouse.y);
    scene.background = bgNow.copy(A.bgC).lerp(B.bgC, wipe);

    const enter = ease(clamp01(sp / 0.08));
    const leave = ease(clamp01((sp - 0.92) / 0.08));
    const time = now / 1000;
    bottle.rotation.y = (sp - 0.125) * 4 * Math.PI + mouse.sx * 0.35 + (reduced ? 0 : Math.sin(time * 0.6) * 0.04);
    rig.rotation.z = (1 - enter) * 0.12 - leave * 0.08 + Math.sin(sp * Math.PI * 4) * 0.02;
    rig.rotation.x = mouse.sy * 0.06;
    rig.position.y = (1 - enter) * -1.6 + leave * 1.2 + (reduced ? 0 : Math.sin(time * 0.9) * 0.03);
    rig.scale.setScalar(0.9 + enter * 0.1 + Math.sin(sp * Math.PI) * 0.06);
    camera.position.x = mouse.sx * 0.35;
    camera.position.y = lookY + 0.05 - mouse.sy * 0.2;
    camera.lookAt(0, lookY, 0);
    shadow.material.opacity = 0.5 * (1 - Math.abs(rig.position.y) * 0.6);

    renderer.render(scene, camera);
    if (visible) raf = requestAnimationFrame(frame);
  }
  function tick() { cancelAnimationFrame(raf); t0 = performance.now(); raf = requestAnimationFrame(frame); }

  await renderer.compileAsync(scene, camera);
  section.classList.add('is-3d');
  tick();
}

