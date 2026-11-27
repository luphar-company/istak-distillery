/* ISTAK — zero-gravity pour.
   One continuous ribbon of clear liquid sweeping across the screen behind the dark parts of the page.
   It is a single smooth tube (not blobs): its thickness swells and thins in waves that travel along it,
   so it reads as liquid flowing. A few tiny droplets fly off beside it. Raymarched, with real liquid optics:
   refraction into the body, light through its thickness, refraction out, Fresnel reflections of a studio.
   Scroll speeds the flow (and reverses it); the stream enters from one side on one dark part and from the
   other side on the next. */
import * as THREE from 'three';

const canvas = document.querySelector('.liquid');
const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
const VIDEO_SRC = 'media/liquid.mp4';   // drop real footage here (liquid on black) and it replaces the 3D liquid

// pause the liquid while the pinned edition wall zooms: the start of that section is the heaviest moment on the page
const editionPin = document.querySelector('.edition__pin');
// the liquid only begins once the bar's "Half-light…" paragraph comes up, and carries on from there
const barBig = document.querySelector('.bar__big');
if (barBig) {
  const mark = () => document.body.classList.toggle('liquid-on', barBig.getBoundingClientRect().top < innerHeight * 0.85);
  addEventListener('scroll', mark, { passive: true }); addEventListener('resize', mark); mark();
}
if (editionPin) new IntersectionObserver(([e]) => document.body.classList.toggle('hold-liquid', e.isIntersecting), { threshold: 0.02 }).observe(editionPin);


if (canvas && !reduced) {
  // real footage wins if a file exists at media/liquid.mp4; otherwise the procedural water below renders
  fetch(VIDEO_SRC, { method: 'HEAD' })
    .then((r) => (r.ok ? videoMode() : init()))
    .catch(() => init().catch((e) => console.warn('[liquid] unavailable', e)));
}

/* Real footage behind the dark parts: it is shot on black, so "screen" blending drops the black out and keeps only the
   liquid. It mirrors on every other dark part (so the pour changes sides) and runs faster the faster you scroll. */
