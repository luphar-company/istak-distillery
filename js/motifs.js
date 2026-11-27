/* ISTAK — hand-drawn line-art motifs for the bottle hall backdrops.
   Drawn white-on-transparent into a canvas; the backdrop shader tints them with each theme's accent. */

const W = 2400, H = 1500;
const TAU = Math.PI * 2;

function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a += 0x6d2b79f5;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// compositions are authored on a 2400×1500 board; `map` re-projects them onto the actual canvas shape
let map = (x, y, s) => [x, y, s];
function place(g, fn, x, y, s, rot) {
  const [X, Y, S] = map(x, y, s);
  g.save();
  g.translate(X, Y);
  g.rotate(rot);
  g.scale(S, S);
  fn(g);
  g.restore();
}

/* ---------- elements ---------- */
function leaf(g, len = 220, width = 0.26, veins = 7) {
  g.beginPath();
  g.moveTo(0, 0);
  g.bezierCurveTo(len * 0.28, -len * width, len * 0.78, -len * width * 0.8, len, 0);
  g.bezierCurveTo(len * 0.78, len * width * 0.8, len * 0.28, len * width, 0, 0);
  g.lineWidth = 3;
  g.stroke();
  g.beginPath();
  g.moveTo(-len * 0.08, 0);
  g.quadraticCurveTo(len * 0.5, -len * 0.025, len * 0.97, 0);
  g.lineWidth = 1.8;
  g.stroke();
  g.lineWidth = 1.2;
  for (let i = 1; i < veins; i++) {
    const t = i / veins;
    const px = len * t;
    const amp = len * width * 0.78 * Math.sin(Math.PI * Math.min(1, t * 1.05));
    for (const s of [-1, 1]) {
      g.beginPath();
      g.moveTo(px, -len * 0.012);
      g.quadraticCurveTo(px + len * 0.07, s * amp * 0.45, px + len * 0.13, s * amp * 0.82);
      g.stroke();
    }
  }
}

function mandarin(g, r) {
  const R = rng(r);
  g.lineWidth = 3;
  g.beginPath();
  g.ellipse(0, 0, 150, 134, 0, 0, TAU);
  g.stroke();
  // engraved shading on the lower right
  g.lineWidth = 1.2;
  for (let i = 0; i < 9; i++) {
    g.beginPath();
    g.ellipse(10 + i * 2.2, 8 + i * 2.2, 140 - i * 11, 124 - i * 10, 0, 0.05 * Math.PI, 0.62 * Math.PI);
    g.stroke();
  }
  // peel pores
  for (let i = 0; i < 70; i++) {
    const a = R() * TAU, d = Math.sqrt(R()) * 125;
    const x = Math.cos(a) * d * 1.05, y = Math.sin(a) * d * 0.95;
    if (x + y > 60) continue;
    g.beginPath();
    g.arc(x, y, 1.4 + R() * 1.4, 0, TAU);
    g.fill();
  }
  // calyx
  g.lineWidth = 2;
  for (let k = 0; k < 5; k++) {
    const a = -Math.PI / 2 + (k - 2) * 0.55;
    g.beginPath();
    g.moveTo(0, -132);
    g.quadraticCurveTo(Math.cos(a) * 14, -132 + Math.sin(a) * 6, Math.cos(a) * 22, -128 + Math.sin(a) * 14);
    g.stroke();
  }
  g.beginPath(); g.moveTo(0, -134); g.quadraticCurveTo(6, -160, 18, -176); g.lineWidth = 3; g.stroke();
  place(g, (h) => leaf(h, 230, 0.27, 8), 18, -176, 1, -0.55);
  place(g, (h) => leaf(h, 170, 0.25, 6), 18, -176, 1, -2.35);
}

function blossom(g) {
  g.lineWidth = 2.4;
  for (let k = 0; k < 5; k++) {
    g.save();
    g.rotate((k * TAU) / 5);
    g.beginPath();
    g.moveTo(0, 0);
    g.bezierCurveTo(26, -22, 30, -88, 0, -104);
    g.bezierCurveTo(-30, -88, -26, -22, 0, 0);
    g.stroke();
    g.lineWidth = 1;
    g.beginPath(); g.moveTo(0, -12); g.lineTo(0, -82); g.stroke();
    g.lineWidth = 2.4;
    g.restore();
  }
  g.lineWidth = 1.2;
  for (let k = 0; k < 9; k++) {
    const a = (k * TAU) / 9;
    g.beginPath();
    g.moveTo(0, 0);
    g.lineTo(Math.cos(a) * 30, Math.sin(a) * 30);
    g.stroke();
    g.beginPath();
    g.arc(Math.cos(a) * 32, Math.sin(a) * 32, 3, 0, TAU);
    g.fill();
  }
}

