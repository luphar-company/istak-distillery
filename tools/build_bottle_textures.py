"""Build 3D bottle assets from the 202 product cutouts.

Reads raw RGBA (1080x1080) cutouts, extracts the lathe profile from the alpha
silhouette and unwraps the cylindrical label / neck band / cork into flat
textures (raw RGB, converted to webp afterwards with ffmpeg).
"""
import json, math, sys, os

SRC = sys.argv[1]   # dir with <name>.rgba
OUT = sys.argv[2]   # output dir
W = H = 1080
BOTTLES = {
    'botanical': 'Botanical_Dry_Gin',
    'mandarin': 'Mandarin',
    'bar': 'Bar_Edition',
    'christmas': 'Christmas_Edition',
}
# normalised (body radius = 1, base = 0) band positions, measured on Botanical
LABEL = (0.60, 2.35)
NECK = (3.33, 3.57)
L = math.radians(52)


def load(name):
    return open(os.path.join(SRC, name + '.rgba'), 'rb').read()


def silhouette(d):
    rows = {}
    for y in range(H):
        base = y * W * 4
        xs = None
        xe = None
        for x in range(W):
            if d[base + x * 4 + 3] > 128:
                xs = x
                break
        if xs is None:
            continue
        for x in range(W - 1, -1, -1):
            if d[base + x * 4 + 3] > 128:
                xe = x
                break
        rows[y] = (xs, xe)
    return rows


def norm(rows):
    ys = sorted(rows)
    top, bottom = ys[0], ys[-1]
    hws = sorted((rows[y][1] - rows[y][0]) / 2 for y in ys)
    R = hws[int(len(hws) * 0.9)]  # body radius ~ upper decile
    mid = [y for y in ys if (rows[y][1] - rows[y][0]) / 2 > R * 0.97]
    cx = sorted((rows[y][0] + rows[y][1]) / 2 for y in mid)[len(mid) // 2]
    # cap: from top until half-width drops by >12% (cork -> neck step)
    cap_hw = (rows[top + 30][1] - rows[top + 30][0]) / 2
    cap_bottom = top + 30
    for y in ys[30:]:
        if (rows[y][1] - rows[y][0]) / 2 < cap_hw * 0.88:
            cap_bottom = y
            break
    return dict(top=top, bottom=bottom, R=R, cx=cx, cap_bottom=cap_bottom)


def sample(d, x, y):
    x = max(0.0, min(W - 1.001, x))
    x0 = int(x)
    f = x - x0
    i0 = (y * W + x0) * 4
    i1 = i0 + 4
    return [d[i0 + k] * (1 - f) + d[i1 + k] * f for k in range(3)]


def make_fold(L, L1):
    band = L - L1

    def pp(x):
        m = x % (2 * band)
        return m if m <= band else 2 * band - m

    def fold_pair(t):
        """(theta', weight) pairs: front shown as-is, repeated on the back,
        sides filled by ping-ponging the pattern band [L1, L] from both edges."""
        s = 1 if t >= 0 else -1
        a = abs(t)
        if a <= L:
            return [(t, 1.0)]
        if a >= math.pi - L:
            return [(t - s * math.pi, 1.0)]
        gap = math.pi - 2 * L
        d = a - L
        e = (math.pi - L) - a
        w = d / gap
        w = w * w * (3 - 2 * w)
        return [(s * (L - pp(d)), 1 - w), (s * (-L + pp(e)), w)]

    return fold_pair


def unwrap(d, rows, n, y0n, y1n, out_w, radius_from_row=True, fold=None):
    """Unwrap band between normalised heights y0n..y1n (y1n higher)."""
    ry_top = int(round(n['bottom'] - y1n * n['R']))
    ry_bot = int(round(n['bottom'] - y0n * n['R']))
    out = bytearray()
    cols = [fold(i / out_w * 2 * math.pi - math.pi) for i in range(out_w)]
    for y in range(ry_top, ry_bot + 1):
        xs, xe = rows.get(y, (n['cx'] - n['R'], n['cx'] + n['R']))
        r = (xe - xs) / 2 * 0.985 if radius_from_row else n['R']
        c = (xs + xe) / 2
        for pairs in cols:
            acc = [0.0, 0.0, 0.0]
            for th, wgt in pairs:
                px = sample(d, c + r * math.sin(th), y)
                for k in range(3):
                    acc[k] += px[k] * wgt
            out += bytes(int(max(0, min(255, v))) for v in acc)
    return out, out_w, ry_bot - ry_top + 1


def main():
    meta = {}
    profile = None
    for key, name in BOTTLES.items():
        d = load(name)
        rows = silhouette(d)
        n = norm(rows)
        meta[key] = n
        print(key, n, file=sys.stderr)
        fl = make_fold(math.radians(43), math.radians(41)) if key == 'bar' else make_fold(math.radians(60), math.radians(45))
        lab, w, h = unwrap(d, rows, n, *LABEL, out_w=2048, fold=fl)
        open(os.path.join(OUT, f'label-{key}.rgb'), 'wb').write(lab)
        meta[key]['label_size'] = [w, h]
        nk, w2, h2 = unwrap(d, rows, n, *NECK, out_w=1024, fold=make_fold(math.radians(30), math.radians(4)))
        open(os.path.join(OUT, f'neck-{key}.rgb'), 'wb').write(nk)
        meta[key]['neck_size'] = [w2, h2]
        if key == 'botanical':
            capn0 = (n['bottom'] - n['cap_bottom'] + 14) / n['R']
            capn1 = (n['bottom'] - n['top'] - 6) / n['R']
            meta['cork_band'] = [capn0, capn1]
            ck, w3, h3 = unwrap(d, rows, n, capn0, capn1, out_w=1024, fold=make_fold(math.radians(55), math.radians(5)))
            open(os.path.join(OUT, 'cork.rgb'), 'wb').write(ck)
            meta['cork_size'] = [w3, h3]
            # lathe profile (glass, below the cork) and cap profile
            pts = []
            for y in range(n['bottom'], n['cap_bottom'] - 1, -3):
                if y not in rows:
                    continue
                xs, xe = rows[y]
                pts.append([round((xe - xs) / 2 / n['R'], 4), round((n['bottom'] - y) / n['R'], 4)])
            cap = []
            for y in range(n['cap_bottom'], n['top'] - 1, -2):
                xs, xe = rows[y]
                cap.append([round((xe - xs) / 2 / n['R'], 4), round((n['bottom'] - y) / n['R'], 4)])
            profile = {'glass': pts, 'cap': cap}
            # average top colour of the cork for the cap disc
            yy = n['top'] + 6
            xs, xe = rows[yy]
            cols = [sample(d, x, yy) for x in range(int(xs) + 10, int(xe) - 10, 3)]
            meta['cork_color'] = [int(sum(c[k] for c in cols) / len(cols)) for k in range(3)]
    json.dump({'meta': meta, 'profile': profile, 'label': LABEL, 'neck': NECK}, open(os.path.join(OUT, 'bottle.json'), 'w'))


main()
