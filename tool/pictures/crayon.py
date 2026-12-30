"""Turns a flat drawing (SVG) into a wax-crayon drawing on see-through paper.

Every shape is coloured in on its own: a crayon is rubbed back and forth over
it, so the paper shows through between the strokes, and the outlines are drawn
twice by a slightly shaky hand.
"""
import re, zlib, io, math
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
from scipy.special import erf
from xml.etree import ElementTree as ET
from PIL import Image

S = 720          # working size
OUT = 240        # size of the finished picture
K = S / OUT

def _noise(rng, sigma, shape=(S, S)):
    sx, sy = (sigma, sigma) if np.isscalar(sigma) else sigma
    n = gaussian_filter(rng.standard_normal(shape), (sy, sx), mode='wrap')
    return n / (n.std() + 1e-9)
_even = lambda n: 0.5 * (1 + erf(n / math.sqrt(2)))
_smooth = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))

_paper_rng = np.random.default_rng(7)
PAPER = _even(0.8 * _noise(_paper_rng, 1.15 * K) + 0.55 * _noise(_paper_rng, 0.6 * K) + 0.35 * _noise(_paper_rng, 2.6 * K))
YY, XX = np.mgrid[0:S, 0:S].astype(float)

def hexrgb(h):
    h = h.lstrip('#'); h = ''.join(c * 2 for c in h) if len(h) == 3 else h
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) / 255

def _shake(mask, rng, big, small):
    """The outline of a shape as a hand would follow it."""
    dx = big * _noise(rng, 26 * K) + small * _noise(rng, 5 * K)
    dy = big * _noise(rng, 26 * K) + small * _noise(rng, 5 * K)
    return map_coordinates(mask, [YY + dy, XX + dx], order=1, mode='constant')

def _inside(mask):
    """Distance to the edge: positive inside the shape, negative outside."""
    m = mask > 0.5
    return distance_transform_edt(m) - distance_transform_edt(~m)

def fill(canvas, mask, colour, rng, angle=None, press=0.80, width=13, neat=0.5, clear=False):
    """Colours a shape in with a crayon rubbed back and forth. With [clear] the
    shape hides what was drawn before it."""
    if mask.max() < 0.5: return
    m = _shake(mask, rng, 1.3 * K, 0.6 * K); d = _inside(m)
    if clear: canvas[..., 3] *= 1 - _smooth(d, -1.0 * K, 0.6 * K)
    a = math.radians(rng.uniform(28, 62) if angle is None else angle)
    u = XX * math.cos(a) + YY * math.sin(a); v = -XX * math.sin(a) + YY * math.cos(a)
    w = width * K
    v = v + 2.2 * K * _noise(rng, 30 * K) + rng.uniform(0, w)
    row = np.floor(v / w).astype(int); row -= row.min(); t = v / w - np.floor(v / w)
    r1 = rng.uniform(-1, 1, row.max() + 2)[row]; r2 = rng.uniform(0, 1, row.max() + 2)[row]
    ridge = 1 - np.abs(2 * t - 1) ** 2.2                       # hard in the middle of a stroke
    # streaks along the stroke
    k = np.random.default_rng(int(rng.integers(1 << 30)))
    st = map_coordinates(_noise(k, (14 * K, 0.9 * K)), [(v % S), (u % S)], order=1, mode='wrap')
    p = press - 0.16 + 0.24 * ridge + 0.07 * r1 + 0.06 * st + 0.07 * _noise(rng, 20 * K)
    # some strokes stop short of the line, some go a little over it
    edge = _smooth(d + (r1 * 2.6 + 0.6 * _noise(rng, 2.2 * K)) * K * (1 - neat) + 0.4 * K, -0.9 * K, 0.9 * K)
    wax = _smooth(PAPER, 1 - p - 0.13, 1 - p + 0.13) * edge
    base = hexrgb(colour); dark = base * np.array([.80, .77, .78]); light = 1 - (1 - base) * 0.86
    heavy = np.clip(0.42 + 0.30 * (p - press) / 0.15 + 0.16 * st + 0.10 * (r2 - .5), 0, 1)[..., None]
    col = light * (1 - heavy) + (base * .55 + dark * .45) * heavy
    _lay(canvas, wax * 0.97, col)

def line(canvas, mask, colour, rng, press=0.86, passes=2):
    """Draws an outline, twice, never in exactly the same place."""
    if mask.max() < 0.5: return
    for n in range(passes):
        m = _shake(mask, rng, (1.0 if n == 0 else 1.7) * K, 0.55 * K); d = _inside(m)
        half = max(1.2 * K, np.percentile(d[d > 0], 92)) if (d > 0).any() else K
        core = np.clip(d / half, 0, 1)
        p = press - 0.20 * (1 - core) - (0.0 if n == 0 else 0.20) + 0.09 * _noise(rng, 9 * K)
        thin = 0.0 if n == 0 else 0.35 * half
        edge = _smooth(d - thin + 0.5 * K * _noise(rng, 1.6 * K), -0.7 * K, 0.8 * K)
        wax = _smooth(PAPER, 1 - p - 0.12, 1 - p + 0.12) * edge
        base = hexrgb(colour); lift = _even(_noise(rng, 7 * K))[..., None]
        _lay(canvas, wax * 0.96, base * (0.86 + 0.0 * lift) + 0.10 * lift)

def _lay(canvas, a, col):
    a = a[..., None]; o = canvas[..., 3:4]
    na = a + o * (1 - a)
    canvas[..., :3] = np.where(na > 1e-6, (col * a + canvas[..., :3] * o * (1 - a)) / np.maximum(na, 1e-6), 0)
    canvas[..., 3:4] = na

