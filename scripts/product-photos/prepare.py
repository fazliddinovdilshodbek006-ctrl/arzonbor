"""
Turns the chosen candidate photos into shop-style product shots: background
removed, product centred on a clean white square with a soft shadow.

selection.json: { "<item>": <candidate number> | {"n": <n>, "keep_bg": true} }
Output: apps/miniapp/public/products/<item>.jpg and credits.json (author/licence).
"""
import json
import os

from PIL import Image, ImageEnhance, ImageFilter
from rembg import new_session, remove

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
CAND = os.path.join(HERE, 'candidates')
OUT = os.path.join(ROOT, 'apps', 'miniapp', 'public', 'products')
SIZE = 800
FILL = 0.84  # product takes up to 84% of the square


def polish(img: Image.Image) -> Image.Image:
    """Shop-window look: livelier colour, a bit more contrast and crispness,
    clean (slightly feathered) edges."""
    alpha = img.getchannel('A')
    alpha = alpha.point(lambda a: 0 if a < 24 else a).filter(ImageFilter.GaussianBlur(0.7))
    rgb = img.convert('RGB')
    rgb = ImageEnhance.Brightness(rgb).enhance(1.04)
    rgb = ImageEnhance.Contrast(rgb).enhance(1.10)
    rgb = ImageEnhance.Color(rgb).enhance(1.18)
    rgb = rgb.filter(ImageFilter.UnsharpMask(radius=2, percent=70, threshold=2))
    out = rgb.convert('RGBA')
    out.putalpha(alpha)
    return out


def on_white(img: Image.Image) -> Image.Image:
    img = polish(img)
    bbox = img.getchannel('A').getbbox()
    if bbox:
        img = img.crop(bbox)
    scale = min(SIZE * FILL / img.width, SIZE * FILL / img.height)
    img = img.resize((max(1, int(img.width * scale)), max(1, int(img.height * scale))), Image.LANCZOS)
    canvas = Image.new('RGBA', (SIZE, SIZE), (255, 255, 255, 255))
    x = (SIZE - img.width) // 2
    y = (SIZE - img.height) // 2 + int(SIZE * 0.02)
    # soft contact shadow under the product
    shadow = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    sh = Image.new('L', (int(img.width * 0.75), max(10, int(img.height * 0.07))), 70)
    shadow.paste((0, 0, 0, 255), (x + int(img.width * 0.1), y + img.height - sh.height // 2), sh)
    shadow = shadow.filter(ImageFilter.GaussianBlur(22))
    canvas = Image.alpha_composite(canvas, shadow)
    canvas.alpha_composite(img, (x, y))
    return canvas.convert('RGB')


def main():
    selection = json.load(open(os.path.join(HERE, 'selection.json')))
    meta = json.load(open(os.path.join(CAND, 'meta.json')))
    session = new_session('isnet-general-use')
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):  # drop photos that are no longer selected
        if f.endswith('.jpg') and f[:-4] not in selection:
            os.remove(os.path.join(OUT, f))
    credits = {}
    for key, choice in selection.items():
        n = choice if isinstance(choice, int) else choice['n']
        keep_bg = isinstance(choice, dict) and choice.get('keep_bg')
        src = Image.open(os.path.join(CAND, key, f'{n}.jpg')).convert('RGBA')
        cut = src if keep_bg else remove(src, session=session, post_process_mask=True)
        on_white(cut).save(os.path.join(OUT, f'{key}.jpg'), quality=86, optimize=True, progressive=True)
        c = meta[key][n]
        credits[key] = {'source': c['page'], 'author': c['artist'], 'license': c['license']}
        print(key, flush=True)
    json.dump(credits, open(os.path.join(OUT, 'credits.json'), 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    # Night photo search (scripts/product-photos/tungi): runs instead of the
    # Wikimedia pilot whenever a tungi_job.py job file is present.
    if os.path.exists(os.path.join(HERE, 'tungi_job.py')):
        import runpy
        runpy.run_path(os.path.join(HERE, 'tungi', 'pipeline.py'), run_name='__main__')
    else:
        main()