function juniperSprig(g, seed) {
  const R = rng(seed);
  // a gently curving stem
  const pts = [];
  for (let i = 0; i <= 40; i++) {
    const t = i / 40;
    pts.push([t * 520, Math.sin(t * 2.4) * 46 - t * 30]);
  }
  g.lineWidth = 3;
  g.beginPath();
  pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y)));
  g.stroke();
  // whorls of three needles
  g.lineWidth = 1.6;
  for (let i = 2; i < 40; i += 2) {
    const [x, y] = pts[i];
    const [nx, ny] = pts[i + 1];
    const a = Math.atan2(ny - y, nx - x);
    const L = 46 * (1 - i / 60);
    for (const off of [-0.75, 0.75, 0.15]) {
      const b = a + off + (R() - 0.5) * 0.2;
      g.beginPath();
      g.moveTo(x, y);
      g.lineTo(x + Math.cos(b) * L, y + Math.sin(b) * L);
      g.stroke();
    }
  }
  // berry clusters
  for (const idx of [12, 22, 31]) {
    const [x, y] = pts[idx];
    for (let k = 0; k < 3; k++) {
      const bx = x + (R() - 0.3) * 40, by = y + 30 + R() * 36;
      g.lineWidth = 2.4;
      g.beginPath(); g.arc(bx, by, 17, 0, TAU); g.stroke();
      g.lineWidth = 1.1;
      for (let s = 0; s < 4; s++) { g.beginPath(); g.arc(bx + 3, by + 3, 13 - s * 3, 0.1 * Math.PI, 0.7 * Math.PI); g.stroke(); }
      // the three-pointed crown
      for (let s = 0; s < 3; s++) {
        const c = -Math.PI / 2 + (s - 1) * 2.1;
        g.beginPath(); g.moveTo(bx - 4, by - 6); g.lineTo(bx - 4 + Math.cos(c) * 6, by - 6 + Math.sin(c) * 6); g.stroke();
      }
    }
  }
}

function pineBranch(g, seed) {
  const R = rng(seed);
  g.lineWidth = 3.4;
  g.beginPath(); g.moveTo(0, 0); g.quadraticCurveTo(260, -40, 560, 10); g.stroke();
  g.lineWidth = 1.3;
  for (let i = 0; i < 70; i++) {
    const t = i / 70;
    const x = t * 560, y = -40 * 2 * t * (1 - t) * 1.0 + t * 10 - 20 * t * (1 - t);
    const L = 70 * (1 - t * 0.55);
    for (const s of [-1, 1]) {
      const a = s * (0.9 + R() * 0.25) + 0.35;
      g.beginPath(); g.moveTo(x, y); g.lineTo(x + Math.cos(a) * L, y + Math.sin(a) * L * s * s); g.stroke();
    }
  }
}

function ornament(g) {
  g.lineWidth = 1.6;
  g.beginPath(); g.moveTo(0, -260); g.lineTo(0, -122); g.stroke();
  g.lineWidth = 2.6;
  g.beginPath(); g.arc(0, -114, 10, 0, TAU); g.stroke();
  g.strokeRect(-26, -104, 52, 22);
  g.beginPath(); g.arc(0, 10, 96, 0, TAU); g.lineWidth = 3; g.stroke();
  g.lineWidth = 1.4;
  for (const yy of [-30, 0, 30]) {
    g.beginPath(); g.ellipse(0, 10 + yy, Math.sqrt(96 * 96 - yy * yy), 14, 0, 0, Math.PI); g.stroke();
  }
  for (let i = 0; i < 6; i++) { g.beginPath(); g.ellipse(22 + i * 2, 30 + i * 2, 60 - i * 9, 60 - i * 9, 0, 0.1 * Math.PI, 0.55 * Math.PI); g.stroke(); }
}

function star(g, r = 40) {
  g.lineWidth = 2;
  for (let k = 0; k < 4; k++) {
    const a = (k * Math.PI) / 4;
    const L = k % 2 ? r * 0.55 : r;
    g.beginPath(); g.moveTo(-Math.cos(a) * L, -Math.sin(a) * L); g.lineTo(Math.cos(a) * L, Math.sin(a) * L); g.stroke();
  }
}

function snowflake(g) {
  g.lineWidth = 2;
  for (let k = 0; k < 6; k++) {
    g.save();
    g.rotate((k * TAU) / 6);
    g.beginPath(); g.moveTo(0, 0); g.lineTo(0, -80); g.stroke();
    for (const d of [30, 52]) {
      g.beginPath(); g.moveTo(0, -d); g.lineTo(14, -d - 14); g.moveTo(0, -d); g.lineTo(-14, -d - 14); g.stroke();
    }
    g.restore();
  }
}