def finish(canvas, out=OUT):
    pre = canvas.copy(); pre[..., :3] *= pre[..., 3:4]
    im = np.stack([np.asarray(Image.fromarray(pre[..., c].astype(np.float32), 'F').resize((out, out), Image.BOX)) for c in range(4)], -1)
    a = im[..., 3:4]; rgb = np.where(a > 1e-4, im[..., :3] / np.maximum(a, 1e-4), 0)
    return Image.fromarray((np.clip(np.concatenate([rgb, a], -1), 0, 1) * 255 + .5).astype(np.uint8), 'RGBA')

# ── reading an SVG: one mask per filled shape and per outline ────────────────
CLEAR = True      # outlined shapes cover what is behind them
KEEP = ('fill', 'stroke', 'stroke-width', 'stroke-linecap', 'stroke-linejoin', 'stroke-miterlimit', 'fill-rule', 'opacity')
def layers(body):
    root = ET.fromstring(f'<g xmlns:xlink="http://www.w3.org/1999/xlink">{body}</g>'); out = []
    ids = {e.attrib['id']: e for e in root.iter() if 'id' in e.attrib}
    def walk(e, inh, tr):
        tag = e.tag.split('}')[-1]; a = {**inh, **{k: v for k, v in e.attrib.items() if k in KEEP}}
        t = tr + ([e.attrib['transform']] if 'transform' in e.attrib else [])
        if tag == 'defs': return
        if tag == 'use':
            ref = next(v for k, v in e.attrib.items() if k.endswith('href'))[1:]
            x, y = e.attrib.get('x', 0), e.attrib.get('y', 0)
            return walk(ids[ref], a, t + [f'translate({x} {y})'])
        if tag in ('g', 'svg'):
            for c in e: walk(c, a, t)
            return
        if tag not in ('path', 'circle', 'ellipse', 'rect', 'line', 'polyline', 'polygon'): return
        geo = ' '.join(f'{k}="{v}"' for k, v in e.attrib.items() if k not in KEEP and k not in ('transform', 'data-press', 'data-angle', 'data-width', 'data-seed'))
        wrap = lambda s: ''.join(f'<g transform="{x}">' for x in t) + s + '</g>' * len(t)
        f = a.get('fill', '#000'); s = a.get('stroke', 'none'); rule = f'fill-rule="{a["fill-rule"]}"' if 'fill-rule' in a else ''
        opt = {k[5:]: float(v) for k, v in e.attrib.items() if k in ('data-press', 'data-angle', 'data-width')}
        if f != 'none' and tag != 'line': out.append(('fill', f, wrap(f'<{tag} {geo} {rule} fill="#000"/>'), {**opt, **({'clear': True} if s != 'none' and CLEAR else {})}))
        if s != 'none':
            st = ' '.join(f'{k}="{v}"' for k, v in a.items() if k.startswith('stroke-'))
            out.append(('line', s, wrap(f'<{tag} {geo} fill="none" stroke="#000" {st}/>'), opt))
    walk(root, {}, [])
    return out

def masks(pg, items, box):
    """Renders every layer on its own, many at a time."""
    n = len(items); res = []
    for i in range(0, n, 12):
        part = items[i:i + 12]
        pg.set_viewport_size({'width': S * 4, 'height': S * 3})
        pg.set_content('<style>*{margin:0;padding:0}svg{position:absolute}</style>' + ''.join(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{box}" width="{S}" height="{S}" style="left:{(j%4)*S}px;top:{(j//4)*S}px;overflow:hidden">{x[2]}</svg>' for j, x in enumerate(part)))
        im = np.asarray(Image.open(io.BytesIO(pg.screenshot(omit_background=True))).convert('RGBA'))[..., 3] / 255.0
        res += [im[(j // 4) * S:(j // 4 + 1) * S, (j % 4) * S:(j % 4 + 1) * S] for j in range(len(part))]
    return res

INK = '#3b342a'
def draw(pg, body, box='0 0 72 72', seed=0, ink=INK, fillopt=None, lineopt=None, out=OUT, paper=True):
    items = layers(body); ms = masks(pg, items, box); canvas = np.zeros((S, S, 4))
    for n, ((kind, colour, _, opt), m) in enumerate(zip(items, ms)):
        rng = np.random.default_rng([seed, n, 11])
        dark = colour.lower() in ('#000', '#000000', 'currentcolor', 'black')
        if colour.lower() in ('#fff', '#ffffff', 'white'): colour = '#f9f2e2'
        if kind == 'fill': fill(canvas, m, ink if dark else colour, rng, **{**(fillopt or {}), **opt})
        else: line(canvas, m, ink if dark else colour, rng, **(lineopt or {}))
    if paper:       # cut out of white paper, so a coloured card never shows through the wax
        sheet = np.zeros_like(canvas); sheet[..., :3] = hexrgb('#fffbf1'); whole = np.max(ms, axis=0)
        sheet[..., 3] = gaussian_filter(np.maximum(whole, canvas[..., 3] > .5).astype(float), 1.0)
        top = canvas[..., 3:4]; a = top + sheet[..., 3:4] * (1 - top)
        canvas = np.concatenate([(canvas[..., :3] * top + sheet[..., :3] * sheet[..., 3:4] * (1 - top)) / np.maximum(a, 1e-6), a], -1)
    return finish(canvas, out)

def seed_of(name): return zlib.crc32(name.encode())
