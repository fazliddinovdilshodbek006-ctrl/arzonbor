# automatch natijasidan ko'rib chiqish varaqlari: rasm + Zelen nomi + manba nomi.
# python3 review_sheet.py am.json outdir [start] [end]  -> outdir/sheet_N.png, outdir/order.json
import json, sys, os, subprocess, textwrap, hashlib
from PIL import Image, ImageDraw, ImageFont
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 12)
Fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 12)

def get(url, d):
    os.makedirs(d, exist_ok=True)
    f = os.path.join(d, hashlib.md5(url.encode()).hexdigest()[:16] + '.jpg')
    if not os.path.exists(f) or os.path.getsize(f) < 1000:
        subprocess.run(['curl', '-sSL', '--max-time', '40', '-A', 'Mozilla/5.0', '-o', f, url])
    return f

if __name__ == '__main__':
    am = json.load(open(sys.argv[1])); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
    a = int(sys.argv[3]) if len(sys.argv) > 3 else 0; b = int(sys.argv[4]) if len(sys.argv) > 4 else 10**9
    items = [(z, v) for z, v in am.items() if v.get('cands')][a:b]
    order = []
    T, cols, per = 260, 6, 30
    for p in range(0, len(items), per):
        ch = items[p:p + per]; rows = (len(ch) + cols - 1) // cols
        sh = Image.new('RGB', (cols * T, rows * (T + 70)), '#ddd'); d = ImageDraw.Draw(sh)
        for n, (z, v) in enumerate(ch):
            c = v['cands'][0]; f = get(c['img'], os.path.join(out, 'img'))
            try:
                im = Image.open(f).convert('RGB'); im.thumbnail((T - 6, T - 6))
            except Exception:
                im = Image.new('RGB', (T - 6, T - 6), 'red')
            x = (n % cols) * T; y = (n // cols) * (T + 70)
            sh.paste(im, (x + 3, y + 3))
            d.text((x + 4, y + T), f"{a+p+n} " + v['name'][:40], font=Fb, fill='black')
            d.text((x + 4, y + T + 16), v['name'][40:80], font=Fb, fill='black')
            d.text((x + 4, y + T + 34), c['title'][:42], font=F, fill='#225')
            d.text((x + 4, y + T + 50), c['title'][42:84], font=F, fill='#225')
            order.append(dict(i=a + p + n, z=z, name=v['name'], cat=v['cat'], file=f, **c))
        sh.save(os.path.join(out, f'sheet_{(a+p)//per}.png'))
    json.dump(order, open(os.path.join(out, f'order_{a}.json'), 'w'), ensure_ascii=False, indent=0)
    print(len(order))
