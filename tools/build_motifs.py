"""Cut the illustration band (outside the central arch) from each unwrapped label and turn it
into a grayscale alpha 'engraving' used as the themed backdrop motif in the bottle hall.

usage: python3 build_motifs.py <dir with label-*.rgb + bottle.json> <out dir>
Outputs raw 8-bit gray files motif-<key>.gray (+ sizes in motifs.json); encode with ffmpeg.
"""
import json, os, sys

SRC, OUT = sys.argv[1], sys.argv[2]
meta = json.load(open(os.path.join(SRC, 'bottle.json')))['meta']
U0, U1 = 0.625, 0.875  # one side band of the wrap: pure illustration
sizes = {}
for key in ['botanical', 'mandarin', 'christmas']:
    w, h = meta[key]['label_size']
    d = open(os.path.join(SRC, f'label-{key}.rgb'), 'rb').read()
    x0, x1 = int(U0 * w), int(U1 * w)
    # background colour = median of the brightest/most common pixels along the top rows
    samples = []
    for y in range(2, 8):
        for x in range(x0, x1, 7):
            i = (y * w + x) * 3
            samples.append((d[i], d[i + 1], d[i + 2]))
    if key == 'christmas':
        samples.sort(key=lambda c: c[0] - c[1])  # reddest
        bg = samples[len(samples) * 3 // 4]
    else:
        samples.sort(key=lambda c: sum(c))       # paper = the brightest pixels
        bg = samples[int(len(samples) * 0.97)]
    out = bytearray()
    for y in range(h):
        for x in range(x0, x1):
            i = (y * w + x) * 3
            r, g, b = d[i], d[i + 1], d[i + 2]
            dist = ((r - bg[0]) ** 2 + (g - bg[1]) ** 2 + (b - bg[2]) ** 2) ** 0.5 / 255
            a = max(0.0, min(1.0, (dist - 0.12) * 1.9))
            out.append(int(a * 255))
    open(os.path.join(OUT, f'motif-{key}.gray'), 'wb').write(out)
    sizes[key] = [x1 - x0, h]
    print(key, 'bg', bg, sizes[key])
json.dump(sizes, open(os.path.join(OUT, 'motifs.json'), 'w'))
