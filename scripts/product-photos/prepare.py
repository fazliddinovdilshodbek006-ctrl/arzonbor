"""
Builds shop-style product shots from chosen Wikimedia Commons photos:
background removed, colour polished, product placed large on a clean white
square with a soft natural shadow under each piece.

selection.json maps an output name to a list of "pieces":
  { "eggs": [ {"n": 3, "rotate": -90, "x": 0.5, "y": 0.5, "w": 0.6} ],
    "bread": [ {"n": 1, "x": 0.4, "y": 0.62, "w": 0.7},
               {"n": 4, "x": 0.68, "y": 0.42, "w": 0.55, "behind": true} ] }
  n       candidate number on the item's contact sheet
  from    take the candidate from another item's sheet (defaults to the key)
  rotate  degrees counter-clockwise; flip: mirror horizontally
  x, y    centre of the piece (0..1 of the square); w = max width, h = max height
  crop    [left, top, right, bottom] fractions of the source photo, applied first
  keep_bg do not remove the background
  squash  vertical scale (e.g. 0.45 makes a top-down flatbread look like it lies flat)
  v1      take the candidate from the first search round (candidates/meta.json)
A plain number is shorthand for one centred piece.

Output: apps/miniapp/public/products/<name>.jpg and credits.json.
"""
import io
import json
import os
import urllib.request

from PIL import Image, ImageEnhance, ImageFilter
from rembg import new_session, remove

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
META = os.path.join(HERE, 'candidates2', 'meta.json')
META_V1 = os.path.join(HERE, 'candidates', 'meta.json')  # first search round
OUT = os.path.join(ROOT, 'apps', 'miniapp', 'public', 'products')
UA = 'ArzonBorImageBot/1.0 (https://github.com/fazliddinovdilshodbek006-ctrl/arzonbor)'
SIZE = 1000


def fetch(url):
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        return Image.open(io.BytesIO(r.read()))


def polish(img):
    alpha = img.getchannel('A')
    alpha = alpha.point(lambda a: 0 if a < 24 else a).filter(ImageFilter.GaussianBlur(0.6))
    rgb = img.convert('RGB')
    rgb = ImageEnhance.Brightness(rgb).enhance(1.05)
    rgb = ImageEnhance.Contrast(rgb).enhance(1.10)
    rgb = ImageEnhance.Color(rgb).enhance(1.15)
    rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=80, threshold=2))
    out = rgb.convert('RGBA')
    out.putalpha(alpha)
    return out


def cutout(src, piece, session):
    if piece.get('crop'):
        l, t, r, b = piece['crop']
        src = src.crop((int(l * src.width), int(t * src.height), int(r * src.width), int(b * src.height)))
    img = src.convert('RGBA') if piece.get('keep_bg') else remove(src.convert('RGBA'), session=session, post_process_mask=True)
    if piece.get('flip'):
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
    if piece.get('rotate'):
        img = img.rotate(piece['rotate'], expand=True, resample=Image.BICUBIC)
    if piece.get('squash'):
        img = img.resize((img.width, max(1, int(img.height * piece['squash']))), Image.LANCZOS)
    bbox = img.getchannel('A').getbbox()
    return polish(img.crop(bbox) if bbox else img)


def place(canvas, img, piece):
    w = piece.get('w', 0.86) * SIZE
    h = piece.get('h', 0.86) * SIZE
    scale = min(w / img.width, h / img.height)
    img = img.resize((max(1, int(img.width * scale)), max(1, int(img.height * scale))), Image.LANCZOS)
    cx, cy = piece.get('x', 0.5) * SIZE, piece.get('y', 0.5) * SIZE
    x, y = int(cx - img.width / 2), int(cy - img.height / 2)
    # soft contact shadow: the piece's own silhouette, squashed under its base
    sil = img.getchannel('A').resize((img.width, max(4, img.height // 7)))
    shadow = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    dark = Image.new('RGBA', sil.size, (40, 30, 20, 255))
    dark.putalpha(sil.point(lambda a: int(a * 0.35)))
    shadow.alpha_composite(dark, (max(0, x), max(0, min(SIZE - sil.height, y + img.height - sil.height // 2))))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    canvas.alpha_composite(shadow)
    canvas.alpha_composite(img, (max(0, x), max(0, y)))


def main():
    selection = json.load(open(os.path.join(HERE, 'selection.json')))
    meta = json.load(open(META))
    meta_v1 = json.load(open(META_V1))
    session = new_session('isnet-general-use')
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):  # drop photos that are no longer selected
        if f.endswith('.jpg') and f[:-4] not in selection:
            os.remove(os.path.join(OUT, f))
    credits = {}
    for key, spec in selection.items():
        pieces = [{'n': spec}] if isinstance(spec, int) else spec
        canvas = Image.new('RGBA', (SIZE, SIZE), (255, 255, 255, 255))
        cut = []
        for piece in pieces:
            c = (meta_v1 if piece.get('v1') else meta)[piece.get('from', key)][piece['n']]
            cut.append((piece, cutout(fetch(c['thumb']), piece, session), c))
        for piece, img, _ in sorted(cut, key=lambda t: not t[0].get('behind')):
            place(canvas, img, piece)
        canvas.convert('RGB').save(os.path.join(OUT, f'{key}.jpg'), quality=88, optimize=True, progressive=True)
        credits[key] = [{'source': c['page'], 'author': c['artist'], 'license': c['license']} for _, _, c in cut]
        print(key, flush=True)
    json.dump(credits, open(os.path.join(OUT, 'credits.json'), 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
