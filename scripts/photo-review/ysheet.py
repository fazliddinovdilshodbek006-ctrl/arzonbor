# ybatch natijasidan ko'rib chiqish varaqlari: eng yaxshi rasm + Zelen nomi.
# python3 ysheet.py yres.json outdir start end -> sheet_<k>.png, order_<start>.json
import json, sys, os, textwrap
from PIL import Image, ImageDraw, ImageFont
Fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 13)
if __name__ == '__main__':
    r = json.load(open(sys.argv[1])); out = sys.argv[2]; a = int(sys.argv[3]); b = int(sys.argv[4]); os.makedirs(out, exist_ok=True)
    items = [(z, v) for z, v in r.items() if v['cands']][a:b]
    T, cols, per = 250, 7, 42; order = []
    for p in range(0, len(items), per):
        ch = items[p:p + per]; rows = (len(ch) + cols - 1) // cols
        sh = Image.new('RGB', (cols * T, rows * (T + 52)), '#bbb'); d = ImageDraw.Draw(sh)
        for n, (z, v) in enumerate(ch):
            c = v['cands'][0]
            try: im = Image.open(c['file']).convert('RGB'); im.thumbnail((T - 6, T - 6))
            except Exception: im = Image.new('RGB', (T - 6, T - 6), 'red')
            x = (n % cols) * T; y = (n // cols) * (T + 52)
            bg = Image.new('RGB', (T - 4, T - 4), 'white'); bg.paste(im, ((T - 4 - im.width) // 2, (T - 4 - im.height) // 2)); sh.paste(bg, (x + 2, y + 2))
            for k, l in enumerate(textwrap.wrap(f"{a+p+n} {v['name']}", 34)[:3]): d.text((x + 3, y + T + k * 16), l, font=Fb, fill='black')
            order.append(dict(i=a + p + n, z=z, name=v['name'], cat=v['cat'], **c))
        sh.save(os.path.join(out, f'sheet_{(a+p)//per}.png'))
    json.dump(order, open(os.path.join(out, f'order_{a}.json'), 'w'), ensure_ascii=False)
    print(len(order))
