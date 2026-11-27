"""Build the 202 x Tigran Tsitoghtsyan bottle assets from its product cutout.

- lathe profile (body + cap) from the alpha silhouette
- a full-height 'skin' texture: the front artwork unwrapped from the photo, flat-field corrected so
  the coating reads white (the photo's own lighting is divided out), fading into plain white on the back

usage: python3 build_tigran.py <in.rgba> <width> <height> <out dir>
"""
import json, math, os, sys

SRC, W, H, OUT = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
d = open(SRC, 'rb').read()
A = lambda x, y: d[(y * W + x) * 4 + 3]
WHITE = (242, 241, 237)

rows = {}
for y in range(H):
    xs = next((x for x in range(W) if A(x, y) > 128), None)
    if xs is None:
        continue
    xe = next(x for x in range(W - 1, -1, -1) if A(x, y) > 128)
    rows[y] = (xs, xe)
ys = sorted(rows)
top, bottom = ys[0], ys[-1]
hw = lambda y: (rows[y][1] - rows[y][0]) / 2
R = sorted(hw(y) for y in ys)[int(len(ys) * 0.9)]
mid = [y for y in ys if hw(y) > R * 0.97]
cx = sorted((rows[y][0] + rows[y][1]) / 2 for y in mid)[len(mid) // 2]


def px(x, y):
    x = max(0.0, min(W - 1.001, x))
    x0 = int(x); f = x - x0
    i0 = (y * W + x0) * 4; i1 = i0 + 4
    return [d[i0 + k] * (1 - f) + d[i1 + k] * f for k in range(3)]


# cap = dark, low-saturation rows at the top (sampled down the centre line)
cap_bottom = top
for y in ys[:int(len(ys) * 0.3)]:
    r, g, b = px(cx, y)
    if (r + g + b) / 3 < 150:
        cap_bottom = y
cap_bottom += 2

# flat-field reference: coat colour per angle, from a clean band just under the shoulder (left half is art-free)
shoulder_rows = [y for y in mid[:40]]
band = shoulder_rows[:14]
def coat(theta):
    acc = [0, 0, 0]; n = 0
    for y in band:
        x = cx + hw(y) * 0.985 * math.sin(theta)
        p = px(x, y)
        for k in range(3): acc[k] += p[k]
        n += 1
    return [a / n for a in acc]
# the clean side is the left (theta < 0); mirror it for the right so the hair/art doesn't pollute it
coat_lut = {}
STEPS = 360
for i in range(STEPS + 1):
    th = -math.pi / 2 + math.pi * i / STEPS
    coat_lut[i] = coat(-abs(th))
def coat_at(th):
    i = int(round((th + math.pi / 2) / math.pi * STEPS))
    return coat_lut[max(0, min(STEPS, i))]

FRONT = math.radians(62)
FADE = math.radians(16)
TW = 2048
out = bytearray()
skin_rows = [y for y in ys if y >= cap_bottom]

# vertical flat-field: brightness of an art-free strip (theta = -64deg) per row, smoothed
REF = math.radians(-64)
lum = lambda p: 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]
base_l = lum(coat_at(REF))
raw = []
for y in skin_rows:
    r = hw(y) * 0.985
    c = (rows[y][0] + rows[y][1]) / 2
    vals = []
    for s in range(-60, 61, 2):
        th = math.radians(s)
        vals.append(lum(px(c + r * math.sin(th), y)) / max(lum(coat_at(th)), 1))
    vals.sort()
    raw.append(vals[int(len(vals) * 0.9)])  # the coat is the brightest thing on the row
row_f = []
for i in range(len(raw)):
    win = sorted(raw[max(0, i - 30): i + 31])
    row_f.append(max(0.7, min(1.4, win[len(win) // 2])))

for yi, y in enumerate(skin_rows):
    r = hw(y) * 0.985
    c = (rows[y][0] + rows[y][1]) / 2
    rf = row_f[yi]
    for i in range(TW):
        th = i / TW * 2 * math.pi - math.pi        # u = .5 is the front
        a = abs(th)
        if a > FRONT + FADE:
            out += bytes(WHITE); continue
        p = px(c + r * math.sin(th), y)
        cc = coat_at(th)
        col = [max(0, min(255, p[k] / max(cc[k] * rf, 1) * WHITE[k])) for k in range(3)]
        w = 1.0 if a <= FRONT else 1 - (a - FRONT) / FADE
        w = w * w * (3 - 2 * w)
        out += bytes(int(col[k] * w + WHITE[k] * (1 - w)) for k in range(3))
open(os.path.join(OUT, 'tigran-skin.rgb'), 'wb').write(out)

# profiles (body radius units, y up from the base)
body = []
for y in range(bottom, cap_bottom - 1, -3):
    if y in rows:
        body.append([round(hw(y) / R, 4), round((bottom - y) / R, 4)])
cap = []
for y in range(cap_bottom, top - 1, -2):
    cap.append([round(hw(y) / R, 4), round((bottom - y) / R, 4)])
cap_col = px(cx, (top + cap_bottom) // 2)
json.dump({
    'body': body, 'cap': cap, 'skin': [TW, len(skin_rows)],
    'skinY': [0, round((bottom - cap_bottom) / R, 4)], 'capColor': [int(v) for v in cap_col],
}, open(os.path.join(OUT, 'tigran.json'), 'w'))
print('R', R, 'cx', cx, 'top', top, 'cap_bottom', cap_bottom, 'bottom', bottom, 'skin', TW, len(skin_rows), 'cap', cap_col)
