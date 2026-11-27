/* ISTAK — shared 202 bottle model.
   Geometry is lathed from the real product silhouette; labels are unwrapped from the
   product photography (tools/build_bottle_textures.py). Used by the hero and the bottle hall. */
import * as THREE from 'three';

export const KEYS = ['botanical', 'mandarin', 'bar', 'christmas'];

export async function buildBottle(renderer, { quality = 'high' } = {}) {
  const hi = quality === 'high';
  const data = await (await fetch('media/3d/bottle.json')).json();

  const loader = new THREE.TextureLoader();
  const load = (url) => new Promise((res, rej) => loader.load(url, (t) => {
    t.colorSpace = THREE.SRGBColorSpace;
    t.anisotropy = renderer.capabilities.getMaxAnisotropy();
    t.wrapS = THREE.RepeatWrapping;
    res(t);
  }, undefined, rej));

  try { await document.fonts?.load('400 64px Oswald'); } catch (e) { /* ignore */ }
  const neckPaper = makeNeckBand();
  const [labels, corkTex, neckXmas] = await Promise.all([
    Promise.all(KEYS.map((k) => load(`media/3d/label-${k}.webp`))),
    load('media/3d/cork.webp'),
    load('media/3d/neck-christmas.webp'),
  ]);
  const necks = KEYS.map((k) => (k === 'christmas' ? neckXmas : neckPaper));

  const group = new THREE.Group();

  // glass
  const glassPts = data.profile.glass.map(([r, y]) => new THREE.Vector2(Math.max(r, 0.0005), y));
  glassPts.push(new THREE.Vector2(0.0005, glassPts[glassPts.length - 1].y));
  const glassGeo = new THREE.LatheGeometry(glassPts, hi ? 160 : 96);
  glassGeo.computeVertexNormals();
  const glassMat = new THREE.MeshPhysicalMaterial({
    color: 0xffffff, metalness: 0, roughness: 0.03, transmission: 1, thickness: 0.55, ior: 1.52,
    attenuationColor: new THREE.Color('#dfe9e1'), attenuationDistance: 5,
    clearcoat: 1, clearcoatRoughness: 0.04, specularIntensity: 1, envMapIntensity: 1.4,
  });
  group.add(new THREE.Mesh(glassGeo, glassMat));

  // liquid
  const FILL = 3.02;
  const liquidPts = [new THREE.Vector2(0.0005, 0.2)];
  for (const [r, y] of data.profile.glass) {
    if (y < 0.2 || y > FILL) continue;
    liquidPts.push(new THREE.Vector2(Math.max(r * 0.93 - 0.02, 0.001), y));
  }
  liquidPts.push(new THREE.Vector2(0.0005, FILL));
  const liquidMat = new THREE.MeshPhysicalMaterial({
    color: 0xffffff, transmission: 1, roughness: 0, thickness: 1.8, ior: 1.34,
    attenuationColor: new THREE.Color('#eef3ea'), attenuationDistance: 9, envMapIntensity: 0.6,
  });
  group.add(new THREE.Mesh(new THREE.LatheGeometry(liquidPts, hi ? 96 : 64), liquidMat));

  // label + neck band (front of texture, u = .5, faces +z)
  const band = (y0, y1, radius, texA, texB, roughness = 0.62) => {
    const geo = new THREE.CylinderGeometry(radius, radius, y1 - y0, hi ? 192 : 128, 1, true, Math.PI, Math.PI * 2);
    const mat = new THREE.MeshPhysicalMaterial({
      map: texA, roughness, metalness: 0, clearcoat: 0.25, clearcoatRoughness: 0.4,
      sheen: 0.4, sheenRoughness: 0.8, sheenColor: new THREE.Color('#ffffff'), side: THREE.DoubleSide,
    });
    const u = { uMap2: { value: texB }, uMix: { value: 0 } };
    mat.onBeforeCompile = (shader) => {
      Object.assign(shader.uniforms, u);
      shader.fragmentShader = shader.fragmentShader
        .replace('#include <common>', `#include <common>
          uniform sampler2D uMap2; uniform float uMix; float vGold;`)
        .replace('#include <map_fragment>', `
          vec4 cA = texture2D(map, vMapUv);
          vec4 cB = texture2D(uMap2, vMapUv);
          float wave = 0.035 * sin(vMapUv.x * 6.2831 * 6.0 + uMix * 9.0) + 0.02 * sin(vMapUv.x * 6.2831 * 17.0);
          float front = mix(-0.15, 1.15, uMix);
          float k = smoothstep(front - 0.06, front + 0.06, (1.0 - vMapUv.y) + wave);
          vec4 lab = mix(cB, cA, k);
          diffuseColor *= lab;
          float gr = lab.g / (lab.r + 1e-4);
          vGold = smoothstep(0.18, 0.32, lab.r - lab.b) * smoothstep(0.62, 0.72, gr) * (1.0 - smoothstep(0.9, 1.0, gr)) * smoothstep(0.22, 0.4, lab.r);
          float edge = 1.0 - smoothstep(0.0, 0.05, abs((1.0 - vMapUv.y) + wave - front));
          diffuseColor.rgb += edge * 0.12 * step(0.001, uMix) * step(uMix, 0.999);
        `)
        .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>
          roughnessFactor = mix(roughnessFactor, 0.22, vGold);`)
        .replace('#include <metalnessmap_fragment>', `#include <metalnessmap_fragment>
          metalnessFactor = mix(metalnessFactor, 1.0, vGold);`);
    };
    const m = new THREE.Mesh(geo, mat);
    m.position.y = (y0 + y1) / 2;
    m.userData.mix = u;
    group.add(m);
    return m;
  };
  const radiusAt = (y) => {
    let best = data.profile.glass[0];
    for (const p of data.profile.glass) if (Math.abs(p[1] - y) < Math.abs(best[1] - y)) best = p;
    return best[0];
  };
  const [l0, l1] = data.label;
  const label = band(l0, l1, radiusAt((l0 + l1) / 2) + 0.007, labels[0], labels[1]);
  const [n0, n1] = data.neck;
  const neck = band(n0, n1, radiusAt((n0 + n1) / 2) + 0.006, necks[0], necks[1], 0.5);

  // cork
  const capPts = data.profile.cap.map(([r, y]) => new THREE.Vector2(Math.max(r, 0.0005), y));
  const cork = new THREE.Mesh(new THREE.LatheGeometry(capPts, hi ? 96 : 64), new THREE.MeshPhysicalMaterial({
    map: corkTex, roughness: 0.48, clearcoat: 0.5, clearcoatRoughness: 0.35, sheen: 0.3,
  }));
  cork.rotation.y = Math.PI;
  group.add(cork);

  /** Show chapter k (0..3) or blend from k to k+1 with mix 0..1 */
  function setLabels(from, to, mix) {
    for (const [m, set] of [[label, labels], [neck, necks]]) {
      m.material.map = set[from];
      m.userData.mix.uMap2.value = set[to];
      m.userData.mix.uMix.value = mix;
    }
  }
  setLabels(0, 0, 0);

  return { group, setLabels, glassMat, height: data.profile.cap[data.profile.cap.length - 1][1] };
}

function makeNeckBand() {
  const c = document.createElement('canvas');
  c.width = 2048; c.height = 240;
  const g = c.getContext('2d');
  g.fillStyle = '#f1f1ef';
  g.fillRect(0, 0, c.width, c.height);
  const grd = g.createLinearGradient(0, 0, 0, c.height);
  grd.addColorStop(0, 'rgba(0,0,0,.06)'); grd.addColorStop(0.5, 'rgba(0,0,0,0)'); grd.addColorStop(1, 'rgba(0,0,0,.06)');
  g.fillStyle = grd; g.fillRect(0, 0, c.width, c.height);
  g.fillStyle = '#b9b9b5';
  g.font = '400 118px Oswald, sans-serif';
  g.textBaseline = 'middle';
  const word = 'BALANCE  ✶  HARMONY  ✶  ';
  const w = g.measureText(word).width;
  const reps = Math.max(1, Math.round(c.width / w));
  g.save();
  g.scale(c.width / (w * reps), 1);
  for (let i = 0; i < reps; i++) g.fillText(word, i * w, c.height / 2 + 6);
  g.restore();
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  t.wrapS = THREE.RepeatWrapping;
  t.anisotropy = 8;
  return t;
}

export function radialTexture(inner = 'rgba(40,30,20,.55)', mid = 'rgba(40,30,20,.25)') {
  const c = document.createElement('canvas');
  c.width = c.height = 256;
  const g = c.getContext('2d');
  const r = g.createRadialGradient(128, 128, 0, 128, 128, 128);
  r.addColorStop(0, inner);
  r.addColorStop(0.35, mid);
  r.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = r;
  g.fillRect(0, 0, 256, 256);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}