/* ---------- compositions (keep the centre clear: the bottle stands there) ---------- */
const COMPOSE = {
  botanical(g) {
    place(g, (h) => juniperSprig(h, 3), 120, 300, 1.55, 0.25);
    place(g, (h) => juniperSprig(h, 8), 2330, 1220, 1.6, Math.PI + 0.2);
    place(g, (h) => leaf(h, 320, 0.24, 9), 260, 1180, 1.3, -0.9);
    place(g, (h) => leaf(h, 260, 0.25, 8), 2120, 260, 1.25, 2.5);
    place(g, (h) => leaf(h, 200, 0.25, 7), 1700, 1340, 1.1, -0.4);
    place(g, (h) => juniperSprig(h, 13), 1640, 90, 0.95, 0.35);
  },
  mandarin(g) {
    place(g, (h) => mandarin(h, 1), 360, 420, 1.55, -0.2);
    place(g, (h) => mandarin(h, 2), 2050, 1080, 1.75, 0.35);
    place(g, (h) => blossom(h), 470, 1170, 1.2, 0.3);
    place(g, (h) => blossom(h), 1880, 330, 1.05, -0.5);
    place(g, (h) => leaf(h, 260, 0.27, 8), 1660, 1330, 1.1, -0.3);
    place(g, (h) => blossom(h), 2280, 640, 0.7, 0.9);
    place(g, (h) => leaf(h, 220, 0.26, 7), 90, 820, 1.2, 0.6);
  },
  christmas(g) {
    place(g, (h) => pineBranch(h, 4), -40, 230, 1.4, 0.18);
    place(g, (h) => pineBranch(h, 9), 2440, 1260, 1.5, Math.PI + 0.12);
    place(g, (h) => ornament(h), 2080, 520, 1.3, 0.05);
    place(g, (h) => ornament(h), 330, 1040, 1.05, -0.08);
    [[620, 300, 1.1], [1820, 1180, 0.8], [180, 680, 0.7], [2250, 220, 0.9], [1650, 160, 0.6], [760, 1330, 0.75]].forEach(([x, y, s], i) =>
      place(g, (h) => (i % 2 ? snowflake(h) : star(h, 46)), x, y, s, i * 0.4));
  },
  bar(g) {
    const notes = [
      ['for Ani —', 210, 300, 150, -0.12], ['happy birthday', 320, 1150, 132, 0.08],
      ['26 · 04 · 2026', 1900, 330, 96, 0.1], ['salut!', 2140, 1120, 170, -0.16],
      ['with love, L.', 1760, 1360, 104, -0.05], ['cheers ✶', 160, 760, 96, 0.14],
      ['to us', 2210, 760, 120, 0.06],
    ];
    g.textBaseline = 'middle';
    notes.forEach(([t, x, y, px, a]) => {
      place(g, (h) => {
        h.font = `300 ${px}px Jost, sans-serif`;
        const w = h.measureText(t).width;
        h.fillText(t, -w / 2, 0);
        // a hand-drawn underline
        h.lineWidth = 2.4;
        h.beginPath(); h.moveTo(-w / 2, px * 0.55); h.bezierCurveTo(-w * 0.2, px * 0.62, w * 0.2, px * 0.48, w * 0.45, px * 0.6); h.stroke();
      }, x + (x < 1200 ? 160 : -160), y, 1, a);
    });
  },
};

/** aspect = width / height of the surface the backdrop covers */
export function motifCanvas(kind, aspect = W / H) {
  const c = document.createElement('canvas');
  c.width = aspect >= 1 ? W : 1500;
  c.height = Math.round(c.width / aspect);
  // the backdrop plane is 1.3× the view, so only the middle ~77% is on screen: lay out inside that
  const V0 = 0.13, VS = 0.74;
  const k = Math.min(c.width / W, c.height / H) * VS * (aspect < 1 ? 1.5 : 1.12);
  map = (x, y, s) => [(V0 + VS * (x / W)) * c.width, (V0 + VS * (y / H)) * c.height, s * k];
  const g = c.getContext('2d');
  // heavier, confident engraving strokes
  const stroke = g.stroke.bind(g);
  g.stroke = (...a) => { const lw = g.lineWidth; g.lineWidth = lw * 1.7; stroke(...a); g.lineWidth = lw; };
  g.strokeStyle = '#fff';
  g.fillStyle = '#fff';
  g.lineCap = 'round';
  g.lineJoin = 'round';
  COMPOSE[kind](g);
  return c;
}