function videoMode() {
  const v = document.createElement('video');
  v.className = 'liquid-video';
  v.src = VIDEO_SRC;
  v.muted = true; v.loop = true; v.playsInline = true; v.preload = 'auto';
  v.setAttribute('aria-hidden', 'true');
  canvas.after(v);
  canvas.style.display = 'none';

  const dark = Array.from(document.querySelectorAll('[data-theme="dark"]'));
  let on = false, lastY = scrollY, speed = 0, last = performance.now();
  const sideOf = () => {
    const mid = innerHeight * 0.5;
    for (let i = 0; i < dark.length; i++) {
      const r = dark[i].getBoundingClientRect();
      if (r.top < mid && r.bottom > mid) return i % 2 === 0 ? 1 : -1;
    }
    return null;
  };
  let side = 1;
  const sync = () => {
    const c = document.body.classList;
    on = c.contains('is-dark') && c.contains('liquid-on') && !c.contains('hold-liquid');
    v.classList.toggle('is-on', on);
    if (on) v.play().catch(() => {}); else v.pause();
  };
  new MutationObserver(sync).observe(document.body, { attributes: true, attributeFilter: ['class'] });
  const tick = (now) => {
    const dt = Math.max(0.001, (now - last) / 1000); last = now;
    const dy = scrollY - lastY; lastY = scrollY;
    speed += (Math.min(1, Math.abs(dy) / dt / 2200) - speed) * (1 - Math.exp(-dt * 4));
    if (on) {
      if (v.paused && v.readyState >= 2) v.play().catch(() => {});            // browsers sometimes pause muted video; keep it running
      v.playbackRate = Math.min(4, Math.max(0.25, 0.7 + speed * 2.4));       // scroll fast: it rushes; stop: it drifts
      const s = sideOf();
      if (s && s !== side) { side = s; v.style.setProperty('--flip', String(s)); }
    }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
  v.addEventListener('canplay', sync, { once: true });
}

async function init() {
  const mobile = innerWidth < 820 || matchMedia('(pointer: coarse)').matches;
  const K = mobile ? 34 : 56;          // points along the jet
  const D = 5;                          // a few droplets thrown ahead of the head
  const M = K + D;
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, alpha: true, premultipliedAlpha: true, powerPreference: 'high-performance' });
  renderer.setPixelRatio(1);
  renderer.setClearColor(0x000000, 0);
  let scale = mobile ? 0.5 : 0.78;

  const pts = Array.from({ length: M }, () => new THREE.Vector4(0, 0, 0, 0));
  const link = new Array(M).fill(0);
  const uniforms = {
    uRes: { value: new THREE.Vector2(1, 1) },
    uMouse: { value: new THREE.Vector2() },
    uFade: { value: 1 },
    uTime: { value: 0 },
    uB: { value: pts },
    uC: { value: link },
  };

  const material = new THREE.ShaderMaterial({
    uniforms,
    defines: { M, STEPS: mobile ? 60 : 84, INNER: mobile ? 14 : 22 },
    transparent: true,
    depthTest: false,
    depthWrite: false,
    vertexShader: 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: /* glsl */ `
      precision highp float;
      uniform vec2 uRes, uMouse;
      uniform float uFade, uTime;
      uniform vec4 uB[M];
      uniform float uC[M];                       // 1 = this point is joined to the next by liquid
      varying vec2 vUv;

      float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
      // a tapered tube segment: thickness eases from one end to the other
      float sdTaper(vec3 p, vec3 a, vec3 b, float ra, float rb) {
        vec3 pa = p - a, ba = b - a;
        float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-5), 0.0, 1.0);
        return length(pa - ba * h) - mix(ra, rb, h);
      }
      float map(vec3 p) {
        float d = 1e5;
        for (int i = 0; i < M; i++) {
          vec4 b = uB[i];
          if (b.w < 0.003) continue;
          if (uC[i] > 0.5 && i < M - 1) {
            vec4 c = uB[i + 1];
            d = smin(d, sdTaper(p, b.xyz, c.xyz, b.w, max(c.w, 0.002)), 0.03);
          } else if (uC[i] < 0.5) {
            d = smin(d, length(p - b.xyz) - b.w, 0.03);   // a droplet
          }
        }
        // the edge of shot water is never a clean cylinder: it ripples and lumps as it flies
        float rip = sin(p.x * 34.0 - uTime * 7.5 + p.y * 12.0) * sin(p.z * 26.0 + p.x * 9.0 - uTime * 4.1)
                  + 0.6 * sin(p.x * 61.0 - uTime * 11.0 + p.z * 17.0);
        return d + rip * 0.002 * smoothstep(0.1, 0.0, d);
      }
      vec3 normalAt(vec3 p) {
        const vec2 k = vec2(1.0, -1.0);
        const float e = 0.0025;
        return normalize(k.xyy * map(p + k.xyy * e) + k.yyx * map(p + k.yyx * e) + k.yxy * map(p + k.yxy * e) + k.xxx * map(p + k.xxx * e));
      }

      // a neutral photo studio: a big soft window with mullions behind the viewer, a strip light, a top light,
      // and a soft back light behind the liquid. No colour cast: clear liquid is colourless.
      vec3 env(vec3 d) {
        // water photographed on black is lit by LONG strip lights: they run along a horizontal stream and give it
        // the long thin streaks of light that read as clear liquid. Everything else stays dark.
        vec3 c = vec3(0.003);
        float front = smoothstep(-0.55, 0.15, d.z);
        c += vec3(1.0) * smoothstep(0.1, 0.0, abs(d.y - 0.58)) * front * 18.0;                    // main strip above
        c += vec3(1.0) * smoothstep(0.07, 0.0, abs(d.y - 0.34)) * front * 5.0;                    // a thinner second line below it
        c += vec3(1.0) * smoothstep(0.12, 0.0, abs(d.y + 0.52)) * front * 6.0;                    // soft bounce from below
        c += vec3(1.0) * smoothstep(0.55, 0.0, length(d.xy - vec2(-0.45, 0.2))) * front * 1.1;    // a gentle fill
        // behind the water: a faint horizontal glow, so thin parts glow softly when light passes through
        float back = smoothstep(0.0, -0.6, d.z);
        c += vec3(1.0) * smoothstep(0.35, 0.0, abs(d.y)) * back * 0.55;
        c += vec3(0.7) * pow(1.0 - abs(d.z), 4.0) * 0.1;
        return c;
      }

      void main() {
        float aspect = uRes.x / uRes.y;
        vec2 uv = (vUv - 0.5) * vec2(aspect, 1.0);
        vec3 ro = vec3(uMouse.x * 0.28, uMouse.y * 0.16, 4.2);
        vec3 rd = normalize(vec3(uv * 0.62 - vec2(uMouse.x * 0.05, uMouse.y * 0.03), -1.0));

        // cull: only rays near the ribbon or a droplet are marched
        bool near = false;
        for (int i = 0; i < M; i++) {
          vec4 b = uB[i];
          if (b.w < 0.003) continue;
          float zd = (ro.z - b.z) * 0.62;
          vec2 pu = (b.xy - ro.xy) / zd;
          float m = b.w / zd * 1.8 + 0.025;
          if (uC[i] > 0.5 && i < M - 1) {
            vec4 c = uB[i + 1];
            float zc = (ro.z - c.z) * 0.62;
            vec2 pv = (c.xy - ro.xy) / zc;
            vec2 ba = pv - pu, pa = uv - pu;
            float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0);
            if (length(pa - ba * h) < m) { near = true; break; }
          } else if (length(uv - pu) < m) { near = true; break; }
        }
        if (!near) { gl_FragColor = vec4(0.0); return; }

        float t = 0.0, dmin = 1e5; vec3 pc = ro; bool hit = false;
        for (int i = 0; i < STEPS; i++) {
          vec3 p = ro + rd * t;
          float d = map(p);
          if (d < dmin) { dmin = d; pc = p; }
          if (d < 0.0018) { hit = true; pc = p; break; }
          t += d * 0.9;
          if (t > 8.5) break;
        }
        float px = 2.7 / uRes.y;
        float a = hit ? 1.0 : (1.0 - smoothstep(0.0, px * 1.5, dmin));
        if (a <= 0.003) { gl_FragColor = vec4(0.0); return; }

        vec3 n = normalAt(pc);
        // the surface of moving water is never still: fine ripples slide along it
        n = normalize(n + 0.03 * vec3(
          sin(pc.x * 9.0 - uTime * 2.6 + pc.y * 5.0),
          0.7 * sin(pc.x * 6.0 - uTime * 1.9 + pc.z * 4.0),
          sin(pc.x * 7.5 - uTime * 2.3)));
        float ndv = clamp(dot(n, -rd), 0.0, 1.0);
        float F = 0.03 + 0.97 * pow(1.0 - ndv, 5.0);
        vec3 refl = env(reflect(rd, n));

        // light through the body: refract in, travel to the far wall, refract out
        vec3 r1 = refract(rd, n, 1.0 / 1.33);
        vec3 q = pc - n * 0.01;
        float thick = 0.0;
        for (int i = 0; i < INNER; i++) {
          float d = map(q);
          if (d > -0.0015) break;
          float s = max(-d, 0.008);
          q += r1 * s; thick += s;
        }
        vec3 n2 = normalAt(q);
        vec3 r2 = refract(r1, -n2, 1.33);
        if (dot(r2, r2) < 0.001) r2 = reflect(r1, -n2);           // total internal reflection
        vec3 trans = env(r2) * 0.45 * exp(-thick * vec3(1.3));     // colourless: absorbs every channel equally; the body stays deep and dark
        trans += env(reflect(r1, -n2)) * 0.12 * exp(-thick * 1.8);

        vec3 col = trans * (1.0 - F) + refl * (0.16 + 0.84 * F);

        col = col / (1.0 + col * 0.5);
        col = pow(col, vec3(0.95));
        a *= uFade;
        gl_FragColor = vec4(col * a, a);
      }`,
  });

  const mesh = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), material);
  mesh.frustumCulled = false;
  const scene = new THREE.Scene();
  scene.add(mesh);
  const camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);

  function resize() {
    const w = innerWidth, h = innerHeight;
    renderer.setSize(Math.round(w * scale), Math.round(h * scale), false);
    uniforms.uRes.value.set(Math.round(w * scale), Math.round(h * scale));
  }
  addEventListener('resize', resize);
  resize();

  const mouse = { x: 0, y: 0, tx: 0, ty: 0 };
  addEventListener('pointermove', (e) => { mouse.tx = (e.clientX / innerWidth) * 2 - 1; mouse.ty = 1 - (e.clientY / innerHeight) * 2; });

  const clamp01 = (v) => Math.min(1, Math.max(0, v));
  const smooth = (a, b, v) => { const t = clamp01((v - a) / (b - a)); return t * t * (3 - 2 * t); };
  let cycle = 0.12, flow = 0.3, agit = 0, lastY = scrollY, last = performance.now(), ema = 1 / 60, frames = 0, raf = 0;
  let on = false;
  let dir = 1, dirTarget = 1, fade = 1, fadeGoal = 1, lastReal = performance.now();

  const darkSections = Array.from(document.querySelectorAll('[data-theme="dark"]'));
  // which dark part are we in? every other one flows the other way
  const currentDir = () => {
    const mid = innerHeight * 0.5;
    for (let i = 0; i < darkSections.length; i++) {
      const r = darkSections[i].getBoundingClientRect();
      if (r.top < mid && r.bottom > mid) return i % 2 === 0 ? 1 : -1;
    }
    return dirTarget;
  };

  const sync = () => {
    const c = document.body.classList;
    on = c.contains('is-dark') && c.contains('liquid-on') && !c.contains('hold-liquid');
    if (on) loop();
  };
  new MutationObserver(sync).observe(document.body, { attributes: true, attributeFilter: ['class'] });
  // the centre-line of the pour: a lazy S sweeping across with one soft roll in depth; u runs 0..1 along it
  const out = [0, 0, 0];
  // every shot flies its own curve: a big sweeping arc (up one time, dipping down the next) with a wave through it,
  // swinging in depth so it bends toward and away from the viewer
  const shot = { sgn: 1, amp: 0.8, ph: 0, wav: 0.2, wf: 2.6, zamp: 0.5, zph: 0.4, top: 0.2, lift: 1.1, drop: 3.4, pw: 1.8, id: -1 };
  const hash = (n) => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
  const newShot = (id) => {
    shot.id = id;
    shot.sgn = hash(id + 0.3) > 0.5 ? 1 : -1;
    shot.amp = 0.55 + 0.45 * hash(id + 1.7);
    shot.ph = (hash(id + 2.9) - 0.5) * 0.8;
    shot.wav = 0.12 + 0.16 * hash(id + 4.1);
    shot.wf = 2.2 + 2.2 * hash(id + 5.3);
    shot.zamp = 0.35 + 0.4 * hash(id + 6.7);
    shot.zph = hash(id + 7.9) * 3.0;
    shot.top = 0.85 + 0.15 * hash(id + 8.3);
    shot.lift = 0;               // how much it climbs before it arcs over                 // how high it starts at the left
    shot.drop = 3.6 + 0.8 * hash(id + 9.1);               // how far it falls by the right edge
    shot.pw = 2.5 + 0.5 * hash(id + 10.7);                 // how sharply it bends down (higher = flatter first, then falls)
  };
  const path = (u, t, span) => {
    out[0] = (u * 2 - 1) * span;
    // it pours DOWN: it leaves high on the left, runs almost flat at first and then falls away in one smooth curve
    // (a pouring trajectory). It only ever goes down: never up, never an S.
    const f = Math.max(0, u);
    out[1] = shot.top + shot.lift * f - shot.drop * Math.pow(f, shot.pw) + 0.01 * Math.sin(u * 9.0 + t * 0.5);
    out[2] = shot.zamp * (0.45 - u) * 0.55 - 0.15;         // a gentle bend in depth, too
    return out;
  };

  // A jet that shoots across: it leaves the left edge, runs to the right edge with a rounded head and a thinning
  // tail, goes out of sight, rests a moment and fires again. `cycle` (driven by time and scroll) is where it is.
  const JET = 0.62;                                       // length of the jet, as a fraction of the screen width
  function place(t) {
    const span = (innerWidth / innerHeight) * 1.65;       // just past the screen edges
    const c = ((cycle % 1) + 1) % 1;                      // 0..1 through one shot
    const id = Math.floor(cycle);
    if (id !== shot.id && c < 0.5) { newShot(id); dir = (((id % 2) + 2) % 2) ? -1 : 1; dirTarget = dir; }   // every shot comes from the opposite edge to the last           // a new curve is chosen while the jet is out of sight
    const head = -0.06 + c * (1.14 + JET);                // head position along the path (0 = left edge, 1 = right edge)
    const tail = head - JET * (0.9 + 0.1 * Math.sin(t * 0.7));
    const wave = t * 1.6 + cycle * 9;                     // gentle waves run along the jet
    for (let k = 0; k < K; k++) {
      const q = k / (K - 1);                              // 0 = tail, 1 = head
      const u = tail + (head - tail) * q;                 // where on the path this point sits
      const p = path(Math.min(1.2, Math.max(-0.2, u)), t, span);
      // thin at the tail, full body through the middle, and a round, slightly swollen head
      const body = smooth(0.0, 0.5, q) * (0.7 + 0.5 * smooth(0.55, 0.92, q));   // fuller toward the head, like a thrown stream
      const cap = q > 0.92 ? Math.sqrt(Math.max(0, 1 - Math.pow((q - 0.92) / 0.08, 2))) : 1;
      // bulges that surge along the jet (Rayleigh–Plateau): the body pulses as it flies
      const surge = 1 + 0.22 * Math.sin(q * 17.0 - wave * 1.3) * smooth(0.15, 0.7, q) + 0.08 * Math.sin(q * 41.0 - wave * 2.3);
      let r = 0.042 * body * cap * surge * (1 - 0.08 * agit);
      r *= smooth(-0.02, 0.04, u) * smooth(1.04, 0.98, u);   // never a hard cut at the screen edges
      pts[k].set(p[0] * dir, p[1], p[2], r);
      link[k] = k < K - 1 ? 1 : 0;
    }
    // a few droplets break off the head and fly just ahead of it, each on its own small arc
    for (let i = 0; i < D; i++) {
      const lead = 0.025 + i * 0.03 + 0.012 * Math.sin(t * 1.3 + i * 2.1);   // how far ahead of the head
      const u = head + lead;
      const p = path(Math.min(1.2, Math.max(-0.2, u)), t, span);
      const side = (i % 2 ? 1 : -1) * (0.015 + 0.018 * i);                 // they scatter slightly to either side
      const r = (0.013 - i * 0.0013) * smooth(-0.02, 0.05, u) * smooth(1.04, 0.97, u) * smooth(0.02, 0.1, c) * smooth(0.97, 0.88, c);
      pts[K + i].set(p[0] * dir, p[1] + side + Math.sin(t * 2.1 + i) * 0.006, p[2] + Math.cos(t * 1.7 + i) * 0.03, Math.max(0, r));
      link[K + i] = 0;
    }
  }

  function frame(now) {
    const dt = Math.min(0.06, (now - last) / 1000);
    last = now;
    const t = now / 1000;
    const y = scrollY, dy = y - lastY; lastY = y;
    const speed = Math.abs(dy) / Math.max(dt, 0.001);
    agit += (clamp01(speed / 2200) - agit) * (1 - Math.exp(-dt * (speed > 40 ? 5 : 1.1)));
    flow += dy * 0.00042 * dir + dt * 0.014;
    cycle += dt * 0.085 + Math.abs(dy) * 0.00045;        // how far along its shot the jet is: it fires on its own and faster as you scroll

    // flip the side it enters from on each dark part, fading out/in so the stream never squeezes through the middle
    const real = performance.now();                        // fades follow real time, so a slow device still changes sides promptly
    fade += (fadeGoal - fade) * (1 - Math.exp(-Math.min(0.8, (real - lastReal) / 1000) * 6));
    lastReal = real;
    uniforms.uFade.value = fade;

    mouse.x += (mouse.tx - mouse.x) * (1 - Math.exp(-dt * 3));
    mouse.y += (mouse.ty - mouse.y) * (1 - Math.exp(-dt * 3));
    uniforms.uMouse.value.set(mouse.x, mouse.y);
    uniforms.uTime.value = t;
    place(t);
    renderer.render(scene, camera);
    if (!canvas.classList.contains('is-ready')) canvas.classList.add('is-ready');

    ema = ema * 0.95 + dt * 0.05;
    if (++frames > 90 && ema > 0.026 && scale > 0.38) { scale = Math.max(0.38, scale - 0.07); resize(); frames = 0; }
    if (on) raf = requestAnimationFrame(frame);
  }
  function loop() { cancelAnimationFrame(raf); last = performance.now(); lastY = scrollY; raf = requestAnimationFrame(frame); }

  window.__liquid = { pts, uniforms, setCycle: (v) => { cycle = v; }, get state() { return { dir, dirTarget, fade, fadeGoal, flow, agit, scale }; } };
  await renderer.compileAsync(scene, camera);
  dir = dirTarget = currentDir();
  sync();
}
